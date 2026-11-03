import express from 'express';
import * as hallController from '../controllers/hall.controller.js';

const router = express.Router();

router.get('/', hallController.getHalls);
router.get('/:id', hallController.getHallById);
router.get('/:id/sections', hallController.getHallSections);
router.get('/:id/rules', hallController.getHallRules);

export default router;
