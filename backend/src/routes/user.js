import express from 'express';
import { db } from '../config/database.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

/**
 * GET /api/user/profile
 * Get current user profile
 */
router.get('/profile', authenticateToken, (req, res) => {
  try {
    const user = db.users.find((u) => u.id === req.user.id);

    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    const userListings = db.listings.filter((l) => l.sellerId === user.id);
    const userReviews = db.reviews.filter((r) => r.sellerId === user.id);

    res.json({
      ...user,
      listingCount: userListings.length,
      reviews: userReviews,
      stats: {
        totalListings: userListings.length,
        totalReviews: userReviews.length,
        averageRating: user.rating,
      },
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch profile' });
  }
});

/**
 * GET /api/user/profile/:userId
 * Get user profile by ID
 */
router.get('/profile/:userId', (req, res) => {
  try {
    const user = db.users.find((u) => u.id === req.params.userId);

    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    const userListings = db.listings.filter((l) => l.sellerId === user.id);
    const userReviews = db.reviews.filter((r) => r.sellerId === user.id);

    res.json({
      ...user,
      listingCount: userListings.length,
      reviews: userReviews,
      stats: {
        totalListings: userListings.length,
        totalReviews: userReviews.length,
        averageRating: user.rating,
      },
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch user profile' });
  }
});

/**
 * PUT /api/user/profile
 * Update user profile
 */
router.put('/profile', authenticateToken, (req, res) => {
  try {
    const user = db.users.find((u) => u.id === req.user.id);

    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    const { firstName, lastName, phone, city, avatar } = req.body;

    if (firstName) user.firstName = firstName;
    if (lastName) user.lastName = lastName;
    if (phone) user.phone = phone;
    if (city) user.city = city;
    if (avatar) user.avatar = avatar;

    res.json(user);
  } catch (error) {
    res.status(500).json({ error: 'Failed to update profile' });
  }
});

/**
 * GET /api/user/listings
 * Get current user's listings
 */
router.get('/listings', authenticateToken, (req, res) => {
  try {
    const userListings = db.listings.filter((l) => l.sellerId === req.user.id);

    res.json(userListings);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch listings' });
  }
});

/**
 * POST /api/user/change-password
 * Change user password
 */
router.post('/change-password', authenticateToken, (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;

    if (!currentPassword || !newPassword) {
      return res.status(400).json({ error: 'Both passwords required' });
    }

    // In a real app, verify current password using bcrypt
    // For now, just accept the request
    res.json({ message: 'Password changed successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to change password' });
  }
});

export default router;
