# Jhamajham Deep Jyoti

A full-stack mobile marketplace application for buying and selling mobile phones. Built with Flutter (frontend) and Node.js/Express (backend).

## 📁 Project Structure
<!-- testing -->
```
Jhamajham Deep Jyoti/
├── frontend/                 # Flutter mobile app
│   ├── lib/                 # Dart source code
│   ├── android/             # Android-specific configuration
│   ├── ios/                 # iOS-specific configuration
│   ├── pubspec.yaml         # Flutter dependencies
│   ├── test/                # Unit and widget tests
│   └── README.md            # Frontend documentation
│
├── backend/                 # Node.js REST API server
│   ├── src/
│   │   ├── config/          # Configuration (database, Moodle)
│   │   ├── routes/          # API route handlers
│   │   ├── middleware/      # Authentication, error handling
│   │   └── index.js         # Main server entry point
│   ├── package.json         # Node.js dependencies
│   ├── .env.example         # Environment variables template
│   └── README.md            # Backend documentation
│
├── logo/                    # Brand assets
└── README.md               # This file
```

## 🚀 Quick Start

### Frontend (Flutter)

```bash
cd frontend
flutter pub get
flutter run
```

**Requirements:** Flutter SDK, Xcode (macOS/iOS), Android Studio

### Backend (Node.js)

```bash
cd backend
npm install
cp .env.example .env
npm run dev
```

**Requirements:** Node.js 16+, npm/yarn

## 📱 Features

### Frontend (Flutter)
- User authentication (register, login)
- Browse and search mobile phone listings
- Create and manage listings (sellers)
- Chat with buyers/sellers
- Reviews and ratings system
- Wishlist management
- User profiles with seller ratings

### Backend (Node.js/Express)
- RESTful API with JWT authentication
- User management and authentication
- Marketplace listing CRUD operations
- Real-time chat conversations
- Review and rating system
- Wishlist endpoints
- Mock database (in-memory)
- Moodle LMS integration layer

## 🔗 API Integration

The Flutter app communicates with the backend via REST API:

- **Development:** `http://localhost:3000/api`
- **Production:** Configure in environment variables

See [INTEGRATION_GUIDE.md](backend/INTEGRATION_GUIDE.md) for detailed API documentation and integration examples.

## 🛠️ Technology Stack

### Frontend
- **Flutter** - Mobile UI framework
- **Riverpod** - State management
- **GoRouter** - Navigation
- **HTTP** - API client
- **Cached Network Image** - Image optimization
- **Intl** - Internationalization

### Backend
- **Express.js** - Web framework
- **JWT** - Authentication
- **Axios** - HTTP client (for Moodle)
- **Node.js** - Runtime

## 📚 Documentation

- **[Frontend README](frontend/README.md)** - Flutter app setup and architecture
- **[Backend README](backend/README.md)** - API endpoints and server setup
- **[Integration Guide](backend/INTEGRATION_GUIDE.md)** - Frontend-backend integration details

## 🔐 Environment Configuration

### Backend `.env` Setup

```bash
cd backend
cp .env.example .env
```

Configure these variables:
- `JWT_SECRET` - Secret key for token signing
- `MOODLE_BASE_URL` - Moodle instance URL (optional)
- `MOODLE_API_TOKEN` - Moodle API token (optional)
- `CORS_ORIGIN` - Allowed origins (development: `*`)

## 📦 Deployment

### Frontend
- Build APK/AAB for Android
- Build IPA for iOS
- Deploy to Google Play and App Store

### Backend
- Deploy to cloud platform (Heroku, AWS, DigitalOcean, etc.)
- Use PostgreSQL/MongoDB for persistent database
- Configure production environment variables
- Set up SSL/HTTPS

## 🧪 Testing

### Frontend
```bash
cd frontend
flutter test
```

### Backend
```bash
cd backend
npm test
```

## 📝 Development Workflow

1. **Frontend:** Changes in `frontend/lib/` → `flutter run` for hot reload
2. **Backend:** Changes in `backend/src/` → Server auto-restarts with `npm run dev`
3. **Testing:** Run `flutter test` and `npm test` before commits

## 🐛 Troubleshooting

### Frontend Issues
- **Build fails:** Run `flutter clean && flutter pub get`
- **API connection error:** Ensure backend is running on port 3000
- **Hot reload not working:** Restart the app

### Backend Issues
- **Port 3000 in use:** Kill process or change `PORT` in `.env`
- **CORS errors:** Check `CORS_ORIGIN` in `.env`
- **Token errors:** Verify `JWT_SECRET` is set consistently

## 🔮 Future Enhancements

- [ ] Real-time chat with WebSockets
- [ ] Payment gateway integration
- [ ] Image upload and storage
- [ ] Database persistence (PostgreSQL)
- [ ] Email notifications
- [ ] Push notifications (FCM)
- [ ] Admin dashboard
- [ ] Analytics and reporting

## 📖 API Quick Reference

See [backend/README.md](backend/README.md) for complete API documentation.

**Key Endpoints:**
- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User login
- `GET /api/marketplace/listings` - Browse listings
- `POST /api/marketplace/listings` - Create listing
- `POST /api/chat/conversations` - Start chat
- `POST /api/reviews` - Leave review

## 👥 Team

- **Backend:** Node.js/Express API
- **Frontend:** Flutter mobile app
- **Integration:** Moodle LMS

## 📄 License

MIT

## 🤝 Contributing

1. Create feature branch: `git checkout -b feature/feature-name`
2. Commit changes: `git commit -m 'Add feature'`
3. Push to branch: `git push origin feature/feature-name`
4. Submit pull request

## 📞 Support

For issues or questions:
1. Check the respective README files
2. Review the integration guide
3. Check existing issues
4. Create a new issue with details

---

**Last Updated:** May 13, 2026
**Version:** 1.0.0
