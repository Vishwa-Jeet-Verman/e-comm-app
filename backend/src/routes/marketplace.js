import express from 'express';
import { db } from '../config/database.js';
import { authenticateToken, authorize } from '../middleware/auth.js';

const router = express.Router();

const toFrontendListing = (listing) => {
  const specs = listing.specs || listing.specifications || {};
  const seller = db.users.find((u) => u.id === listing.sellerId);
  const brand = listing.brand || specs.brand || '';
  const model = listing.model || specs.model || '';
  const imageUrls = listing.imageUrls || listing.images || [];

  return {
    ...listing,
    title: listing.title || `${brand} ${model}`.trim(),
    brand,
    model,
    imageUrls,
    images: imageUrls,
    specifications: specs,
    specs,
    createdAt: listing.createdAt || listing.postedAt || new Date().toISOString(),
    isApproved: listing.isApproved ?? (listing.status ? listing.status === 'active' : true),
    seller: seller
      ? {
          ...seller,
          name: `${seller.firstName} ${seller.lastName}`.trim(),
        }
      : null,
  };
};

/**
 * GET /api/marketplace/categories
 * Get dynamic categories with listing counts
 */
router.get('/categories', (req, res) => {
  try {
    const categoryMap = new Map();

    for (const listing of db.listings) {
      const raw = typeof listing.category === 'string' ? listing.category.trim() : '';
      if (!raw) {
        continue;
      }
      categoryMap.set(raw, (categoryMap.get(raw) || 0) + 1);
    }

    const categories = Array.from(categoryMap.entries())
      .map(([name, count]) => ({ name, count }))
      .sort((a, b) => b.count - a.count);

    res.json({ count: categories.length, categories });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch categories' });
  }
});

/**
 * GET /api/marketplace/listings
 * Get all listings with optional filters
 */
router.get('/listings', (req, res) => {
  try {
    const { condition, minPrice, maxPrice, search, category } = req.query;

    let listings = [...db.listings];

    // Filter by condition
    if (condition) {
      listings = listings.filter((l) => l.condition === condition);
    }

    // Filter by price range
    if (minPrice) {
      listings = listings.filter((l) => l.price >= parseInt(minPrice));
    }
    if (maxPrice) {
      listings = listings.filter((l) => l.price <= parseInt(maxPrice));
    }

    // Filter by search term
    if (search) {
      const searchLower = search.toLowerCase();
      listings = listings.filter(
        (l) =>
          l.title.toLowerCase().includes(searchLower) ||
          l.description.toLowerCase().includes(searchLower)
      );
    }

    // Filter by category
    if (category) {
      listings = listings.filter((l) => l.category === category);
    }

    res.json({
      count: listings.length,
      listings: listings.map(toFrontendListing),
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch listings' });
  }
});

/**
 * GET /api/marketplace/listings/:id
 * Get listing details
 */
router.get('/listings/:id', (req, res) => {
  try {
    const listing = db.listings.find((l) => l.id === req.params.id);
    if (!listing) {
      return res.status(404).json({ error: 'Listing not found' });
    }

    // Increment views
    listing.views = (listing.views || 0) + 1;

    const seller = db.users.find((u) => u.id === listing.sellerId);
    const reviews = db.reviews.filter((r) => r.listingId === listing.id);

    res.json({
      ...toFrontendListing(listing),
      reviews: reviews.map((r) => ({
        ...r,
        buyer: db.users.find((u) => u.id === r.buyerId),
      })),
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch listing' });
  }
});

/**
 * POST /api/marketplace/listings
 * Create new listing (seller only)
 */
router.post('/listings', authenticateToken, authorize('seller', 'both'), (req, res) => {
  try {
    const {
      title,
      brand,
      model,
      description,
      price,
      condition,
      category,
      specs,
      specifications,
      location,
      images,
      imageUrls,
      isApproved,
    } = req.body;

    if ((!title && !(brand && model)) || !price) {
      return res.status(400).json({ error: 'Title/brand/model and price are required' });
    }

    const mergedSpecs = { ...(specs || {}), ...(specifications || {}) };
    const resolvedBrand = brand || mergedSpecs.brand || '';
    const resolvedModel = model || mergedSpecs.model || title || '';
    mergedSpecs.brand = resolvedBrand;
    mergedSpecs.model = resolvedModel;
    const resolvedImages = images || imageUrls || [];

    const newListing = {
      id: Date.now().toString(),
      sellerId: req.user.id,
      title: title || `${resolvedBrand} ${resolvedModel}`.trim(),
      brand: resolvedBrand,
      model: resolvedModel,
      description: description || '',
      price: parseInt(price),
      condition: condition || 'used',
      category: category || 'General',
      images: resolvedImages,
      imageUrls: resolvedImages,
      specs: mergedSpecs,
      specifications: mergedSpecs,
      location: location || '',
      postedAt: new Date(),
      createdAt: new Date().toISOString(),
      status: isApproved ? 'active' : 'pending',
      isApproved: Boolean(isApproved),
      views: 0,
    };

    db.listings.push(newListing);
    res.status(201).json(toFrontendListing(newListing));
  } catch (error) {
    res.status(500).json({ error: 'Failed to create listing' });
  }
});

/**
 * PUT /api/marketplace/listings/:id
 * Update listing
 */
router.put('/listings/:id', authenticateToken, (req, res) => {
  try {
    const listing = db.listings.find((l) => l.id === req.params.id);
    if (!listing) {
      return res.status(404).json({ error: 'Listing not found' });
    }

    // Check ownership
    if (listing.sellerId !== req.user.id) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    // Update fields
    const {
      title,
      brand,
      model,
      description,
      price,
      condition,
      category,
      location,
      images,
      imageUrls,
      specs,
      specifications,
      status,
      isApproved,
    } = req.body;
    const mergedSpecs = { ...(listing.specs || {}), ...(specs || {}), ...(specifications || {}) };
    if (brand) mergedSpecs.brand = brand;
    if (model) mergedSpecs.model = model;
    if (title) listing.title = title;
    if (brand) listing.brand = brand;
    if (model) listing.model = model;
    if (description) listing.description = description;
    if (price) listing.price = parseInt(price);
    if (condition) listing.condition = condition;
    if (category) listing.category = category;
    if (location) listing.location = location;
    if (images || imageUrls) {
      listing.images = images || imageUrls;
      listing.imageUrls = images || imageUrls;
    }
    if (Object.keys(mergedSpecs).length > 0) {
      listing.specs = mergedSpecs;
      listing.specifications = mergedSpecs;
    }
    if (status) listing.status = status;
    if (typeof isApproved === 'boolean') listing.isApproved = isApproved;

    res.json(toFrontendListing(listing));
  } catch (error) {
    res.status(500).json({ error: 'Failed to update listing' });
  }
});

/**
 * DELETE /api/marketplace/listings/:id
 * Delete listing
 */
router.delete('/listings/:id', authenticateToken, (req, res) => {
  try {
    const index = db.listings.findIndex((l) => l.id === req.params.id);
    if (index === -1) {
      return res.status(404).json({ error: 'Listing not found' });
    }

    const listing = db.listings[index];
    if (listing.sellerId !== req.user.id) {
      return res.status(403).json({ error: 'Unauthorized' });
    }

    db.listings.splice(index, 1);
    res.json({ message: 'Listing deleted' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to delete listing' });
  }
});

export default router;
