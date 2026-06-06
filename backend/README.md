# Jhamajham Backend API

REST API backend for Jhamajham Deep Jyoti mobile marketplace. Handles user authentication, marketplace listings, chat, reviews, wishlist, and Moodle integration.

## Features

- **Authentication**: User registration, login, token refresh with JWT
- **Marketplace**: List mobile phones, search, filter, create/update/delete listings
- **Chat**: Real-time conversations between buyers and sellers
- **Reviews**: Rate sellers and leave reviews on transactions
- **Wishlist**: Save favorite listings for later
- **User Management**: Profile management and seller stats
- **Moodle Integration**: Hooks for Moodle LMS backend integration

## Tech Stack

- **Node.js** + **Express.js** - Web framework
- **JWT** - Authentication
- **CORS** - Cross-origin resource sharing
- **Moodle API** - Educational platform integration

## Getting Started

### Prerequisites

- Node.js 16+ and npm/yarn
- Moodle instance (optional, for full integration)

### Installation

```bash
# Navigate to backend directory
cd jhamajham-backend

# Install dependencies
npm install

# Create .env file from example
cp .env.example .env

# Update .env with your configuration
# - Set JWT_SECRET to a secure random string
# - Configure Moodle credentials if using real backend
```

### Running the Server

```bash
# Development mode with auto-reload
npm run dev

# Production mode
npm start
```

Server will be available at `http://localhost:3000`

## API Endpoints

### Authentication

```
POST   /api/auth/register          - Register new user
POST   /api/auth/login             - Login and get token
POST   /api/auth/refresh-token     - Refresh JWT token
POST   /api/auth/logout            - Logout (client-side cleanup)
GET    /api/auth/verify            - Verify token validity
```

### Marketplace

```
GET    /api/marketplace/listings           - Get all listings (with filters)
GET    /api/marketplace/listings/:id       - Get listing details
POST   /api/marketplace/listings           - Create new listing (seller)
PUT    /api/marketplace/listings/:id       - Update listing (seller)
DELETE /api/marketplace/listings/:id       - Delete listing (seller)
```

Query Filters:
- `condition`: excellent, good, fair, poor
- `minPrice`, `maxPrice`: Price range
- `search`: Search in title/description
- `category`: flagship, mid-range, budget, accessories

### Chat

```
GET    /api/chat/conversations                    - Get user's conversations
GET    /api/chat/conversations/:id                - Get conversation details
POST   /api/chat/conversations                    - Create conversation
POST   /api/chat/conversations/:id/messages       - Send message
```

### Reviews

```
GET    /api/reviews/listing/:listingId    - Get reviews for listing
GET    /api/reviews/seller/:sellerId      - Get seller reviews & rating
POST   /api/reviews                       - Create review (buyer)
PUT    /api/reviews/:id                   - Update review (buyer)
DELETE /api/reviews/:id                   - Delete review (buyer)
```

### Wishlist

```
GET    /api/wishlist                 - Get user's wishlist
GET    /api/wishlist/check/:listingId - Check if listing in wishlist
POST   /api/wishlist                 - Add to wishlist
DELETE /api/wishlist/:listingId       - Remove from wishlist
```

### User

```
GET    /api/user/profile                  - Get current user profile
GET    /api/user/profile/:userId          - Get user profile by ID
PUT    /api/user/profile                  - Update user profile
GET    /api/user/listings                 - Get user's listings
POST   /api/user/change-password          - Change password
```

## Authentication

All protected endpoints require a Bearer token in the Authorization header:

```
Authorization: Bearer <token>
```

Tokens are valid for 30 days from issue.

## Example Requests

### Register

```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "secure_password",
    "firstName": "John",
    "lastName": "Doe",
    "userType": "buyer"
  }'
```

### Login

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "secure_password"
  }'
```

### Get Listings

```bash
curl "http://localhost:3000/api/marketplace/listings?condition=excellent&minPrice=50000&maxPrice=100000"
```

### Create Listing (requires auth)

```bash
curl -X POST http://localhost:3000/api/marketplace/listings \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <token>" \
  -d '{
    "title": "iPhone 14 Pro Max",
    "description": "Excellent condition",
    "price": 79999,
    "condition": "excellent",
    "category": "flagship",
    "location": "Mumbai",
    "specs": {
      "brand": "Apple",
      "storage": "256GB",
      "color": "Space Black"
    }
  }'
```

## Moodle Integration

The backend includes placeholders for Moodle LMS integration. To enable:

1. Set up Moodle credentials in `.env`:
   - `MOODLE_BASE_URL`: Your Moodle instance URL
   - `MOODLE_API_TOKEN`: Moodle web service token

2. The `src/config/moodle.js` file provides helper functions:
   - `callMoodleFunction()` - Call any Moodle web service
   - `getMoodleUserByEmail()` - Lookup user in Moodle
   - `createMoodleUser()` - Create user in Moodle
   - `updateMoodleUser()` - Update Moodle user

Currently, the API uses mock data for development. Update the routes to call Moodle functions as needed.

## Project Structure

```
jhamajham-backend/
├── src/
│   ├── config/
│   │   ├── database.js        - Mock database & seed data
│   │   └── moodle.js          - Moodle API integration
│   ├── middleware/
│   │   ├── auth.js            - JWT authentication middleware
│   │   └── errorHandler.js    - Error handling
│   ├── routes/
│   │   ├── auth.js            - Authentication endpoints
│   │   ├── marketplace.js      - Listings endpoints
│   │   ├── chat.js            - Chat endpoints
│   │   ├── reviews.js         - Reviews endpoints
│   │   ├── wishlist.js        - Wishlist endpoints
│   │   └── user.js            - User profile endpoints
│   └── index.js               - Main server file
├── package.json
├── .env.example
└── README.md
```

## Connecting to Flutter Frontend

Update your Flutter app's API base URL to point to this backend:

```dart
const String apiBaseUrl = 'http://localhost:3000/api';
```

The Flutter app includes mock repositories that can be swapped for real API calls using the HttpClient or Dio package.

## Future Enhancements

- [ ] Database integration (PostgreSQL/MongoDB)
- [ ] Real-time chat with WebSockets
- [ ] File upload for listing images
- [ ] Payment gateway integration (Stripe/Razorpay)
- [ ] Email notifications
- [ ] Push notifications
- [ ] Admin dashboard
- [ ] Analytics and reporting
- [ ] Enhanced Moodle integration
- [ ] API documentation (Swagger/OpenAPI)

## License

MIT

## Authors

Jhamajham Team
