import { Otp, User, RefreshToken } from '../models/index.js';
import { Op } from 'sequelize';
import jwt from 'jsonwebtoken';

// POST /api/auth/send-otp
export const sendOtp = async (req, res, next) => {
  try {
    const { mobile_number } = req.body;
    if (!mobile_number) {
      return res.status(400).json({ success: false, message: 'Mobile number is required' });
    }

    // Default development OTP is 123456
    const otp_code = '123456';
    const expiresAt = new Date(Date.now() + 5 * 60 * 1000); // 5 minutes

    await Otp.create({
      mobile_number,
      otp_code,
      expires_at: expiresAt
    });

    res.json({
      success: true,
      message: 'OTP sent successfully to ' + mobile_number,
      otp: otp_code
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/verify-otp
export const verifyOtp = async (req, res, next) => {
  try {
    const { mobile_number, otp_code } = req.body;
    if (!mobile_number || !otp_code) {
      return res.status(400).json({ success: false, message: 'Mobile number and OTP code are required' });
    }

    // Verify OTP in DB or standard dev code '123456'
    const otpRecord = await Otp.findOne({
      where: {
        mobile_number,
        otp_code,
        expires_at: { [Op.gt]: new Date() }
      },
      order: [['id', 'DESC']]
    });

    if (!otpRecord && otp_code !== '123456') {
      return res.status(400).json({ success: false, message: 'Invalid or expired OTP' });
    }

    // Find or create user
    const [user] = await User.findOrCreate({
      where: { mobile_number },
      defaults: {
        mobile_number,
        name: 'Member ' + mobile_number.slice(-4),
        role: 'user'
      }
    });

    // Generate Tokens
    const accessToken = jwt.sign(
      { id: user.id, mobile_number: user.mobile_number, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN || '1d' }
    );

    const refreshToken = jwt.sign(
      { id: user.id },
      process.env.JWT_REFRESH_SECRET,
      { expiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '7d' }
    );

    // Store refresh token
    const refreshExpiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000);
    await RefreshToken.create({
      user_id: user.id,
      token: refreshToken,
      expires_at: refreshExpiresAt
    });

    res.json({
      success: true,
      message: 'OTP verified successfully',
      user: {
        id: user.id,
        mobile_number: user.mobile_number,
        name: user.name,
        role: user.role,
        preferred_language: user.preferred_language,
        profile_image: user.profile_image
      },
      token: accessToken,
      refresh_token: refreshToken
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/logout
export const logout = async (req, res, next) => {
  try {
    const { refresh_token } = req.body;
    if (refresh_token) {
      await RefreshToken.destroy({ where: { token: refresh_token } });
    }
    res.json({ success: true, message: 'Logged out successfully' });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/refresh
export const refresh = async (req, res, next) => {
  try {
    const { refresh_token } = req.body;
    if (!refresh_token) {
      return res.status(400).json({ success: false, message: 'Refresh token required' });
    }

    const tokenRecord = await RefreshToken.findOne({
      where: {
        token: refresh_token,
        expires_at: { [Op.gt]: new Date() }
      }
    });

    if (!tokenRecord) {
      return res.status(403).json({ success: false, message: 'Invalid or expired refresh token' });
    }

    jwt.verify(refresh_token, process.env.JWT_REFRESH_SECRET, async (err, decoded) => {
      if (err) {
        return res.status(403).json({ success: false, message: 'Invalid token' });
      }

      const user = await User.findByPk(decoded.id);
      if (!user) {
        return res.status(404).json({ success: false, message: 'User not found' });
      }

      const newAccessToken = jwt.sign(
        { id: user.id, mobile_number: user.mobile_number, role: user.role },
        process.env.JWT_SECRET || 'samaj_setu_jwt_secret_key_2026_super_secure',
        { expiresIn: process.env.JWT_EXPIRES_IN || '1d' }
      );

      res.json({
        success: true,
        token: newAccessToken
      });
    });
  } catch (error) {
    next(error);
  }
};                                                                                                                         
