import express from 'express';
import * as calendarController from '../controllers/calendar.controller.js';

const router = express.Router();

router.get('/', calendarController.getMonthlyAvailability);
router.get('/date/:date', calendarController.getDateAvailability);

export default router;
