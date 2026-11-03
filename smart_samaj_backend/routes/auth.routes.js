import express from 'express';
import * as authController from '../controllers/auth.controller.js';

const router = express.Router();

router.post('/send-otp', authController.sendOtp);
router.post('/verify-otp', authController.verifyOtp);
router.post('/logout', authController.logout);
router.post('/refresh', authController.refresh);

export default router;
