import { Hall, HallSection, Booking, Notice } from '../models/index.js';
import { Op } from 'sequelize';

// GET /api/home
export const getHomeData = async (req, res, next) => {
  try {
    // 1. Fetch main hall
    const hallRecord = await Hall.findOne({
      where: { status: 'active' },
      order: [['id', 'ASC']]
    });

    let hall = null;
    if (hallRecord) {
      hall = hallRecord.toJSON();
      if (typeof hall.rules === 'string') {
        try { hall.rules = JSON.parse(hall.rules); } catch (e) {}
      }
      if (typeof hall.images === 'string') {
        try { hall.images = JSON.parse(hall.images); } catch (e) {}
      }
    }

    // 2. Today's availability
    const today = new Date().toISOString().split('T')[0];
    let totalSections = 0;
    let bookedSectionsToday = 0;

    if (hall) {
      totalSections = await HallSection.count({ where: { hall_id: hall.id } });

      bookedSectionsToday = await Booking.count({
        where: {
          hall_id: hall.id,
          booking_date: today,
          status: { [Op.in]: ['approved', 'confirmed'] }
        },
        distinct: true,
        col: 'section_id'
      });
    }

    const todayAvailability = {
      date: today,
      total_sections: totalSections,
      booked_sections: bookedSectionsToday,
      available_sections: totalSections - bookedSectionsToday,
      is_fully_booked: totalSections > 0 && bookedSectionsToday >= totalSections
    };

    // 3. Latest Notices
    const notices = await Notice.findAll({
      attributes: ['id', 'title', 'content', 'is_pinned', 'created_at'],
      order: [
        ['is_pinned', 'DESC'],
        ['created_at', 'DESC']
      ],
      limit: 5
    });

    res.json({
      success: true,
      data: {
        hall: hall,
        today_availability: todayAvailability,
        latest_notices: notices
      }
    });
  } catch (error) {
    next(error);
  }
};
