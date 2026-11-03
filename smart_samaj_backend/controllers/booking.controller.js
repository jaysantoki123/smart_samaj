import { Booking, EventType, HallSection, Hall, Payment, Notification } from '../models/index.js';
import { Op } from 'sequelize';

// GET /api/bookings/event-types
export const getEventTypes = async (req, res, next) => {
  try {
    const types = await EventType.findAll({ where: { is_active: 1 } });
    res.json({
      success: true,
      data: types
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/bookings/preview
export const previewBooking = async (req, res, next) => {
  try {
    const { section_id, booking_date } = req.body;
    if (!section_id || !booking_date) {
      return res.status(400).json({ success: false, message: 'section_id and booking_date are required' });
    }

    const section = await HallSection.findByPk(section_id);
    if (!section) {
      return res.status(404).json({ success: false, message: 'Section not found' });
    }

    const totalAmount = parseFloat(section.price_per_day);
    const advanceAmount = Math.round(totalAmount * 0.5); // 50% advance

    // Check availability
    const existing = await Booking.findOne({
      where: {
        section_id: section_id,
        booking_date: booking_date,
        status: { [Op.in]: ['pending', 'approved', 'confirmed'] }
      }
    });

    res.json({
      success: true,
      data: {
        section_id: section.id,
        section_name: section.name,
        booking_date: booking_date,
        is_available: !existing,
        total_amount: totalAmount,
        advance_amount: advanceAmount
      }
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/bookings
export const createBooking = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { hall_id, section_id, event_type_id, booking_date, event_name, guest_count } = req.body;

    if (!hall_id || !section_id || !event_type_id || !booking_date || !event_name) {
      return res.status(400).json({ success: false, message: 'Missing required booking fields' });
    }

    // Check slot availability
    const existing = await Booking.findOne({
      where: {
        section_id: section_id,
        booking_date: booking_date,
        status: { [Op.in]: ['pending', 'approved', 'confirmed'] }
      }
    });

    if (existing) {
      return res.status(400).json({ success: false, message: 'Hall section is already booked or reserved on this date' });
    }

    // Fetch section details for price
    const section = await HallSection.findByPk(section_id);
    if (!section) {
      return res.status(404).json({ success: false, message: 'Hall section not found' });
    }

    const totalAmount = parseFloat(section.price_per_day);
    const advanceAmount = Math.round(totalAmount * 0.5);

    // Generate unique booking number
    const dateStr = String(booking_date).replace(/-/g, '');
    const randomCode = Math.floor(1000 + Math.random() * 9000);
    const bookingNumber = `BK-${dateStr}-${randomCode}`;

    const booking = await Booking.create({
      booking_number: bookingNumber,
      user_id: userId,
      hall_id: hall_id,
      section_id: section_id,
      event_type_id: event_type_id,
      booking_date: booking_date,
      event_name: event_name,
      guest_count: guest_count || 50,
      total_amount: totalAmount,
      advance_amount: advanceAmount,
      status: 'pending'
    });

    // Send Notification
    await Notification.create({
      user_id: userId,
      title: 'Booking Request Created',
      message: `Your booking request #${bookingNumber} for ${event_name} on ${booking_date} has been submitted.`,
      type: 'booking'
    });

    res.status(201).json({
      success: true,
      message: 'Booking request created successfully',
      data: {
        id: booking.id,
        booking_number: bookingNumber,
        status: 'pending',
        total_amount: totalAmount,
        advance_amount: advanceAmount
      }
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/bookings/confirm
export const confirmBooking = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { booking_id } = req.body;

    const booking = await Booking.findOne({ where: { id: booking_id, user_id: userId } });
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    booking.status = 'confirmed';
    await booking.save();

    res.json({
      success: true,
      message: 'Booking confirmed successfully',
      booking_id: parseInt(booking_id)
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/bookings/my
// GET /api/bookings/my
export const getMyBookings = async (req, res, next) => {
  try {
    // Get logged-in user's ID from JWT
    const userId = req.user?.id;

    if (!userId) {
      return res.status(401).json({
        success: false,
        message: 'User authentication required'
      });
    }

    console.log('Logged-in User ID:', userId);

    const bookings = await Booking.findAll({
      where: {
        user_id: userId
      },
      include: [
        {
          model: Hall,
          as: 'hall',
          attributes: ['name']
        },
        {
          model: HallSection,
          as: 'section',
          attributes: ['name']
        },
        {
          model: EventType,
          as: 'eventType',
          attributes: ['name']
        }
      ],
      order: [['created_at', 'DESC']]
    });

    console.log('GET MY BOOKINGS USER ID:', req.user.id);

    const data = bookings.map(b => {
      const plain = b.toJSON();

      return {
        ...plain,
        hall_name: plain.hall?.name || null,
        section_name: plain.section?.name || null,
        event_type_name: plain.eventType?.name || null
      };
    });

    return res.status(200).json({
      success: true,
      count: data.length,
      data
    });

  } catch (error) {
    next(error);
  }
};

// GET /api/bookings/:id
export const getBookingById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const booking = await Booking.findByPk(id, {
      include: [
        { model: Hall, as: 'hall', attributes: ['name'] },
        { model: HallSection, as: 'section', attributes: ['name'] },
        { model: EventType, as: 'eventType', attributes: ['name'] },
        { model: Payment, as: 'payment', attributes: ['id', 'utr_number', 'screenshot_url', 'status'] }
      ]
    });

    if (!booking || (booking.user_id !== userId && req.user.role !== 'admin')) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    const plain = booking.toJSON();
    const data = {
      ...plain,
      hall_name: plain.hall ? plain.hall.name : null,
      section_name: plain.section ? plain.section.name : null,
      event_type_name: plain.eventType ? plain.eventType.name : null,
      payment_id: plain.payment ? plain.payment.id : null,
      utr_number: plain.payment ? plain.payment.utr_number : null,
      screenshot_url: plain.payment ? plain.payment.screenshot_url : null,
      payment_status: plain.payment ? plain.payment.status : null
    };

    res.json({
      success: true,
      data: data
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/bookings/:id/cancel
export const cancelBooking = async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;
    const { cancel_reason } = req.body;

    const booking = await Booking.findByPk(id);
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    if (booking.user_id !== userId && req.user.role !== 'admin') {
      return res.status(403).json({ success: false, message: 'Not authorized to cancel this booking' });
    }

    booking.status = 'cancelled';
    booking.cancel_reason = cancel_reason || 'Cancelled by user';
    await booking.save();

    // Send Notification
    await Notification.create({
      user_id: booking.user_id,
      title: 'Booking Cancelled',
      message: `Your booking #${booking.booking_number} has been cancelled.`,
      type: 'booking'
    });

    res.json({
      success: true,
      message: 'Booking cancelled successfully'
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/bookings/:id/reschedule
export const rescheduleBooking = async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;
    const { new_booking_date } = req.body;

    if (!new_booking_date) {
      return res.status(400).json({ success: false, message: 'new_booking_date is required' });
    }

    const booking = await Booking.findByPk(id);
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    if (booking.user_id !== userId && req.user.role !== 'admin') {
      return res.status(403).json({ success: false, message: 'Not authorized' });
    }

    // Check if new slot is available
    const existing = await Booking.findOne({
      where: {
        section_id: booking.section_id,
        booking_date: new_booking_date,
        id: { [Op.ne]: id },
        status: { [Op.in]: ['pending', 'approved', 'confirmed'] }
      }
    });

    if (existing) {
      return res.status(400).json({ success: false, message: 'The section is not available on the new requested date' });
    }

    booking.booking_date = new_booking_date;
    await booking.save();

    res.json({
      success: true,
      message: 'Booking rescheduled successfully',
      new_booking_date: new_booking_date
    });
  } catch (error) {
    next(error);
  }
};
