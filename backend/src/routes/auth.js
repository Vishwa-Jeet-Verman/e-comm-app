import express from 'express';
import jwt from 'jsonwebtoken';
import { db, initializeMockData } from '../config/database.js';
import { authenticateToken } from '../middleware/auth.js';

// Initialize mock data on startup
initializeMockData();

const router = express.Router();
const JWT_SECRET = process.env.JWT_SECRET || 'your_jwt_secret_key_here';

/**
 * POST /api/auth/register
 * Register a new user
 */
router.post('/register', (req, res) => {
  try {
    const { email, password, firstName, lastName, name, phone, userType } = req.body;

    // Validation
    const resolvedName = (typeof name === 'string' ? name.trim() : '') || `${firstName || ''} ${lastName || ''}`.trim();
    if (!email || !password || !resolvedName) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    const [resolvedFirstName, ...resolvedLastNameParts] = resolvedName.split(/\s+/);
    const resolvedLastName = resolvedLastNameParts.join(' ');

    // Check if user already exists
    const existingUser = db.users.find((u) => u.email === email);
    if (existingUser) {
      return res.status(409).json({ error: 'User already exists' });
    }

    // Create new user
    const newUser = {
      id: Date.now().toString(),
      username: email.split('@')[0],
      email,
      firstName: firstName || resolvedFirstName,
      lastName: lastName || resolvedLastName,
      phone: phone || '',
      role: userType || 'buyer',
      avatar: `https://api.example.com/avatars/default-${userType}.jpg`,
      city: '',
      rating: 0,
      reviewCount: 0,
      createdAt: new Date(),
    };

    db.users.push(newUser);

    // Generate token
    const token = jwt.sign(
      { id: newUser.id, email: newUser.email, role: newUser.role },
      JWT_SECRET,
      { expiresIn: '30d' }
    );

    res.status(201).json({
      message: 'User registered successfully',
      token,
      user: {
        id: newUser.id,
        email: newUser.email,
        name: `${newUser.firstName} ${newUser.lastName}`.trim(),
        firstName: newUser.firstName,
        lastName: newUser.lastName,
        role: newUser.role,
        phone: newUser.phone,
        city: newUser.city,
        avatar: newUser.avatar,
      },
    });
  } catch (error) {
    res.status(500).json({ error: 'Registration failed', details: error.message });
  }
});

/**
 * POST /api/auth/login
 * Login user
 */
router.post('/login', (req, res) => {
  try {
    const { identifier, email, password } = req.body;
    const loginIdentifier = (identifier || email || '').trim();

    if (!loginIdentifier || !password) {
      return res.status(400).json({ error: 'Email or mobile and password required' });
    }

    // Find user (mock validation)
    const lowerIdentifier = loginIdentifier.toLowerCase();
    const user = db.users.find(
      (u) => u.email.toLowerCase() === lowerIdentifier || u.phone === loginIdentifier
    );
    if (!user) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    // Generate token
    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: '30d' }
    );

    res.json({
      message: 'Login successful',
      token,
      user: {
        id: user.id,
        email: user.email,
        name: `${user.firstName} ${user.lastName}`.trim(),
        firstName: user.firstName,
        lastName: user.lastName,
        role: user.role,
        avatar: user.avatar,
        city: user.city,
        phone: user.phone,
        bio: user.bio || '',
      },
    });
  } catch (error) {
    res.status(500).json({ error: 'Login failed', details: error.message });
  }
});

/**
 * POST /api/auth/refresh-token
 * Refresh JWT token
 */
router.post('/refresh-token', authenticateToken, (req, res) => {
  try {
    const token = jwt.sign(
      { id: req.user.id, email: req.user.email, role: req.user.role },
      JWT_SECRET,
      { expiresIn: '30d' }
    );

    res.json({ token });
  } catch (error) {
    res.status(500).json({ error: 'Token refresh failed' });
  }
});

/**
 * POST /api/auth/logout
 * Logout user (token invalidation would happen on client)
 */
router.post('/logout', authenticateToken, (req, res) => {
  res.json({ message: 'Logged out successfully' });
});

/**
 * GET /api/auth/verify
 * Verify current token
 */
router.get('/verify', authenticateToken, (req, res) => {
  const user = db.users.find((u) => u.id === req.user.id);
  res.json({
    valid: true,
    user: {
      id: user.id,
      email: user.email,
      name: `${user.firstName} ${user.lastName}`.trim(),
      firstName: user.firstName,
      lastName: user.lastName,
      role: user.role,
      phone: user.phone,
      city: user.city,
      avatar: user.avatar,
      bio: user.bio || '',
    },
  });
});

export default router;
