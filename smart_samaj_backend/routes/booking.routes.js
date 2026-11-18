import express from 'express';
import * as bookingController from '../controllers/booking.controller.js';
import { authenticateToken } from '../middleware/auth.middleware.js';

const router = express.Router();

router.get('/event-types', bookingController.getEventTypes);
router.post('/preview', bookingController.previewBooking);

    // router.use(authenticateToken);

router.post('/', authenticateToken, bookingController.createBooking);
router.post('/confirm', authenticateToken, bookingController.confirmBooking);
router.get('/my-bookings', authenticateToken, bookingController.getMyBookings);
router.get('/my', authenticateToken, bookingController.getMyBookings);
router.get('/:id', authenticateToken, bookingController.getBookingById);
router.put('/:id/cancel', authenticateToken, bookingController.cancelBooking);
router.post('/:id/cancel', authenticateToken, bookingController.cancelBooking);
router.put('/:id/reschedule', authenticateToken, bookingController.rescheduleBooking);

export default router;
