import express from 'express';
import { db } from '../config/database.js';

const router = express.Router();

/**
 * GET /api/orders
 * Return all orders (development only)
 */
router.get('/', (req, res) => {
  res.json({ count: db.orders.length, orders: db.orders });
});

/**
 * POST /api/orders
 * Create a new order from checkout
 */
router.post('/', (req, res) => {
  try {
    const {
      listingId,
      listingTitle,
      sellerId,
      buyerName,
      buyerPhone,
      address,
      city,
      state,
      pincode,
      paymentMethod,
      amount,
      platformFee,
      totalAmount,
    } = req.body;

    if (!listingId || !buyerName || !buyerPhone || !address || !city || !state || !pincode || !paymentMethod) {
      return res.status(400).json({ error: 'Missing required checkout fields' });
    }

    const listing = db.listings.find((l) => l.id === listingId);

    const order = {
      id: `order-${Date.now()}`,
      listingId,
      listingTitle: listing?.title || listingTitle || 'Mobile listing',
      sellerId: listing?.sellerId || sellerId || 'unknown-seller',
      buyer: {
        name: buyerName,
        phone: buyerPhone,
        address,
        city,
        state,
        pincode,
      },
      paymentMethod,
      amount: Number(amount ?? listing?.price ?? 0),
      platformFee: Number(platformFee ?? 0),
      totalAmount: Number(totalAmount ?? listing?.price ?? 0),
      status: 'placed',
      createdAt: new Date().toISOString(),
    };

    db.orders.unshift(order);
    return res.status(201).json({ message: 'Order placed successfully', order });
  } catch (error) {
    return res.status(500).json({ error: 'Failed to place order' });
  }
});

export default router;
