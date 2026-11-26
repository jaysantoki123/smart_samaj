import express from 'express';
import * as adminController from '../controllers/admin.controller.js';
import * as noticeController from '../controllers/notice.controller.js';
import { authenticateToken, requireAdmin } from '../middleware/auth.middleware.js';

const router = express.Router();

router.use(authenticateToken);
router.use(requireAdmin);

// Dashboard & Stats
router.get('/dashboard', adminController.getDashboardSummary);
router.get('/bookings/statistics', adminController.getBookingStatistics);

// Admin Bookings
router.get('/bookings', adminController.getAdminBookings);
router.get('/bookings/:id', adminController.getAdminBookingById);
router.put('/bookings/:id/approve', adminController.approveBooking);
router.put('/bookings/:id/reject', adminController.rejectBooking);

// Hall Section Management
router.get('/hall-sections', adminController.getAdminHallSections);
router.post('/hall-sections', adminController.createAdminHallSection);
router.put('/hall-sections/:id', adminController.updateAdminHallSection);
router.delete('/hall-sections/:id', adminController.deleteAdminHallSection);

// Notices Management
router.post('/notices', noticeController.createNotice);
router.put('/notices/:id', noticeController.updateNotice);
router.delete('/notices/:id', noticeController.deleteNotice);

// Reports
router.get('/reports/bookings', adminController.getBookingsReport);
router.get('/reports/payments', adminController.getPaymentsReport);
router.get('/reports/revenue', adminController.getRevenueReport);

// Users Management
router.get('/users', adminController.getAdminUsers);
router.put('/users/:id/role', adminController.updateUserRole);
router.put('/users/:id/profile', adminController.updateAdminUserProfile);

// Settings
router.get('/settings', adminController.getSettings);
router.put('/settings', adminController.updateSettings);

export default router;
