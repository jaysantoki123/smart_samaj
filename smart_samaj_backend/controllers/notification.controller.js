import { Notification } from '../models/index.js';

// GET /api/notifications
export const getNotifications = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const notifications = await Notification.findAll({
      where: { user_id: userId },
      order: [['created_at', 'DESC']]
    });

    const unreadCount = notifications.filter(n => !n.is_read).length;

    res.json({
      success: true,
      unread_count: unreadCount,
      data: notifications
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/notifications/read/:id
export const markAsRead = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { id } = req.params;

    if (id === 'all') {
      await Notification.update(
        { is_read: 1 },
        { where: { user_id: userId } }
      );
    } else {
      await Notification.update(
        { is_read: 1 },
        { where: { id: id, user_id: userId } }
      );
    }

    res.json({
      success: true,
      message: 'Notification(s) marked as read'
    });
  } catch (error) {
    next(error);
  }
};
