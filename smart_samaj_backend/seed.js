import { sequelize, User, Hall, HallSection, EventType, Notice, Setting } from './models/index.js';
import fs from 'fs';
import path from 'path';

async function seedDatabase() {
  try {
    console.log('Connecting to database and running schema DDL...');
    const schemaPath = path.join(process.cwd(), 'schema.sql');
    const sql = fs.readFileSync(schemaPath, 'utf8');

    const statements = sql
      .split(/;\s*$/m)
      .map(s => s.trim())
      .filter(s => s.length > 0);

    for (let statement of statements) {
      await sequelize.query(statement);
    }
    await sequelize.sync({ alter: true });
    console.log('Database tables created/synced successfully.');

    // 1. Seed Admin User
    let [admin] = await User.findOrCreate({
      where: { mobile_number: '9999999999' },
      defaults: {
        mobile_number: '9999999999',
        name: 'Samaj Admin',
        role: 'admin',
        preferred_language: 'gu'
      }
    });
    console.log('Admin user ensured: 9999999999');

    // 2. Seed Default User
    await User.findOrCreate({
      where: { mobile_number: '9876543210' },
      defaults: {
        mobile_number: '9876543210',
        name: 'Rameshbhai Patel',
        role: 'user',
        preferred_language: 'gu'
      }
    });
    console.log('Default user ensured: 9876543210');

    // 3. Seed Main Hall
    const countHalls = await Hall.count();
    let hallId;
    if (countHalls === 0) {
      const hall = await Hall.create({
        name: 'Samaj Community Hall & Cultural Center',
        address: 'Station Road, Near Town Park, Anand, Gujarat 388001',
        contact_number: '+91 98765 43210',
        description: 'Spacious community hall equipped with modern dining facilities, air conditioning, and ample parking space.',
        rules: JSON.stringify([
          'No loud music allowed after 10:00 PM',
          'Alcohol and tobacco products strictly prohibited',
          'Advance payment must be completed 3 days prior to event',
          'Property damage charges will be deducted from security deposit'
        ]),
        images: JSON.stringify([
          'https://images.unsplash.com/photo-1519167758481-83f550bb49b3',
          'https://images.unsplash.com/photo-1464366400600-7168b8af9bc3'
        ]),
        status: 'active'
      });
      hallId = hall.id;
      console.log('Default Hall created.');
    } else {
      const firstHall = await Hall.findOne();
      hallId = firstHall.id;
    }

    // 4. Seed Hall Sections
    const countSections = await HallSection.count({ where: { hall_id: hallId } });
    if (countSections === 0) {
      await HallSection.bulkCreate([
        { hall_id: hallId, name: 'Main AC Auditorium', capacity: 800, price_per_day: 15000.00, description: 'Fully air-conditioned main hall suitable for large weddings and receptions.' },
        { hall_id: hallId, name: 'Dining Hall Ground Floor', capacity: 400, price_per_day: 5000.00, description: 'Spacious dining hall with serving counters and kitchen facilities.' },
        { hall_id: hallId, name: 'Mini Conference Room', capacity: 100, price_per_day: 3000.00, description: 'Ideal for small executive meetings, engagements, and family gatherings.' }
      ]);
      console.log('Default Hall Sections created.');
    }

    // 5. Seed Event Types
    const countEventTypes = await EventType.count();
    if (countEventTypes === 0) {
      await EventType.bulkCreate([
        { name: 'Lagna (Wedding Ceremony)', description: 'Full day wedding ceremony and rituals' },
        { name: 'Sangeet / Mehendi', description: 'Evening celebration event' },
        { name: 'Birthday / Anniversary', description: 'Family function and celebration' },
        { name: 'Samaj Meeting', description: 'Community organizational meeting' },
        { name: 'Other Event', description: 'Custom community function' }
      ]);
      console.log('Default Event Types created.');
    }

    // 6. Seed Notices
    const countNotices = await Notice.count();
    if (countNotices === 0) {
      await Notice.bulkCreate([
        { title: 'Annual General Meeting 2026', content: 'All Samaj members are invited to attend the Annual General Meeting on Sunday 15th August at 10 AM in Main Hall.', is_pinned: 1, created_by: admin.id },
        { title: 'Hall Booking Discount for Members', content: 'Special 10% discount on weekday bookings for registered Samaj members.', is_pinned: 0, created_by: admin.id }
      ]);
      console.log('Default Notices created.');
    }

    // 7. Seed Settings
    const countSettings = await Setting.count();
    if (countSettings === 0) {
      await Setting.bulkCreate([
        { key_name: 'upi_id', value_name: 'samajsetu@upi', description: 'UPI Payment Receiver ID' },
        { key_name: 'bank_account', value_name: 'Account: 1234567890, IFSC: SBIN0001234, Name: Samaj Community Trust', description: 'Bank Account details' },
        { key_name: 'contact_phone', value_name: '+91 98765 43210', description: 'Primary Helpline Contact Number' },
        { key_name: 'terms_and_conditions', value_name: '1. Advance payment is required for confirmation.\n2. Cancellation policy applies as per rules.', description: 'App Terms and Conditions' }
      ]);
      console.log('Default Settings created.');
    }

    console.log('Database Seeding Completed Successfully!');
    process.exit(0);
  } catch (error) {
    console.error('Error seeding database:', error);
    process.exit(1);
  }
}

seedDatabase();
