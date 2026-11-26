import { User } from '../models/index.js';

// GET /api/users/profile
export const getProfile = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const user = await User.findByPk(userId, {
      attributes: ['id', 'mobile_number', 'name', 'role', 'preferred_language', 'profile_image', 'created_at']
    });

    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    res.json({
      success: true,
      data: user
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/users/profile
export const updateProfile = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { name, preferred_language } = req.body;

    const user = await User.findByPk(userId);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    if (name !== undefined) user.name = name.trim();
    if (preferred_language !== undefined) user.preferred_language = preferred_language;
    await user.save();

    res.json({
      success: true,
      message: 'Profile updated successfully',
      data: {
        id: user.id,
        mobile_number: user.mobile_number,
        name: user.name,
        role: user.role,
        preferred_language: user.preferred_language,
        profile_image: user.profile_image
      }
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/users/profile-image
export const uploadProfileImage = async (req, res, next) => {
  try {
    const userId = req.user.id;
    if (!req.file) {
      return res.status(400).json({ success: false, message: 'Image file is required' });
    }

    const imageUrl = `/uploads/${req.file.filename}`;

    const user = await User.findByPk(userId);
    if (user) {
      user.profile_image = imageUrl;
      await user.save();
    }

    res.json({
      success: true,
      message: 'Profile image uploaded successfully',
      image_url: imageUrl
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/users/language
export const changeLanguage = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { language } = req.body;

    if (!language) {
      return res.status(400).json({ success: false, message: 'Language code is required' });
    }

    const user = await User.findByPk(userId);
    if (user) {
      user.preferred_language = language;
      await user.save();
    }

    res.json({
      success: true,
      message: 'Language updated successfully',
      preferred_language: language
    });
  } catch (error) {
    next(error);
  }
};
