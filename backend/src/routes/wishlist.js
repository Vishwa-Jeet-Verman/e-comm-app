import express from 'express';
import { db } from '../config/database.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

/**
 * GET /api/wishlist
 * Get user's wishlist
 */
router.get('/', authenticateToken, (req, res) => {
  try {
    const userWishlist = db.wishlist.filter((w) => w.userId === req.user.id);

    const enriched = userWishlist.map((w) => ({
      ...w,
      listing: db.listings.find((l) => l.id === w.listingId),
      seller: db.users.find(
        (u) => u.id === db.listings.find((l) => l.id === w.listingId)?.sellerId
      ),
    }));

    res.json(enriched);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch wishlist' });
  }
});

/**
 * POST /api/wishlist
 * Add listing to wishlist
 */
router.post('/', authenticateToken, (req, res) => {
  try {
    const { listingId } = req.body;

    if (!listingId) {
      return res.status(400).json({ error: 'Listing ID required' });
    }

    // Check if listing exists
    const listing = db.listings.find((l) => l.id === listingId);
    if (!listing) {
      return res.status(404).json({ error: 'Listing not found' });
    }

    // Check if already in wishlist
    const exists = db.wishlist.find(
      (w) => w.userId === req.user.id && w.listingId === listingId
    );

    if (exists) {
      return res.status(409).json({ error: 'Already in wishlist' });
    }

    const wishlistItem = {
      id: Date.now().toString(),
      userId: req.user.id,
      listingId,
      addedAt: new Date(),
    };

    db.wishlist.push(wishlistItem);
    res.status(201).json(wishlistItem);
  } catch (error) {
    res.status(500).json({ error: 'Failed to add to wishlist' });
  }
});

/**
 * DELETE /api/wishlist/:listingId
 * Remove listing from wishlist
 */
router.delete('/:listingId', authenticateToken, (req, res) => {
  try {
    const index = db.wishlist.findIndex(
      (w) => w.userId === req.user.id && w.listingId === req.params.listingId
    );

    if (index === -1) {
      return res.status(404).json({ error: 'Item not in wishlist' });
    }

    db.wishlist.splice(index, 1);
    res.json({ message: 'Removed from wishlist' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to remove from wishlist' });
  }
});

/**
 * GET /api/wishlist/:listingId
 * Check if listing is in wishlist
 */
router.get('/check/:listingId', authenticateToken, (req, res) => {
  try {
    const inWishlist = db.wishlist.some(
      (w) => w.userId === req.user.id && w.listingId === req.params.listingId
    );

    res.json({ inWishlist });
  } catch (error) {
    res.status(500).json({ error: 'Failed to check wishlist' });
  }
});

export default router;
