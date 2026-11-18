import express from 'express';
import cors from 'cors';
import path from 'path';
import dotenv from 'dotenv';
dotenv.config();

import { sequelize } from './models/index.js';
import { errorHandler } from './middleware/error.middleware.js';

// Import Routes
import authRoutes from './routes/auth.routes.js';
import userRoutes from './routes/user.routes.js';
import homeRoutes from './routes/home.routes.js';
import hallRoutes from './routes/hall.routes.js';
import calendarRoutes from './routes/calendar.routes.js';
import bookingRoutes from './routes/booking.routes.js';
import paymentRoutes from './routes/payment.routes.js';
import noticeRoutes from './routes/notice.routes.js';
import notificationRoutes from './routes/notification.routes.js';
import adminRoutes from './routes/admin.routes.js';

const app = express();
const PORT = process.env.PORT || 5000;

// Enable CORS and JSON Parsing
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Serve Uploaded Files Statically
app.use('/uploads', express.static(path.join(process.cwd(), 'uploads')));

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.json({
    status: 'OK',
    message: 'SamajSetu API Server is running',
    timestamp: new Date().toISOString()
  });
});

// API Routes Mount Points
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/home', homeRoutes);
app.use('/api/halls', hallRoutes);
app.use('/api/calendar', calendarRoutes);
app.use('/api/bookings', bookingRoutes);
app.use('/api/payments', paymentRoutes);
app.use('/api/notices', noticeRoutes);
app.use('/api/notifications', notificationRoutes);
app.use('/api/admin', adminRoutes);

// Global Error Handler Middleware
app.use(errorHandler);

// Start Server
let server = null;
if (process.env.NODE_ENV !== 'test' && !process.argv.includes('--test')) {
  server = app.listen(PORT, async () => {
    try {
      await sequelize.authenticate();
      console.log('Database connected successfully via Sequelize.');
      if (process.env.DB_SYNC === 'true') {
        await sequelize.sync({ alter: true });
        console.log('Database tables synchronized successfully.');
      }
    } catch (err) {
      console.error('Unable to connect to database:', err.message);
    }
    console.log(`=================================`);
    console.log(`SamajSetu API Server running on port ${PORT}`);
    console.log(`Health Check: http://localhost:${PORT}/api/health`);
    console.log(`=================================`);
  });
}

export { app, server };
