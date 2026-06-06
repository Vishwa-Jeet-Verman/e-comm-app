# Frontend-Backend Integration Guide

This guide explains how to connect the Flutter frontend to the Node.js/Express backend.

## Architecture Overview

```
┌──────────────────────────────────────────────────────────┐
│                   Flutter Mobile App                      │
│              (Jhamajham Deep Jyoti)                      │
│                                                           │
│  • User Authentication                                   │
│  • Marketplace Browsing                                  │
│  • Chat & Messaging                                      │
│  • Reviews & Ratings                                     │
│  • Wishlist Management                                   │
└──────────────────────────────────────────────────────────┘
                            ↕️
                      HTTP / REST API
                            ↕️
┌──────────────────────────────────────────────────────────┐
│                  Node.js/Express Backend                  │
│              (jhamajham-backend)                          │
│                                                           │
│  • API Endpoints (6 route modules)                       │
│  • JWT Authentication                                    │
│  • Business Logic                                        │
│  • Mock Database (in-memory)                             │
│  • Moodle Integration Layer                              │
└──────────────────────────────────────────────────────────┘
                            ↕️
                    Moodle LMS (future)
```

## Backend Setup

### Step 1: Install Dependencies

```bash
cd jhamajham-backend
npm install
```

### Step 2: Configure Environment

```bash
cp .env.example .env
```

Edit `.env`:
```env
PORT=3000
NODE_ENV=development
JWT_SECRET=your-super-secret-jwt-key-change-this
CORS_ORIGIN=*
```

### Step 3: Start the Server

```bash
npm run dev
```

Server will be available at: **http://localhost:3000**

Verify health check: **http://localhost:3000/health**

## Flutter App Setup

### Step 1: Add HTTP Dependency

The `http` package has been added to `pubspec.yaml`.

```bash
cd "Jhamajham Deep Jyoti"
flutter pub get
```

### Step 2: API Configuration

Update the API base URL in your Flutter app. The `ApiClient` class is pre-configured with:

```dart
static const String _baseUrl = 'http://localhost:3000/api';
```

For different environments, create separate configs:

**Development:**
```dart
const String apiBaseUrl = 'http://localhost:3000/api';
```

**Production:**
```dart
const String apiBaseUrl = 'https://api.jhamajham.com/api';
```

## Authentication Flow

### 1. User Registration

**Flutter Code:**
```dart
final response = await apiClient.post('/auth/register', {
  'email': 'user@example.com',
  'password': 'securePassword',
  'firstName': 'John',
  'lastName': 'Doe',
  'userType': 'buyer', // or 'seller'
});

final token = response['token'];
apiClient.setToken(token);
```

**Backend Response:**
```json
{
  "message": "User registered successfully",
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "id": "1234567890",
    "email": "user@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "role": "buyer"
  }
}
```

### 2. User Login

**Flutter Code:**
```dart
final response = await apiClient.post('/auth/login', {
  'email': 'user@example.com',
  'password': 'securePassword',
});

final token = response['token'];
apiClient.setToken(token);
await tokenStorage.saveToken(token); // Store for session persistence
```

### 3. Token Persistence

Store the token locally for app restart:

```dart
// Save token after login
await tokenStorage.saveToken(token);

// On app startup, retrieve token
final token = await tokenStorage.getToken();
if (token != null) {
  apiClient.setToken(token);
  // Verify token is still valid
  await authController.verifyToken();
}
```

### 4. Token Refresh

Refresh token before expiry (30 days):

```dart
final response = await apiClient.post('/auth/refresh-token', {});
final newToken = response['token'];
apiClient.setToken(newToken);
await tokenStorage.saveToken(newToken);
```

## API Usage Examples

### Marketplace - Get Listings

**Flutter:**
```dart
final response = await apiClient.get('/marketplace/listings?condition=excellent&minPrice=50000&maxPrice=100000');
final listings = (response['listings'] as List)
    .map((l) => MobileListing.fromJson(l))
    .toList();
```

**Backend Response:**
```json
{
  "count": 5,
  "listings": [
    {
      "id": "1",
      "title": "iPhone 14 Pro Max",
      "price": 79999,
      "condition": "excellent",
      "seller": {
        "id": "1",
        "firstName": "John",
        "rating": 4.5
      }
    }
  ]
}
```

### Marketplace - Create Listing (Seller)

**Flutter:**
```dart
final response = await apiClient.post('/marketplace/listings', {
  'title': 'iPhone 14 Pro',
  'description': 'Like new, original charger',
  'price': 75000,
  'condition': 'excellent',
  'category': 'flagship',
  'location': 'Mumbai',
  'specs': {
    'brand': 'Apple',
    'storage': '256GB',
    'color': 'Space Black'
  },
  'images': ['url1', 'url2']
});
```

### Chat - Send Message

**Flutter:**
```dart
final response = await apiClient.post(
  '/chat/conversations/$conversationId/messages',
  {'text': 'Is this still available?'}
);

final message = ChatMessage.fromJson(response);
```

### Reviews - Create Review

**Flutter:**
```dart
final response = await apiClient.post('/reviews', {
  'listingId': 'listing-id',
  'sellerId': 'seller-id',
  'rating': 5,
  'comment': 'Great phone and fast delivery!'
});
```

### Wishlist - Add Listing

**Flutter:**
```dart
await apiClient.post('/wishlist', {
  'listingId': 'listing-id'
});
```

## Error Handling

The `ApiClient` handles common HTTP errors:

```dart
try {
  final response = await apiClient.get('/marketplace/listings');
} on Exception catch (e) {
  if (e.toString().contains('Unauthorized')) {
    // Handle token expiry - redirect to login
  } else if (e.toString().contains('Network error')) {
    // Handle offline mode
  } else {
    // Show generic error
  }
}
```

## Request/Response Flow

### Authenticated Request

```
Flutter App
    ↓
[apiClient.post('/listings', body)]
    ↓
[Header: "Authorization: Bearer <token>"]
    ↓
Express Backend
    ↓
[authenticateToken middleware]
    ↓
[Process request, respond with data]
    ↓
Flutter App
```

### Error Response

```
Backend returns 401 (Unauthorized)
    ↓
ApiClient throws Exception
    ↓
Flutter catches and handles
    ↓
[Redirect to login or refresh token]
```

## Development Testing

### Test Auth Flow

```bash
# Test registration
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "test123",
    "firstName": "Test",
    "lastName": "User",
    "userType": "buyer"
  }'
```

### Test Protected Endpoint

```bash
# Replace TOKEN with actual token from login/register
curl -H "Authorization: Bearer TOKEN" \
  http://localhost:3000/api/user/profile
```

### Mock Data Access

Mock data is initialized on server startup. Access it by:

1. **Register** new users
2. **Login** with default mock accounts:
   - Email: `john@example.com` / Password: `any`
   - Email: `sarah@example.com` / Password: `any`

## Switching Between Mock and Real API

### To use mock data (development):
1. Keep mock repositories in Flutter
2. Don't call backend (skip API client calls)

### To use real backend:
1. Replace mock repository calls with API client calls
2. Update auth controller to call backend login/register
3. Update marketplace controller to fetch listings from backend
4. Update chat controller to use backend conversations API

Example refactor pattern:

**Before (mock):**
```dart
final listings = await mockMarketplaceRepository.getListings();
```

**After (real API):**
```dart
final response = await apiClient.get('/marketplace/listings');
final listings = (response['listings'] as List)
    .map((l) => MobileListing.fromJson(l))
    .toList();
```

## CORS Configuration

The backend includes CORS enabled for development:

```javascript
app.use(cors({
  origin: process.env.CORS_ORIGIN || '*',
  credentials: true,
}));
```

For production, update `.env`:
```env
CORS_ORIGIN=https://yourdomain.com
```

## Database Persistence

**Current:** In-memory (mock data lost on server restart)

**To add persistence:**

1. **PostgreSQL:**
   ```bash
   npm install pg
   ```
   Create connection pool and update `src/config/database.js`

2. **MongoDB:**
   ```bash
   npm install mongoose
   ```
   Create models and update routes

3. **SQLite:**
   ```bash
   npm install sqlite3
   ```
   Lightweight option for development

## Moodle Integration

The backend includes Moodle integration hooks in `src/config/moodle.js`.

To enable real Moodle integration:

1. Configure Moodle credentials in `.env`
2. Update route handlers to call `callMoodleFunction()`

Example - Register user in both backend and Moodle:

```javascript
// In src/routes/auth.js
const moodleUser = await createMoodleUser({
  username: email.split('@')[0],
  password: password,
  firstName: firstName,
  lastName: lastName,
  email: email,
});

const localUser = {
  id: moodleUser.id,
  moodleUserId: moodleUser.id,
  // ... other fields
};
```

## Next Steps

1. ✅ Set up backend server
2. ✅ Configure Flutter to call backend
3. ⬜ Replace mock repositories with real API calls
4. ⬜ Add database persistence (PostgreSQL)
5. ⬜ Implement real-time chat (WebSockets)
6. ⬜ Add file uploads for listing images
7. ⬜ Complete Moodle integration
8. ⬜ Add payment processing
9. ⬜ Deploy to production

## Troubleshooting

### "Connection refused" error
- Ensure backend is running: `npm run dev`
- Check port 3000 is not in use
- Verify API base URL in Flutter app

### "CORS error"
- Backend CORS must allow Flutter app origin
- Update `.env`: `CORS_ORIGIN=*` for development

### "Unauthorized" error
- Token may have expired (30 day expiry)
- Refresh token using `/api/auth/refresh-token`
- Clear stored token and re-login

### "Network timeout"
- Increase timeout in `ApiClient._timeout`
- Check internet connection
- Verify backend is responsive

## Support

For issues or questions, refer to:
- Backend: `jhamajham-backend/README.md`
- Flutter: Look for comments in `lib/src/core/services/api_client.dart`

