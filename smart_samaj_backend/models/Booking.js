
import { DataTypes } from 'sequelize';
import sequelize from '../config/db.js';

const Booking = sequelize.define('Booking', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true
  },
  booking_number: {
    type: DataTypes.STRING(50),
    allowNull: false,
    unique: true
  },
  user_id: {
    type: DataTypes.INTEGER,
    allowNull: false
  },
  hall_id: {
    type: DataTypes.INTEGER,
    allowNull: false
  },
  section_id: {
    type: DataTypes.INTEGER,
    allowNull: false
  },
  event_type_id: {
    type: DataTypes.INTEGER,
    allowNull: false
  },
  booking_date: {
    type: DataTypes.DATEONLY,
    allowNull: false
  },
  end_date: {
    type: DataTypes.DATEONLY,
    allowNull: true
  },
  time_slot: {
    type: DataTypes.ENUM('morning', 'evening', 'full_day'),
    allowNull: false,
    defaultValue: 'full_day'
  },
  event_name: {
    type: DataTypes.STRING(150),
    allowNull: false
  },
  guest_count: {
    type: DataTypes.INTEGER,
    defaultValue: 50
  },
  is_ac: {
    type: DataTypes.BOOLEAN,
    defaultValue: false
  },
  special_note: {
    type: DataTypes.STRING(200),
    allowNull: true
  },
  payment_option: {
    type: DataTypes.ENUM('half', 'full'),
    defaultValue: 'half'
  },
  total_amount: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false
  },
  advance_amount: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false
  },
  status: {
    type: DataTypes.ENUM(
      'pending',
      'approved',
      'rejected',
      'confirmed',
      'cancelled'
    ),
    defaultValue: 'pending'
  },
  cancel_reason: {
    type: DataTypes.TEXT,
    allowNull: true
  },
  created_at: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  },
  updated_at: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  }
}, {
  tableName: 'bookings',
  timestamps: false
});

export default Booking;
