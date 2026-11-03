import { DataTypes } from 'sequelize';
import sequelize from '../config/db.js';

const EventType = sequelize.define('EventType', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true
  },
  name: {
    type: DataTypes.STRING(100),
    allowNull: false
  },
  description: {
    type: DataTypes.TEXT,
    allowNull: true
  },
  is_active: {
    type: DataTypes.TINYINT,
    defaultValue: 1
  }
}, {
  tableName: 'event_types',
  timestamps: false
});

export default EventType;
