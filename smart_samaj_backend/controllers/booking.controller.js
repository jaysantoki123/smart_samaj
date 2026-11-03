import { Booking, EventType, HallSection, Hall, Payment, Notification } from '../models/index.js';
import { Op } from 'sequelize';
import crypto from 'crypto';

const ACTIVE_BOOKING_STATUSES = [
  'pending',
  'approved',
  'confirmed'
];

const getBookingConflict = async ({
  sectionId,
  startDate,
  endDate,
  timeSlot,
  excludeId = null
}) => {
  const where = {
    section_id: sectionId,
    status: {
      [Op.in]: ACTIVE_BOOKING_STATUSES
    },
    booking_date: {
      [Op.lte]: endDate
    },
    [Op.and]: [
      {
        [Op.or]: [
          {
            end_date: {
              [Op.gte]: startDate
            }
          },
          {
            [Op.and]: [
              { end_date: null },
              {
                booking_date: {
                  [Op.gte]: startDate
                }
              }
            ]
          }
        ]
      }
    ]
  };

  // A full-day booking conflicts with every time slot.
  if (timeSlot !== 'full_day') {
    where.time_slot = {
      [Op.in]: [timeSlot, 'full_day']
    };
  }

  if (excludeId !== null) {
    where.id = {
      [Op.ne]: excludeId
    };
  }

  return Booking.findOne({ where });
};

export const getEventTypes = async (req, res, next) => {
  try {
    const types = await EventType.findAll({
      where: { is_active: 1 },
      attributes: ['id', 'name', 'description'],
      order: [['id', 'ASC']]
    });

    return res.json({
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
    const {
      hall_id,
      section_id,
      booking_date,
      end_date,
      time_slot
    } = req.body;

    if (!hall_id || !section_id || !booking_date) {
      return res.status(400).json({
        success: false,
        message: 'Hall, section and booking date are required'
      });
    }

    const startDate = booking_date;
    const endDate = end_date || booking_date;
    const selectedSlot = time_slot || 'full_day';

    if (
      !['morning', 'evening', 'full_day'].includes(selectedSlot)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid time slot'
      });
    }

    if (endDate < startDate) {
      return res.status(400).json({
        success: false,
        message: 'End date cannot be before start date'
      });
    }

    const section = await HallSection.findOne({
      where: {
        id: section_id,
        hall_id
      }
    });

    if (!section) {
      return res.status(404).json({
        success: false,
        message: 'Hall section not found'
      });
    }

    const conflict = await getBookingConflict({
      sectionId: section_id,
      startDate,
      endDate,
      timeSlot: selectedSlot
    });

    const days =
      Math.floor(
        (new Date(`${endDate}T00:00:00`) -
          new Date(`${startDate}T00:00:00`)) /
        86400000
      ) + 1;

    const totalAmount =
      Number(section.price_per_day) * days;

    const advanceAmount = Math.round(totalAmount * 0.5);

    return res.json({
      success: true,
      data: {
        section_id: section.id,
        section_name: section.name,
        booking_date: startDate,
        end_date: endDate,
        time_slot: selectedSlot,
        days,
        is_available: !conflict,
        total_amount: totalAmount,
        advance_amount: advanceAmount,
        full_amount: totalAmount
      }
    });
  } catch (error) {
    next(error);
  }
};




// POST /api/bookings
export const createBooking = async (req, res, next) => {
  try {
    // Always take the user ID from the verified JWT.
    const userId = req.user.id;

    const {
      hall_id,
      section_id,
      event_type_id,
      booking_date,
      end_date,
      event_name,
      guest_count,
      time_slot,
      is_ac,
      special_note,
      payment_option
    } = req.body;

    if (
      !hall_id ||
      !section_id ||
      !event_type_id ||
      !booking_date ||
      !event_name
    ) {
      return res.status(400).json({
        success: false,
        message: 'Missing required booking fields'
      });
    }

    const startDate = booking_date;
    const endDate = end_date || booking_date;
    const selectedSlot = time_slot || 'full_day';
    const selectedPayment = payment_option || 'half';

    if (
      !['morning', 'evening', 'full_day'].includes(selectedSlot)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid time slot'
      });
    }

    if (!['half', 'full'].includes(selectedPayment)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid payment option'
      });
    }

    if (endDate < startDate) {
      return res.status(400).json({
        success: false,
        message: 'End date cannot be before start date'
      });
    }

    const guests = Number(guest_count);

    if (!Number.isInteger(guests) || guests < 10 || guests > 500) {
      return res.status(400).json({
        success: false,
        message: 'Guest count must be between 10 and 500'
      });
    }

    const hall = await Hall.findByPk(hall_id);

    if (!hall) {
      return res.status(404).json({
        success: false,
        message: 'Hall not found'
      });
    }

    const section = await HallSection.findOne({
      where: {
        id: section_id,
        hall_id
      }
    });

    if (!section) {
      return res.status(404).json({
        success: false,
        message: 'Selected section does not belong to this hall'
      });
    }

    const eventType = await EventType.findOne({
      where: {
        id: event_type_id,
        is_active: 1
      }
    });

    if (!eventType) {
      return res.status(404).json({
        success: false,
        message: 'Event type not found'
      });
    }

    if (is_ac && !section.has_ac) {
      return res.status(400).json({
        success: false,
        message: 'AC is not available in this section'
      });
    }

    const conflict = await getBookingConflict({
      sectionId: section_id,
      startDate,
      endDate,
      timeSlot: selectedSlot
    });

    if (conflict) {
      return res.status(409).json({
        success: false,
        message: 'Selected hall section is not available for these dates and time'
      });
    }

    const days =
      Math.floor(
        (new Date(`${endDate}T00:00:00`) -
          new Date(`${startDate}T00:00:00`)) /
        86400000
      ) + 1;

    const totalAmount =
      Number(section.price_per_day) * days;

    const advanceAmount = Math.round(totalAmount * 0.5);

    const bookingNumber =
      `BK-${Date.now()}-${crypto.randomInt(1000, 9999)}`;

    const booking = await Booking.create({
      booking_number: bookingNumber,
      user_id: userId,
      hall_id,
      section_id,
      event_type_id,
      booking_date: startDate,
      end_date: endDate,
      time_slot: selectedSlot,
      event_name: event_name.trim(),
      guest_count: guests,
      is_ac: Boolean(is_ac),
      special_note: special_note?.trim() || null,
      payment_option: selectedPayment,
      total_amount: totalAmount,
      advance_amount: advanceAmount,
      status: 'pending'
    });

    await Notification.create({
      user_id: userId,
      title: 'Booking Request Created',
      message:
        `Your booking ${bookingNumber} for ${event_name} ` +
        `from ${startDate} to ${endDate} has been submitted.`,
      type: 'booking'
    });

    return res.status(201).json({
      success: true,
      message: 'Booking request created successfully',
      data: {
        id: booking.id,
        booking_number: booking.booking_number,
        status: booking.status,
        total_amount: Number(booking.total_amount),
        advance_amount: Number(booking.advance_amount),
        payment_option: booking.payment_option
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
