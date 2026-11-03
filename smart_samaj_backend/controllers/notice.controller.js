import { Notice } from '../models/index.js';

// GET /api/notices
export const getNotices = async (req, res, next) => {
  try {
    const notices = await Notice.findAll({
      attributes: ['id', 'title', 'content', 'is_pinned', 'created_at'],
      order: [
        ['is_pinned', 'DESC'],
        ['created_at', 'DESC']
      ]
    });
    res.json({
      success: true,
      data: notices
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/notices/:id
export const getNoticeById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const notice = await Notice.findByPk(id);

    if (!notice) {
      return res.status(404).json({ success: false, message: 'Notice not found' });
    }

    res.json({
      success: true,
      data: notice
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/admin/notices
export const createNotice = async (req, res, next) => {
  try {
    const adminId = req.user.id;
    const { title, content, is_pinned } = req.body;

    if (!title || !content) {
      return res.status(400).json({ success: false, message: 'Title and content are required' });
    }

    const notice = await Notice.create({
      title,
      content,
      is_pinned: is_pinned ? 1 : 0,
      created_by: adminId
    });

    res.status(201).json({
      success: true,
      message: 'Notice created successfully',
      notice_id: notice.id
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/admin/notices/:id
export const updateNotice = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { title, content, is_pinned } = req.body;

    const notice = await Notice.findByPk(id);
    if (!notice) {
      return res.status(404).json({ success: false, message: 'Notice not found' });
    }

    if (title !== undefined) notice.title = title;
    if (content !== undefined) notice.content = content;
    if (is_pinned !== undefined) notice.is_pinned = is_pinned ? 1 : 0;

    await notice.save();

    res.json({
      success: true,
      message: 'Notice updated successfully'
    });
  } catch (error) {
    next(error);
  }
};

// DELETE /api/admin/notices/:id
export const deleteNotice = async (req, res, next) => {
  try {
    const { id } = req.params;
    const count = await Notice.destroy({ where: { id } });

    if (count === 0) {
      return res.status(404).json({ success: false, message: 'Notice not found' });
    }

    res.json({
      success: true,
      message: 'Notice deleted successfully'
    });
  } catch (error) {
    next(error);
  }
};
