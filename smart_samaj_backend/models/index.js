import sequelize from '../config/db.js';
import User from './User.js';
import Otp from './Otp.js';
import RefreshToken from './RefreshToken.js';
import Hall from './Hall.js';
import HallSection from './HallSection.js';
import EventType from './EventType.js';
import Booking from './Booking.js';
import Payment from './Payment.js';
import Notice from './Notice.js';
import Notification from './Notification.js';
import Setting from './Setting.js';

// Associations
User.hasMany(RefreshToken, { foreignKey: 'user_id' });
RefreshToken.belongsTo(User, { foreignKey: 'user_id' });

Hall.hasMany(HallSection, { foreignKey: 'hall_id', as: 'sections' });
HallSection.belongsTo(Hall, { foreignKey: 'hall_id', as: 'hall' });

User.hasMany(Booking, { foreignKey: 'user_id' });
Booking.belongsTo(User, { foreignKey: 'user_id', as: 'user' });

Hall.hasMany(Booking, { foreignKey: 'hall_id' });
Booking.belongsTo(Hall, { foreignKey: 'hall_id', as: 'hall' });

HallSection.hasMany(Booking, { foreignKey: 'section_id' });
Booking.belongsTo(HallSection, { foreignKey: 'section_id', as: 'section' });

EventType.hasMany(Booking, { foreignKey: 'event_type_id' });
Booking.belongsTo(EventType, { foreignKey: 'event_type_id', as: 'eventType' });

Booking.hasMany(Payment, { foreignKey: 'booking_id', as: 'payments' });
Booking.hasOne(Payment, { foreignKey: 'booking_id', as: 'payment' });
Payment.belongsTo(Booking, { foreignKey: 'booking_id', as: 'booking' });

User.hasMany(Payment, { foreignKey: 'user_id' });
Payment.belongsTo(User, { foreignKey: 'user_id', as: 'user' });

User.hasMany(Notice, { foreignKey: 'created_by' });
Notice.belongsTo(User, { foreignKey: 'created_by', as: 'author' });

User.hasMany(Notification, { foreignKey: 'user_id' });
Notification.belongsTo(User, { foreignKey: 'user_id', as: 'user' });

export {
  sequelize,
  User,
  Otp,
  RefreshToken,
  Hall,
  HallSection,
  EventType,
  Booking,
  Payment,
  Notice,
  Notification,
  Setting
};
