import test, { describe, it, before, after } from 'node:test';
import assert from 'node:assert/strict';
import jwt from 'jsonwebtoken';
import { app } from '../index.js';
import { sequelize, User, Hall, HallSection, EventType, Booking, Payment } from '../models/index.js';
import { validateDates, calculateDurationAndPricing } from '../utils/booking.helper.js';

let server;
let baseUrl;
let userToken;
let adminToken;
let testUser;
let testAdmin;
let testHall;
let testSection;
let testEventType;

// Setup test server and tokens
before(async () => {
  process.env.NODE_ENV = 'test';
  await sequelize.authenticate();

  // Clean up any previous automated test records
  try {
    await sequelize.query("DELETE FROM payments WHERE booking_id IN (SELECT id FROM bookings WHERE booking_date >= '2027-01-01')");
    await sequelize.query("DELETE FROM bookings WHERE booking_date >= '2027-01-01'");
  } catch (cleanErr) {
    console.warn('Initial cleanup error:', cleanErr.message);
  }

  // Find or create test entities
  [testUser] = await User.findOrCreate({
    where: { mobile_number: '9898000001' },
    defaults: { name: 'Automated Test User', role: 'user', is_active: 1 }
  });

  [testAdmin] = await User.findOrCreate({
    where: { mobile_number: '9898000002' },
    defaults: { name: 'Automated Test Admin', role: 'admin', is_active: 1 }
  });

  testHall = await Hall.findOne();
  if (!testHall) {
    testHall = await Hall.create({ name: 'Test Samaj Hall', location: 'Ahmedabad', is_active: 1 });
  }

  [testSection] = await HallSection.findOrCreate({
    where: { name: 'Test AC Auditorium' },
    defaults: { hall_id: testHall.id, capacity: 250, price_per_day: 12000, has_ac: 1 }
  });

  [testEventType] = await EventType.findOrCreate({
    where: { name: 'Test Wedding Ceremony' },
    defaults: { is_active: 1 }
  });

  const secret = process.env.JWT_SECRET || 'testsecret123';
  userToken = jwt.sign({ id: testUser.id, role: testUser.role, mobile_number: testUser.mobile_number }, secret, { expiresIn: '1h' });
  adminToken = jwt.sign({ id: testAdmin.id, role: testAdmin.role, mobile_number: testAdmin.mobile_number }, secret, { expiresIn: '1h' });

  // Start HTTP server on dynamic port
  await new Promise((resolve) => {
    server = app.listen(0, () => {
      const port = server.address().port;
      baseUrl = `http://127.0.0.1:${port}`;
      resolve();
    });
  });
});

after(async () => {
  if (server) {
    await new Promise((resolve) => server.close(resolve));
  }
});

describe('1. Booking Helper Unit Tests', () => {
  it('validateDates should reject invalid date formats', () => {
    const res = validateDates('2026/11/01', '2026-11-02');
    assert.equal(res.isValid, false);
    assert.match(res.message, /format/i);
  });

  it('validateDates should reject past dates', () => {
    const res = validateDates('2020-01-01', '2020-01-02');
    assert.equal(res.isValid, false);
    assert.match(res.message, /past/i);
  });

  it('validateDates should reject end_date before start_date', () => {
    const res = validateDates('2027-05-10', '2027-05-08');
    assert.equal(res.isValid, false);
    assert.match(res.message, /before/i);
  });

  it('validateDates should accept valid single date', () => {
    const res = validateDates('2027-06-15');
    assert.equal(res.isValid, true);
    assert.equal(res.startDate, '2027-06-15');
    assert.equal(res.endDate, '2027-06-15');
  });

  it('validateDates should accept valid date range', () => {
    const res = validateDates('2027-06-15', '2027-06-17');
    assert.equal(res.isValid, true);
    assert.equal(res.startDate, '2027-06-15');
    assert.equal(res.endDate, '2027-06-17');
  });

  it('calculateDurationAndPricing should calculate single day correctly', () => {
    const calc = calculateDurationAndPricing(12000, '2027-06-15', '2027-06-15');
    assert.equal(calc.days, 1);
    assert.equal(calc.totalAmount, 12000);
    assert.equal(calc.advanceAmount, 6000);
  });

  it('calculateDurationAndPricing should calculate multi-day range correctly', () => {
    const calc = calculateDurationAndPricing(12000, '2027-06-15', '2027-06-17');
    assert.equal(calc.days, 3);
    assert.equal(calc.totalAmount, 36000);
    assert.equal(calc.advanceAmount, 18000);
  });
});

describe('2. Booking Endpoints Integration Tests', () => {
  it('GET /api/bookings/event-types should return active event types', async () => {
    const res = await fetch(`${baseUrl}/api/bookings/event-types`);
    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.ok(Array.isArray(body.data));
    assert.ok(body.data.length > 0);
    assert.ok(typeof body.data[0].id === 'number');
    assert.ok(typeof body.data[0].name === 'string');
  });

  it('GET /api/halls/:hallId/sections should return hall sections', async () => {
    const res = await fetch(`${baseUrl}/api/halls/${testHall.id}/sections`);
    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.ok(Array.isArray(body.data));
    assert.ok(body.data.length > 0);
    assert.ok(typeof body.data[0].id === 'number');
    assert.ok(body.data[0].hall_id === testHall.id);
  });

  it('POST /api/bookings/preview should return server-calculated availability & pricing', async () => {
    const res = await fetch(`${baseUrl}/api/bookings/preview`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        booking_date: '2027-08-10',
        end_date: '2027-08-12',
        time_slot: 'morning'
      })
    });

    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.equal(body.data.is_available, true);
    assert.equal(body.data.days, 3);
    assert.equal(body.data.total_amount, 36000);
    assert.equal(body.data.advance_amount, 18000);
  });

  it('POST /api/bookings should reject unauthenticated request with 401', async () => {
    const res = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-08-20',
        time_slot: 'morning',
        guest_count: 50
      })
    });
    assert.equal(res.status, 401);
  });

  it('POST /api/bookings should reject guest_count < 10 with 400', async () => {
    const res = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-08-20',
        time_slot: 'morning',
        guest_count: 5
      })
    });
    assert.equal(res.status, 400);
    const body = await res.json();
    assert.match(body.message, /guest count/i);
  });

  it('POST /api/bookings should reject guest_count > 500 with 400', async () => {
    const res = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-08-20',
        time_slot: 'morning',
        guest_count: 600
      })
    });
    assert.equal(res.status, 400);
    const body = await res.json();
    assert.match(body.message, /guest count/i);
  });
});

describe('3. Booking Lifecycle & Slot Conflict Tests', () => {
  let morningBookingId;
  let morningBookingNumber;

  it('POST /api/bookings should successfully create a morning booking', async () => {
    const res = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-09-10',
        time_slot: 'morning',
        guest_count: 100,
        is_ac: true,
        payment_option: 'half',
        special_note: 'Morning Wedding'
      })
    });

    assert.equal(res.status, 201);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.ok(body.data.id > 0);
    assert.match(body.data.booking_number, /^BK-\d{8}-[A-Z0-9]+$/);
    assert.equal(body.data.status, 'pending');
    assert.equal(body.data.total_amount, 12000);
    assert.equal(body.data.advance_amount, 6000);

    morningBookingId = body.data.id;
    morningBookingNumber = body.data.booking_number;
  });

  it('Coexistence: evening booking on same date and section should succeed', async () => {
    const res = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-09-10',
        time_slot: 'evening',
        guest_count: 80,
        is_ac: true,
        payment_option: 'half'
      })
    });

    assert.equal(res.status, 201);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.ok(body.data.id > 0);
  });

  it('Conflict: another morning booking on same date and section should fail with 409', async () => {
    const res = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-09-10',
        time_slot: 'morning',
        guest_count: 120,
        is_ac: true,
        payment_option: 'full'
      })
    });

    assert.equal(res.status, 409);
    const body = await res.json();
    assert.equal(body.success, false);
    assert.match(body.message, /not available|conflict|already booked/i);
  });

  it('Conflict: full_day booking on same date and section should fail with 409', async () => {
    const res = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-09-10',
        time_slot: 'full_day',
        guest_count: 150,
        is_ac: true,
        payment_option: 'full'
      })
    });

    assert.equal(res.status, 409);
    const body = await res.json();
    assert.equal(body.success, false);
  });
});

describe('4. Payment Submission & Admin Verification Workflow', () => {
  let bookingId;
  let paymentId;
  const testUtr = '987654321012';

  before(async () => {
    // Create fresh single-day booking for payment testing
    const res = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-10-15',
        time_slot: 'full_day',
        guest_count: 200,
        is_ac: true,
        payment_option: 'half'
      })
    });
    const body = await res.json();
    bookingId = body.data.id;
  });

  it('POST /api/payments should reject invalid UTR length with 400', async () => {
    const res = await fetch(`${baseUrl}/api/payments`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        booking_id: bookingId,
        utr_number: '12345'
      })
    });

    assert.equal(res.status, 400);
    const body = await res.json();
    assert.match(body.message, /length|12-digit/i);
  });

  it('POST /api/payments should accept 12-digit UTR and create pending payment', async () => {
    const res = await fetch(`${baseUrl}/api/payments`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        booking_id: bookingId,
        utr_number: testUtr
      })
    });

    assert.equal(res.status, 201);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.equal(body.data.status, 'pending');
    assert.equal(body.data.payment_stage, 'first_half');
    assert.equal(body.data.amount, 6000);
    paymentId = body.data.id || body.data.payment_id;
  });

  it('POST /api/payments should reject duplicate UTR across DB with 409', async () => {
    // Try to use the same UTR on a new booking
    const newBkRes = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-11-01',
        time_slot: 'morning',
        guest_count: 50,
        payment_option: 'full'
      })
    });
    const newBk = await newBkRes.json();

    const res = await fetch(`${baseUrl}/api/payments`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        booking_id: newBk.data.id,
        utr_number: testUtr
      })
    });

    assert.equal(res.status, 409);
    const body = await res.json();
    assert.match(body.message, /already been submitted|already used/i);
  });

  it('POST /api/payments/:id/verify should reject non-admin users with 403', async () => {
    const res = await fetch(`${baseUrl}/api/payments/${paymentId}/verify`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}` // user token, not admin
      }
    });

    assert.equal(res.status, 403);
  });

  it('POST /api/payments/:id/verify should allow admin to verify payment and confirm booking', async () => {
    const res = await fetch(`${baseUrl}/api/payments/${paymentId}/verify`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${adminToken}`
      }
    });

    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.equal(body.data.payment.status, 'verified');
    assert.equal(body.data.booking.status, 'confirmed');
  });

  it('POST /api/payments should allow second half payment after first half is verified', async () => {
    const secondUtr = '987654321099';
    const res = await fetch(`${baseUrl}/api/payments`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        booking_id: bookingId,
        utr_number: secondUtr
      })
    });

    assert.equal(res.status, 201);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.equal(body.data.payment_stage, 'second_half');
    assert.equal(body.data.amount, 6000);

    // Verify second half by admin
    const verifyRes = await fetch(`${baseUrl}/api/payments/${body.data.id || body.data.payment_id}/verify`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${adminToken}`
      }
    });
    assert.equal(verifyRes.status, 200);
  });

  it('GET /api/bookings/my-bookings should return booking with all verified payments', async () => {
    const res = await fetch(`${baseUrl}/api/bookings/my-bookings`, {
      headers: {
        Authorization: `Bearer ${userToken}`
      }
    });

    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.ok(Array.isArray(body.data));

    const found = body.data.find(b => b.id === bookingId);
    assert.ok(found);
    assert.equal(found.paid_amount, 12000);
    assert.equal(found.payment_stage, 'fullyPaid');
    assert.equal(found.payments.length, 2);
  });

  it('POST /api/bookings/:id/cancel should cancel a booking and free up the slot', async () => {
    // Create a new pending booking to cancel
    const newBkRes = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-12-25',
        time_slot: 'morning',
        guest_count: 50,
        payment_option: 'full'
      })
    });
    const newBk = await newBkRes.json();
    const cancelBkId = newBk.data.id;

    // Cancel it
    const cancelRes = await fetch(`${baseUrl}/api/bookings/${cancelBkId}/cancel`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({ reason: 'Family changed date' })
    });

    assert.equal(cancelRes.status, 200);
    const cancelBody = await cancelRes.json();
    assert.equal(cancelBody.success, true);
    assert.equal(cancelBody.data.status, 'cancelled');

    // Slot is now free on 2027-12-25 morning:
    const freeRes = await fetch(`${baseUrl}/api/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${userToken}`
      },
      body: JSON.stringify({
        hall_id: testHall.id,
        section_id: testSection.id,
        event_type_id: testEventType.id,
        booking_date: '2027-12-25',
        time_slot: 'morning',
        guest_count: 60,
        payment_option: 'full'
      })
    });

    assert.equal(freeRes.status, 201);
  });
});
