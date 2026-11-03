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
    let hallId = hall_id || 1;
    const sections = await HallSection.findAll({ where: { hall_id: hallId } });
    const totalSectionsCount = sections.length;

    // Get all non-cancelled bookings in this month
    const bookings = await Booking.findAll({
      attributes: ['id', 'section_id', 'booking_date', 'status'],
      where: {
        hall_id: hallId,
        booking_date: { [Op.like]: `${targetMonth}-%` },
        status: { [Op.in]: ['pending', 'approved', 'confirmed'] }
      }
    });

    // Group bookings by date
    const bookingMap = {};
    bookings.forEach(b => {
      const dateStr = String(b.booking_date);
      if (!bookingMap[dateStr]) {
        bookingMap[dateStr] = [];
      }
      bookingMap[dateStr].push(b);
    });

    // Generate month days
    const [yearStr, mStr] = targetMonth.split('-');
    const daysInMonth = new Date(parseInt(yearStr), parseInt(mStr), 0).getDate();
    const daysList = [];

    for (let day = 1; day <= daysInMonth; day++) {
      const dateStr = `${targetMonth}-${String(day).padStart(2, '0')}`;
      const dayBookings = bookingMap[dateStr] || [];
      const bookedSections = dayBookings.length;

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
      hall_id: parseInt(hallId),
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
    const hallId = req.query.hall_id || 1;

    // Get all sections
    const sections = await HallSection.findAll({ where: { hall_id: hallId } });

    // Get bookings on date
    const bookings = await Booking.findAll({
      where: {
        hall_id: hallId,
        booking_date: date,
        status: { [Op.in]: ['pending', 'approved', 'confirmed'] }
      },
      include: [
        { model: User, as: 'user', attributes: ['name'] },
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
          status: existingBooking.status
        } : null
      };
    });

    res.json({
      success: true,
      date: date,
      hall_id: parseInt(hallId),
      sections: sectionAvailability
    });
  } catch (error) {
    next(error);
  }
};
