import { Payment, Booking, Notification } from '../models/index.js';

// GET /api/payments/:bookingId
export const getPaymentByBookingId = async (req, res, next) => {
  try {
    const { bookingId } = req.params;
    const payment = await Payment.findOne({
      where: { booking_id: bookingId },
      include: [
        { model: Booking, as: 'booking', attributes: ['booking_number', 'total_amount', 'advance_amount'] }
      ]
    });

    if (!payment) {
      return res.status(404).json({ success: false, message: 'Payment record not found for this booking' });
    }

    const plain = payment.toJSON();
    const data = {
      ...plain,
      booking_number: plain.booking ? plain.booking.booking_number : null,
      total_amount: plain.booking ? plain.booking.total_amount : null,
      advance_amount: plain.booking ? plain.booking.advance_amount : null
    };

    res.json({
      success: true,
      data: data
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/payments
export const submitPayment = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { booking_id, amount, utr_number, payment_mode } = req.body;

    if (!booking_id || !utr_number || !amount) {
      return res.status(400).json({ success: false, message: 'booking_id, amount, and utr_number are required' });
    }

    // Verify booking belongs to user
    const booking = await Booking.findOne({
      where: {
        id: booking_id,
        user_id: userId
      }
    });

    if (!booking) {
      return res.status(404).json({
        success: false,
        message: 'Booking not found'
      });
    }
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    let screenshotUrl = null;
    if (req.file) {
      screenshotUrl = `/uploads/${req.file.filename}`;
    }

    const payment = await Payment.create({
      booking_id,
      user_id: userId,
      amount,
      payment_mode: payment_mode || 'UPI',
      utr_number,
      screenshot_url: screenshotUrl,
      status: 'pending'
    });

    res.status(201).json({
      success: true,
      message: 'Payment submitted successfully for verification',
      payment_id: payment.id,
      status: 'pending'
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/payments/:id/verify (Admin)
export const verifyPayment = async (req, res, next) => {
  try {
    const { id } = req.params;
    const adminId = req.user.id;

    const payment = await Payment.findByPk(id);
    if (!payment) {
      return res.status(404).json({ success: false, message: 'Payment record not found' });
    }

    const now = new Date();
    payment.status = 'verified';
    payment.verified_by = adminId;
    payment.verified_at = now;
    await payment.save();

    // Update corresponding booking to confirmed
    const booking = await Booking.findByPk(payment.booking_id);
    if (booking) {
      booking.status = 'confirmed';
      await booking.save();
    }

    // Send Notification to user
    await Notification.create({
      user_id: payment.user_id,
      title: 'Payment Verified',
      message: `Your payment of ₹${payment.amount} (UTR: ${payment.utr_number}) has been verified. Booking confirmed!`,
      type: 'payment'
    });

    res.json({
      success: true,
      message: 'Payment verified and booking confirmed'
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/payments/:id/reject (Admin)
export const rejectPayment = async (req, res, next) => {
  try {
    const { id } = req.params;
    const adminId = req.user.id;
    const { reject_reason } = req.body;

    const payment = await Payment.findByPk(id);
    if (!payment) {
      return res.status(404).json({ success: false, message: 'Payment record not found' });
    }

    const now = new Date();
    payment.status = 'rejected';
    payment.reject_reason = reject_reason || 'Payment details mismatched';
    payment.verified_by = adminId;
    payment.verified_at = now;
    await payment.save();

    // Send Notification to user
    await Notification.create({
      user_id: payment.user_id,
      title: 'Payment Verification Failed',
      message: `Your payment of ₹${payment.amount} (UTR: ${payment.utr_number}) was rejected. Reason: ${reject_reason || 'Verification failed'}.`,
      type: 'payment'
    });

    res.json({
      success: true,
      message: 'Payment rejected'
    });
  } catch (error) {
    next(error);
  }
};
