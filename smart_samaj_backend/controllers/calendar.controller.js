import { HallSection, Booking, User, EventType } from '../models/index.js';
import { Op } from 'sequelize';

// GET /api/calendar?month=YYYY-MM&hall_id=1
export const getMonthlyAvailability = async (req, res, next) => {
  try {
    const { month, hall_id } = req.query;
    
    // Default to current year-month if not specified
    const now = new Date();
    const targetMonth = month || `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;

    // Get total sections count for hall
    let hallId = parseInt(hall_id, 10) || 1;
    const sections = await HallSection.findAll({ where: { hall_id: hallId } });
    const totalSectionsCount = sections.length;

    // Generate month days
    const [yearStr, mStr] = targetMonth.split('-');
    const daysInMonth = new Date(parseInt(yearStr, 10), parseInt(mStr, 10), 0).getDate();
    const monthStart = `${targetMonth}-01`;
    const monthEnd = `${targetMonth}-${String(daysInMonth).padStart(2, '0')}`;

    // Get all non-cancelled bookings overlapping this month
    const bookings = await Booking.findAll({
      attributes: ['id', 'section_id', 'booking_date', 'end_date', 'status'],
      where: {
        hall_id: hallId,
        status: { [Op.in]: ['pending', 'approved', 'confirmed'] },
        booking_date: { [Op.lte]: monthEnd },
        [Op.or]: [
          { end_date: { [Op.gte]: monthStart } },
          {
            [Op.and]: [
              { end_date: null },
              { booking_date: { [Op.gte]: monthStart } }
            ]
          }
        ]
      }
    });

    const daysList = [];

    for (let day = 1; day <= daysInMonth; day++) {
      const dateStr = `${targetMonth}-${String(day).padStart(2, '0')}`;
      
      // Distinct sections booked on this day
      const bookedSectionIds = new Set();
      bookings.forEach(b => {
        const bStart = String(b.booking_date);
        const bEnd = b.end_date ? String(b.end_date) : bStart;
        if (bStart <= dateStr && bEnd >= dateStr) {
          bookedSectionIds.add(b.section_id);
        }
      });

      const bookedSections = bookedSectionIds.size;

      let status = 'available';
      if (bookedSections > 0 && bookedSections < totalSectionsCount) {
        status = 'partial';
      } else if (bookedSections >= totalSectionsCount && totalSectionsCount > 0) {
        status = 'booked';
      }

      daysList.push({
        date: dateStr,
        status: status,
        total_sections: totalSectionsCount,
        booked_sections: bookedSections,
        available_sections: Math.max(0, totalSectionsCount - bookedSections)
      });
    }

    res.json({
      success: true,
      month: targetMonth,
      hall_id: hallId,
      data: daysList
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/calendar/date/:date?hall_id=1
export const getDateAvailability = async (req, res, next) => {
  try {
    const { date } = req.params;
    const hallId = parseInt(req.query.hall_id, 10) || 1;

    // Get all sections
    const sections = await HallSection.findAll({ where: { hall_id: hallId } });

    // Get bookings overlapping this date
    const bookings = await Booking.findAll({
      where: {
        hall_id: hallId,
        status: { [Op.in]: ['pending', 'approved', 'confirmed'] },
        booking_date: { [Op.lte]: date },
        [Op.or]: [
          { end_date: { [Op.gte]: date } },
          {
            [Op.and]: [
              { end_date: null },
              { booking_date: date }
            ]
          }
        ]
      },
      include: [
        { model: User, as: 'user', attributes: ['name', 'mobile_number'] },
        { model: EventType, as: 'eventType', attributes: ['name'] }
      ]
    });

    const sectionAvailability = sections.map(sec => {
      const existingBooking = bookings.find(b => b.section_id === sec.id);
      return {
        section_id: sec.id,
        section_name: sec.name,
        capacity: sec.capacity,
        price_per_day: sec.price_per_day,
        is_available: !existingBooking,
        booking_details: existingBooking ? {
          booking_id: existingBooking.id,
          booking_number: existingBooking.booking_number,
          event_name: existingBooking.event_name,
          event_type: existingBooking.eventType ? existingBooking.eventType.name : null,
          booked_by: existingBooking.user ? existingBooking.user.name : null,
          contact_number: existingBooking.user ? existingBooking.user.mobile_number : null,
          status: existingBooking.status
        } : null
      };
    });

    res.json({
      success: true,
      date: date,
      hall_id: hallId,
      sections: sectionAvailability
    });
  } catch (error) {
    next(error);
  }
};
