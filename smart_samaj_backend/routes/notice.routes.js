import express from 'express';
import * as noticeController from '../controllers/notice.controller.js';

const router = express.Router();

router.get('/', noticeController.getNotices);
router.get('/:id', noticeController.getNoticeById);

export default router;
