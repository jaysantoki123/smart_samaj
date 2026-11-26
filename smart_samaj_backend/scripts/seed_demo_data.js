import mysql from 'mysql2/promise';
import dotenv from 'dotenv';
dotenv.config();

async function seed() {
  const conn = await mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'smart_samaj'
  });

  console.log('Updating event types...');
  await conn.query(`
    UPDATE event_types SET name = 'Wedding (લગ્ન)' WHERE id = 1;
  `);
  await conn.query(`
    UPDATE event_types SET name = 'Engagement (સગાઈ)' WHERE id = 2;
  `);
  await conn.query(`
    UPDATE event_types SET name = 'Birthday (જન્મદિવસ)' WHERE id = 3;
  `);
  await conn.query(`
    UPDATE event_types SET name = 'Meeting (બેઠક)' WHERE id = 4;
  `);
  await conn.query(`
    UPDATE event_types SET name = 'Religious (ધાર્મિક પ્રસંગ)' WHERE id = 5;
  `);
  await conn.query(`
    UPDATE event_types SET name = 'Other (અન્ય)' WHERE id = 6;
  `);

  console.log('Updating hall_sections has_ac flags...');
  await conn.query(`
    UPDATE hall_sections SET has_ac = 1 WHERE id = 1;
  `);
  await conn.query(`
    UPDATE hall_sections SET has_ac = 0 WHERE id = 2;
  `);
  await conn.query(`
    UPDATE hall_sections SET has_ac = 1 WHERE id = 3;
  `);

  const [events] = await conn.query('SELECT id, name, is_active FROM event_types');
  console.log('Event types:', events);

  const [sections] = await conn.query('SELECT id, name, price_per_day, has_ac FROM hall_sections');
  console.log('Hall sections:', sections);

  await conn.end();
  console.log('Done!');
}

seed().catch(err => {
  console.error(err);
  process.exit(1);
});

