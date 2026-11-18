import express from 'express';
import * as paymentController from '../controllers/payment.controller.js';
import { authenticateToken, requireAdmin } from '../middleware/auth.middleware.js';
import { upload } from '../middleware/upload.middleware.js';

const router = express.Router();

router.use(authenticateToken);

router.get('/:bookingId', paymentController.getPaymentByBookingId);
router.post('/', upload.single('screenshot'), paymentController.submitPayment);
router.put('/:id/verify', requireAdmin, paymentController.verifyPayment);
router.post('/:id/verify', requireAdmin, paymentController.verifyPayment);
router.put('/:id/reject', requireAdmin, paymentController.rejectPayment);
router.post('/:id/reject', requireAdmin, paymentController.rejectPayment);

export default router;
