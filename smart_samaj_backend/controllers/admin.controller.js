import { Booking, Payment, User, Hall, HallSection, EventType, Notification, Setting, sequelize } from '../models/index.js';
import { Op } from 'sequelize';

// GET /api/admin/dashboard
export const getDashboardSummary = async (req, res, next) => {
  try {
    const totalBookings = await Booking.count();
    const pendingBookings = await Booking.count({ where: { status: 'pending' } });
    const approvedBookings = await Booking.count({ where: { status: 'approved' } });
    const confirmedBookings = await Booking.count({ where: { status: 'confirmed' } });

    const totalPayments = await Payment.count();
    const pendingPayments = await Payment.count({ where: { status: 'pending' } });
    const revenueResult = await Payment.sum('amount', { where: { status: 'verified' } });
    const totalRevenue = revenueResult || 0;

    const totalUsers = await User.count({ where: { role: 'user' } });
    const totalHalls = await Hall.count({ where: { status: 'active' } });

    const recentBookings = await Booking.findAll({
      include: [
        { model: User, as: 'user', attributes: ['name', 'mobile_number'] },
        { model: HallSection, as: 'section', attributes: ['name'] }
      ],
      order: [['created_at', 'DESC']],
      limit: 5
    });

    const formattedRecent = recentBookings.map(b => {
      const plain = b.toJSON();
      return {
        ...plain,
        user_name: plain.user ? plain.user.name : null,
        mobile_number: plain.user ? plain.user.mobile_number : null,
        section_name: plain.section ? plain.section.name : null
      };
    });

    res.json({
      success: true,
      data: {
        summary: {
          total_bookings: totalBookings,
          pending_bookings: pendingBookings,
          confirmed_bookings: confirmedBookings,
          pending_payments: pendingPayments,
          total_revenue: parseFloat(totalRevenue),
          total_users: totalUsers,
          total_halls: totalHalls
        },
        recent_bookings: formattedRecent
      }
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/admin/bookings
export const getAdminBookings = async (req, res, next) => {
  try {
    const { status, date, search } = req.query;
    const whereClause = {};

    if (status) {
      whereClause.status = status;
    }
    if (date) {
      whereClause.booking_date = date;
    }

    const userWhereClause = {};
    if (search) {
      whereClause[Op.or] = [
        { booking_number: { [Op.like]: `%${search}%` } },
        { '$user.name$': { [Op.like]: `%${search}%` } },
        { '$user.mobile_number$': { [Op.like]: `%${search}%` } }
      ];
    }

    const bookings = await Booking.findAll({
      where: whereClause,
      include: [
        { model: User, as: 'user', attributes: ['name', 'mobile_number'] },
        { model: HallSection, as: 'section', attributes: ['name'] },
        { model: EventType, as: 'eventType', attributes: ['name'] }
      ],
      order: [['created_at', 'DESC']]
    });

    const formatted = bookings.map(b => {
      const plain = b.toJSON();
      return {
        ...plain,
        user_name: plain.user ? plain.user.name : null,
        mobile_number: plain.user ? plain.user.mobile_number : null,
        section_name: plain.section ? plain.section.name : null,
        event_type_name: plain.eventType ? plain.eventType.name : null
      };
    });

    res.json({
      success: true,
      data: formatted
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/admin/bookings/statistics
export const getBookingStatistics = async (req, res, next) => {
  try {
    const stats = await Booking.findAll({
      attributes: [
        'status',
        [sequelize.fn('COUNT', sequelize.col('id')), 'count'],
        [sequelize.fn('SUM', sequelize.col('total_amount')), 'total_value']
      ],
      group: ['status']
    });

    res.json({
      success: true,
      data: stats
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/admin/bookings/:id
export const getAdminBookingById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const booking = await Booking.findByPk(id, {
      include: [
        { model: User, as: 'user', attributes: ['name', 'mobile_number', 'email'] },
        { model: HallSection, as: 'section', attributes: ['name'] },
        { model: EventType, as: 'eventType', attributes: ['name'] },
        { model: Payment, as: 'payments', attributes: ['id', 'utr_number', 'screenshot_url', 'status', 'amount', 'payment_stage', 'created_at', 'verified_at'] }
      ]
    });

    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    const plain = booking.toJSON();
    const payments = plain.payments || [];
    const latestPayment = payments[payments.length - 1] || null;

    const data = {
      ...plain,
      payments,
      user_name: plain.user ? plain.user.name : null,
      mobile_number: plain.user ? plain.user.mobile_number : null,
      user_email: plain.user ? plain.user.email : null,
      section_name: plain.section ? plain.section.name : null,
      event_type_name: plain.eventType ? plain.eventType.name : null,
      payment_id: latestPayment ? latestPayment.id : null,
      utr_number: latestPayment ? latestPayment.utr_number : null,
      screenshot_url: latestPayment ? latestPayment.screenshot_url : null,
      payment_status: latestPayment ? latestPayment.status : null,
      payment_amount: latestPayment ? latestPayment.amount : null
    };

    res.json({
      success: true,
      data: data
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/admin/bookings/:id/approve
export const approveBooking = async (req, res, next) => {
  try {
    const { id } = req.params;
    const booking = await Booking.findByPk(id);

    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    booking.status = 'approved';
    await booking.save();

    // Send Notification
    await Notification.create({
      user_id: booking.user_id,
      title: 'Booking Approved',
      message: `Your booking #${booking.booking_number} has been approved. Please complete advance payment to confirm.`,
      type: 'booking'
    });

    res.json({
      success: true,
      message: 'Booking approved successfully'
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/admin/bookings/:id/reject
export const rejectBooking = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { reject_reason } = req.body;

    const booking = await Booking.findByPk(id);
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    booking.status = 'rejected';
    booking.cancel_reason = reject_reason || 'Rejected by Admin';
    await booking.save();

    // Send Notification
    await Notification.create({
      user_id: booking.user_id,
      title: 'Booking Request Declined',
      message: `Your booking #${booking.booking_number} was rejected. Reason: ${reject_reason || 'Slot unavailable'}.`,
      type: 'booking'
    });

    res.json({
      success: true,
      message: 'Booking rejected successfully'
    });
  } catch (error) {
    next(error);
  }
};

// Hall Management: GET /api/admin/hall-sections
export const getAdminHallSections = async (req, res, next) => {
  try {
    const sections = await HallSection.findAll({
      include: [{ model: Hall, as: 'hall', attributes: ['name'] }],
      order: [['id', 'ASC']]
    });

    const formatted = sections.map(s => {
      const plain = s.toJSON();
      return {
        ...plain,
        hall_name: plain.hall ? plain.hall.name : null
      };
    });

    res.json({
      success: true,
      data: formatted
    });
  } catch (error) {
    next(error);
  }
};

// Hall Management: POST /api/admin/hall-sections
export const createAdminHallSection = async (req, res, next) => {
  try {
    const { hall_id, name, capacity, price_per_day, description } = req.body;
    if (!hall_id || !name || !price_per_day) {
      return res.status(400).json({ success: false, message: 'hall_id, name, and price_per_day are required' });
    }

    const section = await HallSection.create({
      hall_id,
      name,
      capacity: capacity || 100,
      price_per_day,
      description: description || ''
    });

    res.status(201).json({
      success: true,
      message: 'Hall section created successfully',
      section_id: section.id
    });
  } catch (error) {
    next(error);
  }
};

// Hall Management: PUT /api/admin/hall-sections/:id
export const updateAdminHallSection = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { name, capacity, price_per_day, description } = req.body;

    const section = await HallSection.findByPk(id);
    if (!section) {
      return res.status(404).json({ success: false, message: 'Hall section not found' });
    }

    if (name !== undefined) section.name = name;
    if (capacity !== undefined) section.capacity = capacity;
    if (price_per_day !== undefined) section.price_per_day = price_per_day;
    if (description !== undefined) section.description = description;

    await section.save();

    res.json({
      success: true,
      message: 'Hall section updated successfully'
    });
  } catch (error) {
    next(error);
  }
};

// Hall Management: DELETE /api/admin/hall-sections/:id
export const deleteAdminHallSection = async (req, res, next) => {
  try {
    const { id } = req.params;
    const count = await HallSection.destroy({ where: { id } });

    if (count === 0) {
      return res.status(404).json({ success: false, message: 'Hall section not found' });
    }

    res.json({
      success: true,
      message: 'Hall section deleted successfully'
    });
  } catch (error) {
    next(error);
  }
};

// Reports: GET /api/admin/reports/bookings
export const getBookingsReport = async (req, res, next) => {
  try {
    const { from_date, to_date } = req.query;
    const whereClause = {};

    if (from_date && to_date) {
      whereClause.booking_date = { [Op.between]: [from_date, to_date] };
    } else if (from_date) {
      whereClause.booking_date = { [Op.gte]: from_date };
    } else if (to_date) {
      whereClause.booking_date = { [Op.lte]: to_date };
    }

    const bookings = await Booking.findAll({
      where: whereClause,
      include: [
        { model: User, as: 'user', attributes: ['name', 'mobile_number'] },
        { model: HallSection, as: 'section', attributes: ['name'] },
        { model: EventType, as: 'eventType', attributes: ['name'] }
      ],
      order: [['booking_date', 'DESC']]
    });

    const rows = bookings.map(b => {
      const plain = b.toJSON();
      return {
        ...plain,
        user_name: plain.user ? plain.user.name : null,
        mobile_number: plain.user ? plain.user.mobile_number : null,
        section_name: plain.section ? plain.section.name : null,
        event_type_name: plain.eventType ? plain.eventType.name : null
      };
    });

    res.json({
      success: true,
      total_records: rows.length,
      data: rows
    });
  } catch (error) {
    next(error);
  }
};

// Reports: GET /api/admin/reports/payments
export const getPaymentsReport = async (req, res, next) => {
  try {
    const { from_date, to_date, status } = req.query;
    const whereClause = {};

    if (status) {
      whereClause.status = status;
    }
    if (from_date && to_date) {
      whereClause.created_at = { [Op.between]: [from_date, to_date] };
    } else if (from_date) {
      whereClause.created_at = { [Op.gte]: from_date };
    } else if (to_date) {
      whereClause.created_at = { [Op.lte]: to_date };
    }

    const payments = await Payment.findAll({
      where: whereClause,
      include: [
        { model: Booking, as: 'booking', attributes: ['booking_number', 'booking_date'] },
        { model: User, as: 'user', attributes: ['name', 'mobile_number'] }
      ],
      order: [['created_at', 'DESC']]
    });

    const rows = payments.map(p => {
      const plain = p.toJSON();
      return {
        ...plain,
        booking_number: plain.booking ? plain.booking.booking_number : null,
        booking_date: plain.booking ? plain.booking.booking_date : null,
        user_name: plain.user ? plain.user.name : null,
        mobile_number: plain.user ? plain.user.mobile_number : null
      };
    });

    res.json({
      success: true,
      total_records: rows.length,
      data: rows
    });
  } catch (error) {
    next(error);
  }
};

// Reports: GET /api/admin/reports/revenue
export const getRevenueReport = async (req, res, next) => {
  try {
    const monthlyRevenue = await Payment.findAll({
      attributes: [
        [sequelize.fn('DATE_FORMAT', sequelize.col('verified_at'), '%Y-%m'), 'month'],
        [sequelize.fn('SUM', sequelize.col('amount')), 'total_revenue'],
        [sequelize.fn('COUNT', sequelize.col('id')), 'transaction_count']
      ],
      where: { status: 'verified' },
      group: ['month'],
      order: [[sequelize.col('month'), 'DESC']]
    });

    res.json({
      success: true,
      data: monthlyRevenue
    });
  } catch (error) {
    next(error);
  }
};

// Users: GET /api/admin/users
export const getAdminUsers = async (req, res, next) => {
  try {
    const { search } = req.query;
    const where = {};
    if (search) {
      where[Op.or] = [
        { name: { [Op.like]: `%${search}%` } },
        { mobile_number: { [Op.like]: `%${search}%` } }
      ];
    }
    const users = await User.findAll({
      where,
      attributes: ['id', 'name', 'mobile_number', 'role', 'preferred_language', 'created_at'],
      order: [['created_at', 'DESC']]
    });
    res.json({
      success: true,
      total_records: users.length,
      data: { users }
    });
  } catch (error) {
    next(error);
  }
};

// Users: PUT /api/admin/users/:id/role
export const updateUserRole = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { role } = req.body;

    if (!['admin', 'user'].includes(role)) {
      return res.status(400).json({ success: false, message: 'Invalid role specified. Must be user or admin.' });
    }

    const user = await User.findByPk(id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    if (req.user && req.user.id === parseInt(id) && role !== 'admin') {
      return res.status(400).json({ success: false, message: 'You cannot revoke your own administrator privileges.' });
    }

    user.role = role;
    await user.save();

    res.json({
      success: true,
      message: `User role successfully updated to ${role === 'admin' ? 'Trustee / Admin' : 'Samaj Member'}.`,
      data: { user: { id: user.id, name: user.name, role: user.role } }
    });
  } catch (error) {
    next(error);
  }
};

// Users: PUT /api/admin/users/:id/profile
export const updateAdminUserProfile = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { name, preferred_language, mobile_number } = req.body;

    const user = await User.findByPk(id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    if (name !== undefined) user.name = name.trim();
    if (preferred_language !== undefined) user.preferred_language = preferred_language;
    if (mobile_number !== undefined && mobile_number.trim() !== user.mobile_number) {
      const trimmedMobile = mobile_number.trim();
      const existing = await User.findOne({ where: { mobile_number: trimmedMobile } });
      if (existing && existing.id !== parseInt(id)) {
        return res.status(400).json({ success: false, message: 'Mobile number is already registered to another member.' });
      }
      user.mobile_number = trimmedMobile;
    }

    await user.save();

    res.json({
      success: true,
      message: 'Member profile updated successfully.',
      data: {
        user: {
          id: user.id,
          name: user.name,
          mobile_number: user.mobile_number,
          role: user.role,
          preferred_language: user.preferred_language,
          profile_image: user.profile_image
        }
      }
    });
  } catch (error) {
    next(error);
  }
};

// Settings: GET /api/admin/settings
export const getSettings = async (req, res, next) => {
  try {
    const settings = await Setting.findAll();
    const configMap = {};
    settings.forEach(s => {
      configMap[s.key_name] = s.value_name;
    });

    res.json({
      success: true,
      settings: configMap,
      raw: settings
    });
  } catch (error) {
    next(error);
  }
};

// Settings: PUT /api/admin/settings
export const updateSettings = async (req, res, next) => {
  try {
    const settingsObj = req.body; // { upi_id: "...", contact_phone: "..." }

    for (let key in settingsObj) {
      await Setting.upsert({
        key_name: key,
        value_name: String(settingsObj[key])
      });
    }

    res.json({
      success: true,
      message: 'Settings updated successfully'
    });
  } catch (error) {
    next(error);
  }
};
