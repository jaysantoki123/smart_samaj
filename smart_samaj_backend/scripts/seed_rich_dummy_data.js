import mysql from 'mysql2/promise';
import dotenv from 'dotenv';
dotenv.config();

async function seedRichDummyData() {
  console.log('Connecting to MySQL database:', process.env.DB_NAME || 'smart_samaj');
  const conn = await mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'smart_samaj'
  });

  try {
    console.log('--- 1. Seeding Users ---');
    const users = [
      ['Rameshbhai Patel', '9876543210', 'user', 'gu'],
      ['Bhavnaben Patel', '9825012345', 'user', 'gu'],
      ['Amitbhai Shah', '9898011223', 'user', 'en'],
      ['Jigneshbhai Vora', '9724055667', 'user', 'gu'],
      ['Hiteshbhai Santoki', '9879033445', 'user', 'gu'],
      ['Kiranben Mehta', '9428077889', 'user', 'en'],
      ['Pravinbhai Dholakiya', '9824099881', 'user', 'gu']
    ];

    for (const [name, mobile, role, lang] of users) {
      await conn.query(
        `INSERT INTO users (name, mobile_number, role, preferred_language, created_at, updated_at)
         VALUES (?, ?, ?, ?, NOW(), NOW())
         ON DUPLICATE KEY UPDATE name=VALUES(name), role=VALUES(role);`,
        [name, mobile, role, lang]
      );
    }

    // Get user map
    const [userRows] = await conn.query('SELECT id, mobile_number, name FROM users');
    const userMap = {};
    userRows.forEach(u => { userMap[u.mobile_number] = u.id; });
    const defaultUserId = userRows[0]?.id || 1;

    console.log('--- 2. Seeding Notices ---');
    const notices = [
      [
        'Annual General Meeting (સર્વ સામાન્ય સભા 2026)',
        'All community members are cordially invited to the 34th Annual General Meeting on Sunday, 20th December at 10:00 AM in the Main AC Auditorium. Annual audit report and trust activities will be presented.',
        1,
        1
      ],
      [
        'New Guidelines for Hall Catering & Waste Disposal',
        'Please ensure caterers utilize biodegradable plates and designated waste disposal bins. Cooking is permitted only in the ground floor kitchen facility.',
        0,
        1
      ],
      [
        'Youth Sports & Career Counseling Seminar',
        'Organized by the Samaj Youth Forum on Saturday, 28th November at Mini Conference Room from 4:00 PM to 7:00 PM. Expert speakers will guide 10th and 12th standard students.',
        0,
        1
      ],
      [
        'Free Health & Blood Donation Camp',
        'In association with Civil Hospital, a free medical health checkup and voluntary blood donation drive is organized on 15th December at Dining Hall Ground Floor.',
        1,
        1
      ]
    ];

    for (const [title, content, pinned, createdBy] of notices) {
      const [existing] = await conn.query('SELECT id FROM notices WHERE title = ?', [title]);
      if (existing.length === 0) {
        await conn.query(
          `INSERT INTO notices (title, content, is_pinned, created_by, created_at, updated_at)
           VALUES (?, ?, ?, ?, NOW(), NOW())`,
          [title, content, pinned, createdBy]
        );
      }
    }

    console.log('--- 3. Seeding Bookings for November & December 2026 ---');
    const sampleBookings = [
      {
        booking_number: 'BK-202611-001',
        mobile: '9876543210',
        section_id: 1, // Main AC Auditorium
        event_type_id: 1, // Wedding
        booking_date: '2026-11-05',
        time_slot: 'full_day',
        event_name: 'Patel Family Grand Wedding',
        guest_count: 500,
        is_ac: 1,
        special_note: 'Need stage microphone and projector setup',
        total_amount: 15000,
        advance_amount: 7500,
        status: 'confirmed'
      },
      {
        booking_number: 'BK-202611-002',
        mobile: '9825012345',
        section_id: 3, // Mini Conference Room
        event_type_id: 2, // Engagement
        booking_date: '2026-11-12',
        time_slot: 'morning',
        event_name: 'Engagement Ring Ceremony',
        guest_count: 80,
        is_ac: 1,
        special_note: 'Morning tea and snacks arrangement in adjacent foyer',
        total_amount: 3000,
        advance_amount: 1500,
        status: 'confirmed'
      },
      {
        booking_number: 'BK-202611-003',
        mobile: '9898011223',
        section_id: 2, // Dining Hall
        event_type_id: 3, // Birthday
        booking_date: '2026-11-18',
        time_slot: 'evening',
        event_name: '60th Birthday Celebration (ષષ્ઠિપૂર્તિ મહોત્સવ)',
        guest_count: 250,
        is_ac: 0,
        special_note: 'Traditional Gujarati dinner catering',
        total_amount: 5000,
        advance_amount: 2500,
        status: 'confirmed'
      },
      {
        booking_number: 'BK-202611-004',
        mobile: '9724055667',
        section_id: 1, // Main AC Auditorium
        event_type_id: 1, // Wedding
        booking_date: '2026-11-20',
        time_slot: 'full_day',
        event_name: 'Vora & Santoki Wedding Ceremony',
        guest_count: 700,
        is_ac: 1,
        special_note: 'Full venue reservation',
        total_amount: 15000,
        advance_amount: 7500,
        status: 'confirmed'
      },
      {
        booking_number: 'BK-202611-005',
        mobile: '9724055667',
        section_id: 2, // Dining Hall
        event_type_id: 1, // Wedding
        booking_date: '2026-11-20',
        time_slot: 'full_day',
        event_name: 'Wedding Feast & Dinner Reception',
        guest_count: 700,
        is_ac: 0,
        special_note: 'Combined with auditorium booking',
        total_amount: 5000,
        advance_amount: 2500,
        status: 'confirmed'
      },
      {
        booking_number: 'BK-202611-006',
        mobile: '9724055667',
        section_id: 3, // Mini Conference
        event_type_id: 1, // Wedding
        booking_date: '2026-11-20',
        time_slot: 'full_day',
        event_name: 'Bride & Groom Rest Suites',
        guest_count: 50,
        is_ac: 1,
        special_note: 'Full facility reserved for wedding',
        total_amount: 3000,
        advance_amount: 1500,
        status: 'confirmed'
      },
      {
        booking_number: 'BK-202611-007',
        mobile: '9879033445',
        section_id: 1, // Main AC Auditorium
        event_type_id: 4, // Meeting
        booking_date: '2026-11-25',
        time_slot: 'evening',
        event_name: 'Regional Business Forum & Networking',
        guest_count: 350,
        is_ac: 1,
        special_note: 'Awaiting trustee review',
        total_amount: 15000,
        advance_amount: 7500,
        status: 'pending'
      },
      {
        booking_number: 'BK-202611-008',
        mobile: '9428077889',
        section_id: 3, // Mini Conference
        event_type_id: 2, // Engagement
        booking_date: '2026-11-28',
        time_slot: 'morning',
        event_name: 'Mehta Family Saptapadi & Engagement',
        guest_count: 100,
        is_ac: 1,
        special_note: 'Advance payment in process',
        total_amount: 3000,
        advance_amount: 1500,
        status: 'approved'
      },
      {
        booking_number: 'BK-202612-001',
        mobile: '9824099881',
        section_id: 1, // Main AC Auditorium
        event_type_id: 5, // Religious
        booking_date: '2026-12-05',
        time_slot: 'full_day',
        event_name: 'Bhagavad Gita Saptah & Bhajan Sandhya',
        guest_count: 600,
        is_ac: 1,
        special_note: 'Spiritual discourse',
        total_amount: 15000,
        advance_amount: 7500,
        status: 'confirmed'
      },
      {
        booking_number: 'BK-202612-002',
        mobile: '9876543210',
        section_id: 2, // Dining Hall
        event_type_id: 5, // Religious
        booking_date: '2026-12-05',
        time_slot: 'full_day',
        event_name: 'Mahaprasad Lunch for Devotees',
        guest_count: 600,
        is_ac: 0,
        special_note: 'Annakshetra kitchen support',
        total_amount: 5000,
        advance_amount: 2500,
        status: 'confirmed'
      },
      {
        booking_number: 'BK-202612-003',
        mobile: '9898011223',
        section_id: 1, // Main AC Auditorium
        event_type_id: 1, // Wedding
        booking_date: '2026-12-14',
        time_slot: 'full_day',
        event_name: 'Shah & Patel Wedding Ceremony',
        guest_count: 450,
        is_ac: 1,
        special_note: 'Request for sound engineer assistance',
        total_amount: 15000,
        advance_amount: 7500,
        status: 'pending'
      },
      {
        booking_number: 'BK-202612-004',
        mobile: '9825012345',
        section_id: 3, // Mini Conference Room
        event_type_id: 4, // Meeting
        booking_date: '2026-12-22',
        time_slot: 'morning',
        event_name: 'Trustees Executive Committee Meeting',
        guest_count: 25,
        is_ac: 1,
        special_note: 'Quarterly review',
        total_amount: 3000,
        advance_amount: 1500,
        status: 'cancelled'
      }
    ];

    const bookingIds = {};

    for (const b of sampleBookings) {
      const uId = userMap[b.mobile] || defaultUserId;
      const [existing] = await conn.query('SELECT id FROM bookings WHERE booking_number = ?', [b.booking_number]);
      if (existing.length > 0) {
        bookingIds[b.booking_number] = existing[0].id;
        await conn.query(
          `UPDATE bookings SET
             user_id=?, hall_id=1, section_id=?, event_type_id=?, booking_date=?,
             time_slot=?, event_name=?, guest_count=?, is_ac=?, special_note=?,
             total_amount=?, advance_amount=?, status=?, updated_at=NOW()
           WHERE id = ?`,
          [
            uId, b.section_id, b.event_type_id, b.booking_date,
            b.time_slot, b.event_name, b.guest_count, b.is_ac, b.special_note,
            b.total_amount, b.advance_amount, b.status, existing[0].id
          ]
        );
      } else {
        const [res] = await conn.query(
          `INSERT INTO bookings
             (booking_number, user_id, hall_id, section_id, event_type_id, booking_date,
              time_slot, event_name, guest_count, is_ac, special_note, payment_option,
              total_amount, advance_amount, status, created_at, updated_at)
           VALUES
             (?, ?, 1, ?, ?, ?,
              ?, ?, ?, ?, ?, 'half',
              ?, ?, ?, NOW(), NOW())`,
          [
            b.booking_number, uId, b.section_id, b.event_type_id, b.booking_date,
            b.time_slot, b.event_name, b.guest_count, b.is_ac, b.special_note,
            b.total_amount, b.advance_amount, b.status
          ]
        );
        bookingIds[b.booking_number] = res.insertId;
      }
    }

    console.log('--- 4. Seeding Payments ---');
    const payments = [
      {
        booking_no: 'BK-202611-001',
        amount: 7500,
        mode: 'UPI',
        stage: 'first_half',
        utr: 'UPI632189402910',
        status: 'verified',
        verified_by: 2
      },
      {
        booking_no: 'BK-202611-001',
        amount: 7500,
        mode: 'UPI',
        stage: 'second_half',
        utr: 'UPI632199201940',
        status: 'verified',
        verified_by: 2
      },
      {
        booking_no: 'BK-202611-002',
        amount: 3000,
        mode: 'UPI',
        stage: 'full',
        utr: 'UPI632204928103',
        status: 'verified',
        verified_by: 2
      },
      {
        booking_no: 'BK-202611-003',
        amount: 2500,
        mode: 'Bank Transfer',
        stage: 'first_half',
        utr: 'NEFT920184910294',
        status: 'verified',
        verified_by: 2
      },
      {
        booking_no: 'BK-202611-004',
        amount: 7500,
        mode: 'UPI',
        stage: 'first_half',
        utr: 'UPI632219401829',
        status: 'verified',
        verified_by: 2
      },
      {
        booking_no: 'BK-202611-007',
        amount: 7500,
        mode: 'UPI',
        stage: 'first_half',
        utr: 'UPI632228491039',
        status: 'pending',
        verified_by: null
      },
      {
        booking_no: 'BK-202612-003',
        amount: 7500,
        mode: 'UPI',
        stage: 'first_half',
        utr: 'UPI632230194820',
        status: 'pending',
        verified_by: null
      },
      {
        booking_no: 'BK-202612-001',
        amount: 7500,
        mode: 'Cash',
        stage: 'first_half',
        utr: 'CASH-REC-10492',
        status: 'verified',
        verified_by: 2
      }
    ];

    for (const p of payments) {
      const bId = bookingIds[p.booking_no];
      if (!bId) continue;

      const [existing] = await conn.query('SELECT id FROM payments WHERE utr_number = ?', [p.utr]);
      if (existing.length === 0) {
        await conn.query(
          `INSERT INTO payments
             (booking_id, user_id, amount, payment_mode, payment_stage, utr_number, status, verified_by, verified_at, created_at, updated_at)
           VALUES
             (?, ?, ?, ?, ?, ?, ?, ?, IF(? IS NOT NULL, NOW(), NULL), NOW(), NOW())`,
          [bId, defaultUserId, p.amount, p.mode, p.stage, p.utr, p.status, p.verified_by, p.verified_by]
        );
      }
    }

    console.log('--- 5. Ensuring Settings ---');
    const settingsList = [
      ['samaj_name', 'Shree Kadva Patidar Samaj Trust'],
      ['contact_phone', '+91 99999 99999'],
      ['office_address', 'Samaj Bhavan, Ring Road, Rajkot, Gujarat - 360005'],
      ['upi_id', 'smart.samaj@icici'],
      ['advance_payment_percentage', '50'],
      ['cancellation_rules', 'Full refund if cancelled 15 days prior. 50% refund between 7 to 14 days before the event date.']
    ];

    for (const [k, v] of settingsList) {
      await conn.query(
        `INSERT INTO settings (key_name, value_name, updated_at)
         VALUES (?, ?, NOW())
         ON DUPLICATE KEY UPDATE value_name = VALUES(value_name), updated_at = NOW()`,
        [k, v]
      );
    }

    console.log('✅ Dummy data successfully seeded across smart_samaj database!');
  } finally {
    await conn.end();
  }
}

seedRichDummyData().catch(err => {
  console.error('Seeding error:', err);
  process.exit(1);
});
