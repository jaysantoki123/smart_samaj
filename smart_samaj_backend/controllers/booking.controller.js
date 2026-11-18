import { Booking, EventType, HallSection, Hall, Payment, Notification, sequelize } from '../models/index.js';
import crypto from 'crypto';
import {
  validateDates,
  calculateDurationAndPricing,
  getBookingConflict,
  VALID_TIME_SLOTS,
  VALID_PAYMENT_OPTIONS
} from '../utils/booking.helper.js';

// GET /api/bookings/event-types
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

    const selectedSlot = time_slot || 'full_day';
    if (!VALID_TIME_SLOTS.includes(selectedSlot)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid time slot. Allowed: morning, evening, full_day'
      });
    }

    const dateValidation = validateDates(booking_date, end_date);
    if (!dateValidation.isValid) {
      return res.status(400).json({
        success: false,
        message: dateValidation.message
      });
    }

    const { startDate, endDate: effectiveEndDate } = dateValidation;

    const section = await HallSection.findOne({
      where: {
        id: section_id,
        hall_id
      }
    });

    if (!section) {
      return res.status(404).json({
        success: false,
        message: 'Selected hall section not found or does not belong to this hall'
      });
    }

    const conflict = await getBookingConflict({
      sectionId: section_id,
      startDate,
      endDate: effectiveEndDate,
      timeSlot: selectedSlot
    });

    const pricing = calculateDurationAndPricing(
      section.price_per_day,
      startDate,
      effectiveEndDate
    );

    return res.json({
      success: true,
      data: {
        section_id: section.id,
        section_name: section.name,
        booking_date: startDate,
        end_date: effectiveEndDate,
        time_slot: selectedSlot,
        days: pricing.days,
        is_available: !conflict,
        total_amount: pricing.totalAmount,
        advance_amount: pricing.advanceAmount,
        full_amount: pricing.fullAmount
      }
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/bookings
export const createBooking = async (req, res, next) => {
  let transaction;
  try {
    // User ID is strictly read from authenticated token
    const userId = req.user?.id;
    if (!userId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication required'
      });
    }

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

    if (!hall_id || !section_id || !event_type_id || !booking_date) {
      return res.status(400).json({
        success: false,
        message: 'Missing required booking fields (hall_id, section_id, event_type_id, booking_date)'
      });
    }

    const selectedSlot = time_slot || 'full_day';
    if (!VALID_TIME_SLOTS.includes(selectedSlot)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid time slot. Allowed: morning, evening, full_day'
      });
    }

    const selectedPayment = payment_option || 'half';
    if (!VALID_PAYMENT_OPTIONS.includes(selectedPayment)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid payment option. Allowed: half, full'
      });
    }

    const dateValidation = validateDates(booking_date, end_date);
    if (!dateValidation.isValid) {
      return res.status(400).json({
        success: false,
        message: dateValidation.message
      });
    }

    const { startDate, endDate: effectiveEndDate } = dateValidation;

    const guests = Number(guest_count);
    if (!Number.isInteger(guests) || guests < 10 || guests > 500) {
      return res.status(400).json({
        success: false,
        message: 'Guest count must be an integer between 10 and 500'
      });
    }

    if (special_note && special_note.trim().length > 200) {
      return res.status(400).json({
        success: false,
        message: 'Special note cannot exceed 200 characters'
      });
    }

    const hall = await Hall.findOne({
      where: {
        id: hall_id,
        status: 'active'
      }
    });

    if (!hall) {
      return res.status(404).json({
        success: false,
        message: 'Active hall not found'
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
        message: 'Active event type not found'
      });
    }

    const storedEventName = (event_name && event_name.trim().length > 0)
      ? event_name.trim()
      : eventType.name;

    if (is_ac && !section.has_ac) {
      return res.status(400).json({
        success: false,
        message: 'AC is not supported in this hall section'
      });
    }

    // Begin transaction for safe booking creation and concurrency protection
    transaction = await sequelize.transaction();

    // Re-verify availability within transaction to avoid race conditions
    const conflict = await getBookingConflict({
      sectionId: section_id,
      startDate,
      endDate: effectiveEndDate,
      timeSlot: selectedSlot,
      transaction
    });

    if (conflict) {
      await transaction.rollback();
      return res.status(409).json({
        success: false,
        message: 'Selected hall section is not available for the requested date and time slot'
      });
    }

    const pricing = calculateDurationAndPricing(
      section.price_per_day,
      startDate,
      effectiveEndDate
    );

    const now = new Date();
    const yyyy = now.getFullYear();
    const mm = String(now.getMonth() + 1).padStart(2, '0');
    const dd = String(now.getDate()).padStart(2, '0');
    const randomHex = crypto.randomBytes(2).toString('hex').toUpperCase();
    const bookingNumber = `BK-${yyyy}${mm}${dd}-${randomHex}`;

    const booking = await Booking.create({
      booking_number: bookingNumber,
      user_id: userId,
      hall_id,
      section_id,
      event_type_id,
      booking_date: startDate,
      end_date: effectiveEndDate,
      time_slot: selectedSlot,
      event_name: storedEventName,
      guest_count: guests,
      is_ac: Boolean(is_ac && section.has_ac),
      special_note: special_note?.trim() || null,
      payment_option: selectedPayment,
      total_amount: pricing.totalAmount,
      advance_amount: pricing.advanceAmount,
      status: 'pending'
    }, { transaction });

    try {
      await Notification.create({
        user_id: userId,
        title: 'Booking Request Created',
        message: `Your booking request #${bookingNumber} for ${storedEventName} (${startDate} to ${effectiveEndDate}) has been received.`,
        type: 'booking'
      }, { transaction });
    } catch (notifErr) {
      console.warn('Booking notification could not be created:', notifErr.message);
    }

    await transaction.commit();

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
    if (transaction) {
      try { await transaction.rollback(); } catch (_) {}
    }
    next(error);
  }
};

// POST /api/bookings/confirm (Admin / verified confirmation)
export const confirmBooking = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { booking_id } = req.body;

    const booking = await Booking.findOne({
      where: {
        id: booking_id,
        user_id: userId
      }
    });

    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    booking.status = 'confirmed';
    await booking.save();

    res.json({
      success: true,
      message: 'Booking confirmed successfully',
      booking_id: booking.id
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/bookings/my
export const getMyBookings = async (req, res, next) => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      return res.status(401).json({
        success: false,
        message: 'User authentication required'
      });
    }

    const bookings = await Booking.findAll({
      where: {
        user_id: userId
      },
      include: [
        {
          model: Hall,
          as: 'hall',
          attributes: ['id', 'name', 'address', 'contact_number']
        },
        {
          model: HallSection,
          as: 'section',
          attributes: ['id', 'name', 'capacity', 'price_per_day', 'has_ac']
        },
        {
          model: EventType,
          as: 'eventType',
          attributes: ['id', 'name']
        },
        {
          model: Payment,
          as: 'payments',
          attributes: [
            'id',
            'amount',
            'payment_mode',
            'payment_stage',
            'utr_number',
            'screenshot_url',
            'status',
            'reject_reason',
            'created_at',
            'verified_at'
          ]
        }
      ],
      order: [['created_at', 'DESC']]
    });

    const data = bookings.map(b => {
      const plain = b.toJSON();

      const payments = plain.payments || [];
      const verifiedPayments = payments.filter(p => p.status === 'verified');
      const paidAmount = verifiedPayments.reduce((acc, p) => acc + Number(p.amount), 0);

      const firstHalfPayment = payments.find(p => p.payment_stage === 'first_half' || p.payment_stage === 'full');
      const secondHalfPayment = payments.find(p => p.payment_stage === 'second_half');

      let paymentStage = 'unpaid';
      if (paidAmount >= Number(plain.total_amount)) {
        paymentStage = 'fullyPaid';
      } else if (paidAmount > 0) {
        paymentStage = 'firstHalfPaid';
      }

      return {
        ...plain,
        hall_name: plain.hall?.name || null,
        section_name: plain.section?.name || null,
        event_type_name: plain.eventType?.name || null,
        paid_amount: paidAmount,
        payment_stage: paymentStage,
        first_half_payment: firstHalfPayment || null,
        second_half_payment: secondHalfPayment || null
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
        { model: Hall, as: 'hall', attributes: ['id', 'name', 'address', 'contact_number'] },
        { model: HallSection, as: 'section', attributes: ['id', 'name', 'capacity', 'price_per_day', 'has_ac'] },
        { model: EventType, as: 'eventType', attributes: ['id', 'name'] },
        {
          model: Payment,
          as: 'payments',
          attributes: [
            'id',
            'amount',
            'payment_mode',
            'payment_stage',
            'utr_number',
            'screenshot_url',
            'status',
            'reject_reason',
            'created_at',
            'verified_at'
          ]
        }
      ]
    });

    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    if (booking.user_id !== userId && req.user.role !== 'admin') {
      return res.status(403).json({ success: false, message: 'Not authorized to view this booking' });
    }

    const plain = booking.toJSON();
    const payments = plain.payments || [];
    const verifiedPayments = payments.filter(p => p.status === 'verified');
    const paidAmount = verifiedPayments.reduce((acc, p) => acc + Number(p.amount), 0);

    const firstHalfPayment = payments.find(p => p.payment_stage === 'first_half' || p.payment_stage === 'full');
    const secondHalfPayment = payments.find(p => p.payment_stage === 'second_half');

    let paymentStage = 'unpaid';
    if (paidAmount >= Number(plain.total_amount)) {
      paymentStage = 'fullyPaid';
    } else if (paidAmount > 0) {
      paymentStage = 'firstHalfPaid';
    }

    const data = {
      ...plain,
      hall_name: plain.hall ? plain.hall.name : null,
      section_name: plain.section ? plain.section.name : null,
      event_type_name: plain.eventType ? plain.eventType.name : null,
      paid_amount: paidAmount,
      payment_stage: paymentStage,
      first_half_payment: firstHalfPayment || null,
      second_half_payment: secondHalfPayment || null,
      payment_id: firstHalfPayment ? firstHalfPayment.id : null,
      utr_number: firstHalfPayment ? firstHalfPayment.utr_number : null,
      screenshot_url: firstHalfPayment ? firstHalfPayment.screenshot_url : null,
      payment_status: firstHalfPayment ? firstHalfPayment.status : null
    };

    res.json({
      success: true,
      data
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

    if (booking.status === 'cancelled') {
      return res.status(400).json({ success: false, message: 'Booking is already cancelled' });
    }

    booking.status = 'cancelled';
    booking.cancel_reason = cancel_reason?.trim() || 'Cancelled by user';
    await booking.save();

    try {
      await Notification.create({
        user_id: booking.user_id,
        title: 'Booking Cancelled',
        message: `Your booking #${booking.booking_number} has been cancelled.`,
        type: 'booking'
      });
    } catch (notifErr) {
      console.warn('Cancel notification could not be created:', notifErr.message);
    }

    res.json({
      success: true,
      message: 'Booking cancelled successfully',
      data: booking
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
    const { new_booking_date, new_end_date } = req.body;

    if (!new_booking_date) {
      return res.status(400).json({ success: false, message: 'new_booking_date is required' });
    }

    const booking = await Booking.findByPk(id);
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    if (booking.user_id !== userId && req.user.role !== 'admin') {
      return res.status(403).json({ success: false, message: 'Not authorized to reschedule this booking' });
    }

    const dateValidation = validateDates(new_booking_date, new_end_date);
    if (!dateValidation.isValid) {
      return res.status(400).json({ success: false, message: dateValidation.message });
    }

    const conflict = await getBookingConflict({
      sectionId: booking.section_id,
      startDate: dateValidation.startDate,
      endDate: dateValidation.endDate,
      timeSlot: booking.time_slot,
      excludeId: booking.id
    });

    if (conflict) {
      return res.status(409).json({
        success: false,
        message: 'The section is not available on the requested new date'
      });
    }

    booking.booking_date = dateValidation.startDate;
    booking.end_date = dateValidation.endDate;
    await booking.save();

    res.json({
      success: true,
      message: 'Booking rescheduled successfully',
      data: {
        booking_date: booking.booking_date,
        end_date: booking.end_date
      }
    });
  } catch (error) {
    next(error);
  }
};
