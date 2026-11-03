import { Hall, HallSection } from '../models/index.js';

// GET /api/halls
export const getHalls = async (req, res, next) => {
  try {
    const hallRecords = await Hall.findAll({ where: { status: 'active' } });
    
    const halls = hallRecords.map(h => {
      const hall = h.toJSON();
      if (typeof hall.rules === 'string') {
        try { hall.rules = JSON.parse(hall.rules); } catch (e) {}
      }
      if (typeof hall.images === 'string') {
        try { hall.images = JSON.parse(hall.images); } catch (e) {}
      }
      return hall;
    });

    res.json({
      success: true,
      data: halls
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/halls/:id
export const getHallById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const hallRecord = await Hall.findByPk(id, {
      include: [{ model: HallSection, as: 'sections' }]
    });

    if (!hallRecord) {
      return res.status(404).json({ success: false, message: 'Hall not found' });
    }

    const hall = hallRecord.toJSON();
    if (typeof hall.rules === 'string') {
      try { hall.rules = JSON.parse(hall.rules); } catch (e) {}
    }
    if (typeof hall.images === 'string') {
      try { hall.images = JSON.parse(hall.images); } catch (e) {}
    }

    res.json({
      success: true,
      data: hall
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/halls/:id/sections
export const getHallSections = async (req, res, next) => {
  try {
    const { id } = req.params;
    const sections = await HallSection.findAll({ where: { hall_id: id } });

    res.json({
      success: true,
      data: sections
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/halls/:id/rules
export const getHallRules = async (req, res, next) => {
  try {
    const { id } = req.params;
    const hallRecord = await Hall.findByPk(id, { attributes: ['rules'] });

    if (!hallRecord) {
      return res.status(404).json({ success: false, message: 'Hall not found' });
    }

    let rules = hallRecord.rules;
    if (typeof rules === 'string') {
      try { rules = JSON.parse(rules); } catch (e) {}
    }

    res.json({
      success: true,
      data: rules || []
    });
  } catch (error) {
    next(error);
  }
};
