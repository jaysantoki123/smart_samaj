import { Booking } from '../models/index.js';
import { Op } from 'sequelize';

export const ACTIVE_BOOKING_STATUSES = ['pending', 'approved', 'confirmed'];
export const VALID_TIME_SLOTS = ['morning', 'evening', 'full_day'];
export const VALID_PAYMENT_OPTIONS = ['half', 'full'];

/**
 * Returns today's date in YYYY-MM-DD format (IST timezone preferred)
 */
export const getTodayDateString = () => {
  try {
    return new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' }).format(new Date());
  } catch (_) {
    return new Date().toISOString().split('T')[0];
  }
};

/**
 * Validates dates format and range
 */
export const validateDates = (bookingDate, endDate) => {
  const dateRegex = /^\d{4}-\d{2}-\d{2}$/;
  if (!dateRegex.test(bookingDate)) {
    return { isValid: false, message: 'Invalid booking_date format (expected YYYY-MM-DD)' };
  }

  const effectiveEnd = endDate || bookingDate;
  if (!dateRegex.test(effectiveEnd)) {
    return { isValid: false, message: 'Invalid end_date format (expected YYYY-MM-DD)' };
  }

  const today = getTodayDateString();
  if (bookingDate < today) {
    return { isValid: false, message: 'Booking date cannot be in the past' };
  }

  if (effectiveEnd < bookingDate) {
    return { isValid: false, message: 'End date cannot be before booking date' };
  }

  return { isValid: true, startDate: bookingDate, endDate: effectiveEnd };
};

/**
 * Calculates duration in days (inclusive) and amounts based on database section pricing
 */
export const calculateDurationAndPricing = (sectionPricePerDay, startDate, endDate) => {
  const startMs = new Date(`${startDate}T00:00:00Z`).getTime();
  const endMs = new Date(`${endDate}T00:00:00Z`).getTime();
  const days = Math.floor((endMs - startMs) / 86400000) + 1;

  const pricePerDay = Number(sectionPricePerDay) || 0;
  const totalAmount = Math.round(pricePerDay * days * 100) / 100;
  const advanceAmount = Math.round(totalAmount * 0.5 * 100) / 100;

  return {
    days,
    totalAmount,
    advanceAmount,
    fullAmount: totalAmount
  };
};

/**
 * Checks for date and time slot conflicts
 */
export const getBookingConflict = async ({
  sectionId,
  startDate,
  endDate,
  timeSlot,
  excludeId = null,
  transaction = null
}) => {
  const where = {
    section_id: sectionId,
    status: {
      [Op.in]: ACTIVE_BOOKING_STATUSES
    },
    booking_date: {
      [Op.lte]: endDate
    },
    [Op.and]: [
      {
        [Op.or]: [
          {
            end_date: {
              [Op.gte]: startDate
            }
          },
          {
            [Op.and]: [
              { end_date: null },
              {
                booking_date: {
                  [Op.gte]: startDate
                }
              }
            ]
          }
        ]
      }
    ]
  };

  if (excludeId !== null) {
    where.id = { [Op.ne]: excludeId };
  }

  const queryOptions = { where };
  if (transaction) {
    queryOptions.transaction = transaction;
    queryOptions.lock = transaction.LOCK?.UPDATE;
  }

  const overlappingBookings = await Booking.findAll(queryOptions);

  for (const existing of overlappingBookings) {
    const existingSlot = existing.time_slot;
    if (timeSlot === 'full_day') {
      return existing; // full_day conflicts with morning, evening, full_day
    }
    if (existingSlot === 'full_day') {
      return existing; // existing full_day conflicts with any requested slot
    }
    if (timeSlot === existingSlot) {
      return existing; // morning conflicts with morning; evening with evening
    }
    // morning and evening on same day/range do not conflict
  }

  return null;
};

