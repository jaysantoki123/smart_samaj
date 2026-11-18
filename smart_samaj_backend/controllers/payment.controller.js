import { Payment, Booking, Notification, User } from '../models/index.js';
import { Op } from 'sequelize';

// GET /api/payments/:bookingId
export const getPaymentByBookingId = async (req, res, next) => {
  try {
    const { bookingId } = req.params;
    const userId = req.user.id;

    const booking = await Booking.findByPk(bookingId);
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    if (booking.user_id !== userId && req.user.role !== 'admin') {
      return res.status(403).json({ success: false, message: 'Not authorized to view payments for this booking' });
    }

    const payments = await Payment.findAll({
      where: { booking_id: bookingId },
      include: [
        { model: Booking, as: 'booking', attributes: ['booking_number', 'total_amount', 'advance_amount', 'status', 'payment_option'] }
      ],
      order: [['created_at', 'ASC']]
    });

    const totalVerified = payments
      .filter(p => p.status === 'verified')
      .reduce((sum, p) => sum + Number(p.amount), 0);

    const remainingBalance = Math.max(0, Number(booking.total_amount) - totalVerified);

    res.json({
      success: true,
      data: {
        booking_id: booking.id,
        booking_number: booking.booking_number,
        total_amount: Number(booking.total_amount),
        advance_amount: Number(booking.advance_amount),
        paid_amount: totalVerified,
        remaining_balance: remainingBalance,
        payments
      }
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/payments
export const submitPayment = async (req, res, next) => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      return res.status(401).json({ success: false, message: 'Authentication required' });
    }

    const { booking_id, utr_number, payment_mode } = req.body;

    if (!booking_id || !utr_number) {
      return res.status(400).json({
        success: false,
        message: 'booking_id and utr_number are required'
      });
    }

    const cleanUtr = String(utr_number).trim();
    if (cleanUtr.length < 8 || cleanUtr.length > 30) {
      return res.status(400).json({
        success: false,
        message: 'Invalid UTR/transaction reference number length'
      });
    }

    // Verify booking ownership
    const booking = await Booking.findOne({
      where: {
        id: booking_id,
        user_id: userId
      }
    });

    if (!booking) {
      return res.status(404).json({
        success: false,
        message: 'Booking not found or does not belong to you'
      });
    }

    // Check if booking is eligible for payment
    if (booking.status === 'cancelled') {
      return res.status(400).json({
        success: false,
        message: 'Cannot make payment for a cancelled booking'
      });
    }

    if (booking.status === 'rejected') {
      return res.status(400).json({
        success: false,
        message: 'Cannot make payment for a rejected booking'
      });
    }

    // Prevent duplicate UTR submission across active/pending/verified records
    const existingUtr = await Payment.findOne({
      where: {
        utr_number: cleanUtr,
        status: { [Op.ne]: 'rejected' }
      }
    });

    if (existingUtr) {
      return res.status(409).json({
        success: false,
        message: 'This UTR number has already been submitted'
      });
    }

    // Prevent duplicate submission when a verification is already pending for this booking
    const pendingPayment = await Payment.findOne({
      where: {
        booking_id,
        status: 'pending'
      }
    });

    if (pendingPayment) {
      return res.status(400).json({
        success: false,
        message: 'A payment verification is already pending for this booking. Please wait for admin approval.'
      });
    }

    // Calculate verified paid amount and remaining balance
    const verifiedPayments = await Payment.findAll({
      where: {
        booking_id,
        status: 'verified'
      }
    });

    const totalVerified = verifiedPayments.reduce((sum, p) => sum + Number(p.amount), 0);
    const totalAmount = Number(booking.total_amount);
    const advanceAmount = Number(booking.advance_amount);
    const remainingBalance = Math.max(0, totalAmount - totalVerified);

    if (remainingBalance <= 0) {
      return res.status(400).json({
        success: false,
        message: 'This booking is already fully paid'
      });
    }

    // Determine payment stage and server-calculated due amount
    let paymentStage = 'first_half';
    let dueAmount = advanceAmount;

    if (totalVerified === 0) {
      if (booking.payment_option === 'full') {
        paymentStage = 'full';
        dueAmount = totalAmount;
      } else {
        paymentStage = 'first_half';
        dueAmount = advanceAmount;
      }
    } else {
      paymentStage = 'second_half';
      dueAmount = remainingBalance;
    }

    // If client supplied amount, ensure it does not exceed due amount
    if (req.body.amount) {
      const clientAmount = Number(req.body.amount);
      if (Math.abs(clientAmount - dueAmount) > 1.0) {
        return res.status(400).json({
          success: false,
          message: `Inconsistent payment amount. The required amount is ₹${dueAmount}`
        });
      }
    }

    let screenshotUrl = null;
    if (req.file) {
      screenshotUrl = `/uploads/${req.file.filename}`;
    }

    const payment = await Payment.create({
      booking_id,
      user_id: userId,
      amount: dueAmount,
      payment_mode: payment_mode || 'UPI',
      payment_stage: paymentStage,
      utr_number: cleanUtr,
      screenshot_url: screenshotUrl,
      status: 'pending'
    });

    // Notify user that payment is awaiting admin verification
    await Notification.create({
      user_id: userId,
      title: 'Payment Details Submitted',
      message: `Payment of ₹${dueAmount} (UTR: ${cleanUtr}) for booking #${booking.booking_number} has been submitted and is pending verification.`,
      type: 'payment'
    });

    res.status(201).json({
      success: true,
      message: 'Payment submitted successfully for verification',
      data: {
        id: payment.id,
        payment_id: payment.id,
        booking_id: booking.id,
        amount: Number(payment.amount),
        payment_stage: payment.payment_stage,
        status: payment.status,
        utr_number: payment.utr_number
      }
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/payments/:id/verify (Admin Only)
export const verifyPayment = async (req, res, next) => {
  try {
    const { id } = req.params;
    const adminId = req.user.id;

    const payment = await Payment.findByPk(id);
    if (!payment) {
      return res.status(404).json({ success: false, message: 'Payment record not found' });
    }

    if (payment.status !== 'pending') {
      return res.status(400).json({
        success: false,
        message: `Only pending payments can be verified. Current status: ${payment.status}`
      });
    }

    const now = new Date();
    payment.status = 'verified';
    payment.verified_by = adminId;
    payment.verified_at = now;
    await payment.save();

    // Check total verified payments for the booking to update booking status
    const booking = await Booking.findByPk(payment.booking_id);
    if (booking) {
      const allVerified = await Payment.findAll({
        where: {
          booking_id: booking.id,
          status: 'verified'
        }
      });

      const totalPaid = allVerified.reduce((sum, p) => sum + Number(p.amount), 0);

      // Advance payment verified confirms the booking
      if (booking.status === 'pending' || booking.status === 'approved') {
        booking.status = 'confirmed';
        await booking.save();
      }

      try {
        await Notification.create({
          user_id: payment.user_id,
          title: 'Payment Verified',
          message: `Your payment of ₹${payment.amount} (UTR: ${payment.utr_number}) has been verified. Booking #${booking.booking_number} is confirmed!`,
          type: 'payment'
        });
      } catch (notifErr) {
        console.warn('Payment notification could not be created:', notifErr.message);
      }
    }

    res.json({
      success: true,
      message: 'Payment verified and booking updated successfully',
      data: {
        payment_id: payment.id,
        status: payment.status,
        verified_at: payment.verified_at,
        payment: {
          id: payment.id,
          status: payment.status,
          verified_at: payment.verified_at
        },
        booking: booking ? {
          id: booking.id,
          status: booking.status,
          booking_number: booking.booking_number
        } : null
      }
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/payments/:id/reject (Admin Only)
export const rejectPayment = async (req, res, next) => {
  try {
    const { id } = req.params;
    const adminId = req.user.id;
    const { reject_reason } = req.body;

    const payment = await Payment.findByPk(id);
    if (!payment) {
      return res.status(404).json({ success: false, message: 'Payment record not found' });
    }

    if (payment.status !== 'pending') {
      return res.status(400).json({
        success: false,
        message: `Only pending payments can be rejected. Current status: ${payment.status}`
      });
    }

    const now = new Date();
    payment.status = 'rejected';
    payment.reject_reason = reject_reason?.trim() || 'Payment details mismatched';
    payment.verified_by = adminId;
    payment.verified_at = now;
    await payment.save();

    const booking = await Booking.findByPk(payment.booking_id);

    await Notification.create({
      user_id: payment.user_id,
      title: 'Payment Verification Failed',
      message: `Your payment of ₹${payment.amount} (UTR: ${payment.utr_number}) was rejected. Reason: ${payment.reject_reason}.`,
      type: 'payment'
    });

    res.json({
      success: true,
      message: 'Payment rejected',
      data: {
        payment_id: payment.id,
        status: payment.status,
        reject_reason: payment.reject_reason
      }
    });
  } catch (error) {
    next(error);
  }
};
