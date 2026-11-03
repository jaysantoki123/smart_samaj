import jwt from 'jsonwebtoken';
export const authenticateToken = (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ success: false, message: 'Access token required' });
    }

    const token = authHeader.split(' ')[1];

    // 1. Verify and decode the token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    // 2. Assign the decoded payload to req.user (using the correct variable)
    req.user = decoded;

    // 3. Debugging logs (using the correct variable)
    console.log('========== AUTH DEBUG ==========');
    console.log('User ID:', decoded.id);
    console.log('Mobile:', decoded.mobile_number);
    console.log('Role:', decoded.role);
    console.log('================================');

    // 4. Call next() exactly once at the very end
    next();

  } catch (error) {
    return res.status(403).json({ success: false, message: 'Invalid or expired token' });
  }
};


export const requireAdmin = (req, res, next) => {
  if (!req.user || req.user.role !== 'admin') {
    return res.status(403).json({
      success: false,
      message: 'Admin access required'
    });
  }

  next();
};