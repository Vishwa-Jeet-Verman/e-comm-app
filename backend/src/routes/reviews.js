import express from 'express';
import { db } from '../config/database.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

/**
 * GET /api/reviews/listing/:listingId
 * Get reviews for a listing
 */
router.get('/listing/:listingId', (req, res) => {
  try {
    const reviews = db.reviews.filter((r) => r.listingId === req.params.listingId);

    const enriched = reviews.map((r) => ({
      ...r,
      buyer: db.users.find((u) => u.id === r.buyerId),
    }));

    res.json(enriched);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch reviews' });
  }
});

/**
 * GET /api/reviews/seller/:sellerId
 * Get reviews for a seller
 */
router.get('/seller/:sellerId', (req, res) => {
  try {
    const reviews = db.reviews.filter((r) => r.sellerId === req.params.sellerId);

    const enriched = reviews.map((r) => ({
      ...r,
      listing: db.listings.find((l) => l.id === r.listingId),
      buyer: db.users.find((u) => u.id === r.buyerId),
    }));

    // Calculate average rating
    const avgRating =
      reviews.length > 0
        ? (reviews.reduce((sum, r) => sum + r.rating, 0) / reviews.length).toFixed(1)
        : 0;

    res.json({
      reviews: enriched,
      average: parseFloat(avgRating),
      count: reviews.length,
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch seller reviews' });
  }
});

/**
 * POST /api/reviews
 * Create review (buyer only)
 */
router.post('/', authenticateToken, (req, res) => {
  try {
    const { listingId, sellerId, rating, comment } = req.body;

    if (!listingId || !sellerId || !rating) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    if (rating < 1 || rating > 5) {
      return res.status(400).json({ error: 'Rating must be between 1 and 5' });
    }

    // Check if already reviewed
    const existingReview = db.reviews.find(
      (r) =>
        r.listingId === listingId &&
        r.buyerId === req.user.id &&
        r.sellerId === sellerId
    );

    if (existingReview) {
      return res.status(409).json({ error: 'Review already exists for this listing' });
    }

    const review = {
      id: Date.now().toString(),
      listingId,
      sellerId,
      buyerId: req.user.id,
      rating: parseInt(rating),
      comment: comment || '',
      createdAt: new Date(),
    };

    db.reviews.push(review);

    // Update seller rating
    const sellerReviews = db.reviews.filter((r) => r.sellerId === sellerId);
    const avgRating =
      sellerReviews.reduce((sum, r) => sum + r.rating, 0) / sellerReviews.length;

    const seller = db.users.find((u) => u.id === sellerId);
    if (seller) {
      seller.rating = parseFloat(avgRating.toFixed(1));
      seller.reviewCount = sellerReviews.length;
    }

    res.status(201).json(review);
  } catch (error) {
    res.status(500).json({ error: 'Failed to create review' });
  }
});

/**
 * PUT /api/reviews/:id
 * Update review
 */
router.put('/:id', authenticateToken, (req, res) => {
  try {
    const review = db.reviews.find((r) => r.id === req.params.id);
    if (!review) {
      return res.status(404).json({ error: 'Review not found' });
    }

    if (review.buyerId !== req.user.id) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    const { rating, comment } = req.body;
    if (rating && (rating < 1 || rating > 5)) {
      return res.status(400).json({ error: 'Rating must be between 1 and 5' });
    }

    if (rating) review.rating = parseInt(rating);
    if (comment) review.comment = comment;

    res.json(review);
  } catch (error) {
    res.status(500).json({ error: 'Failed to update review' });
  }
});

/**
 * DELETE /api/reviews/:id
 * Delete review
 */
router.delete('/:id', authenticateToken, (req, res) => {
  try {
    const index = db.reviews.findIndex((r) => r.id === req.params.id);
    if (index === -1) {
      return res.status(404).json({ error: 'Review not found' });
    }

    const review = db.reviews[index];
    if (review.buyerId !== req.user.id) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    db.reviews.splice(index, 1);
    res.json({ message: 'Review deleted' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to delete review' });
  }
});

export default router;
