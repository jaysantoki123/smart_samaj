import express from 'express';
import * as notificationController from '../controllers/notification.controller.js';
import { authenticateToken } from '../middleware/auth.middleware.js';

const router = express.Router();

router.use(authenticateToken);

router.get('/', notificationController.getNotifications);
router.put('/read/:id', notificationController.markAsRead);

export default router;
