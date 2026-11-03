
import { DataTypes } from 'sequelize';
import sequelize from '../config/db.js';

const HallSection = sequelize.define('HallSection', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true
  },
  hall_id: {
    type: DataTypes.INTEGER,
    allowNull: false
  },
  name: {
    type: DataTypes.STRING(100),
    allowNull: false
  },
  capacity: {
    type: DataTypes.INTEGER,
    defaultValue: 100
  },
  price_per_day: {
    type: DataTypes.DECIMAL(10, 2),
    defaultValue: 0.00
  },
  has_ac: {
    type: DataTypes.BOOLEAN,
    defaultValue: false
  },
  description: {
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
  tableName: 'hall_sections',
  timestamps: false
});

export default HallSection;
