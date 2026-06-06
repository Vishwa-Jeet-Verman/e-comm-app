/**
 * Database Configuration
 * Currently uses in-memory storage for development
 * Can be extended with PostgreSQL, MongoDB, etc.
 */

// In-memory storage (for development)
export const db = {
  users: [],
  listings: [],
  reviews: [],
  wishlist: [],
  orders: [],
};

/**
 * Initialize mock data for development
 */
export const initializeMockData = () => {
  // Mock users
  db.users = [
    {
      id: 'user-admin',
      username: 'admin',
      email: 'admin@demo.com',
      firstName: 'Admin',
      lastName: 'User',
      role: 'admin',
      avatar: 'https://i.pravatar.cc/300?img=5',
      phone: '+91 90000 00000',
      city: 'Ahmedabad',
      rating: 5,
      reviewCount: 0,
      createdAt: new Date('2025-01-15'),
    },
    {
      id: 'user-1',
      username: 'buyer',
      email: 'buyer@demo.com',
      firstName: 'Aarav',
      lastName: 'Patel',
      role: 'buyer',
      avatar: 'https://i.pravatar.cc/300?img=12',
      phone: '+91 98765 43210',
      city: 'Ahmedabad',
      rating: 4.8,
      reviewCount: 12,
      createdAt: new Date('2025-02-20'),
    },
    {
      id: 'user-2',
      username: 'seller',
      email: 'seller@demo.com',
      firstName: 'Meera',
      lastName: 'Shah',
      role: 'seller',
      avatar: 'https://i.pravatar.cc/300?img=32',
      phone: '+91 99887 77665',
      city: 'Surat',
      rating: 4.8,
      reviewCount: 24,
      createdAt: new Date('2025-02-20'),
    },
  ];

  // Mock listings
  db.listings = [
    {
      id: '1',
      sellerId: 'user-2',
      title: 'iPhone 14 Pro Max',
      description: 'Excellent condition, original charger included',
      price: 79999,
      condition: 'excellent',
      category: 'mobile',
      images: ['https://api.example.com/images/iphone14-1.jpg'],
      specs: {
        brand: 'Apple',
        model: 'iPhone 14 Pro Max',
        storage: '256GB',
        color: 'Space Black',
        ram: '6GB',
      },
      location: 'Mumbai',
      postedAt: new Date('2025-05-10'),
      status: 'active',
      views: 156,
    },
    {
      id: '2',
      sellerId: 'user-2',
      title: 'Sony WH-1000XM5',
      description: 'Noise-canceling headphones with case',
      price: 24999,
      condition: 'excellent',
      category: 'electronics',
      images: ['https://api.example.com/images/sony-headphones.jpg'],
      specs: {
        brand: 'Sony',
        model: 'WH-1000XM5',
        color: 'Black',
      },
      location: 'Delhi',
      postedAt: new Date('2025-05-11'),
      status: 'active',
      views: 84,
    },
    {
      id: '3',
      sellerId: 'user-2',
      title: 'Dell XPS 13',
      description: 'Ultrabook laptop with charger',
      price: 89999,
      condition: 'good',
      category: 'laptop',
      images: ['https://api.example.com/images/dell-xps13.jpg'],
      specs: {
        brand: 'Dell',
        model: 'XPS 13',
        ram: '16GB',
      },
      location: 'Bengaluru',
      postedAt: new Date('2025-05-12'),
      status: 'active',
      views: 61,
    },
    {
      id: '4',
      sellerId: 'user-1',
      title: 'Denim Jacket',
      description: 'New denim jacket with tags',
      price: 2499,
      condition: 'new',
      category: 'clothes',
      images: ['https://api.example.com/images/denim-jacket.jpg'],
      specs: {
        brand: 'H&M',
        size: 'L',
        color: 'Blue',
      },
      location: 'Pune',
      postedAt: new Date('2025-05-13'),
      status: 'active',
      views: 29,
    },
  ];

  // Mock reviews
  db.reviews = [
    {
      id: '1',
      listingId: '1',
      buyerId: 'user-1',
      sellerId: 'user-2',
      rating: 5,
      comment: 'Great phone, fast delivery!',
      createdAt: new Date('2025-05-12'),
    },
  ];

  // Mock orders
  db.orders = [];
};

export default db;
