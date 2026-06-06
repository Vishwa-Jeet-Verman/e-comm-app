# Environment Configuration Guide

This document explains the environment configuration files for both frontend and backend.

## 📁 File Structure

```
Jhamajham Deep Jyoti/
├── frontend/
│   ├── .env              (Development configuration - DO NOT commit)
│   ├── .env.example      (Template - safe to commit)
│   └── .env.production   (Optional - Production config)
│
├── backend/
│   ├── .env              (Development configuration - DO NOT commit)
│   ├── .env.example      (Template - safe to commit)
│   └── .env.production   (Optional - Production config)
```

## Frontend Configuration

### Location: `frontend/.env`

**Available Variables:**

| Variable | Description | Default | Values |
|----------|-------------|---------|--------|
| `API_BASE_URL` | Backend API endpoint | `http://localhost:3000/api` | URL |
| `API_TIMEOUT` | API request timeout (seconds) | `30` | Number |
| `APP_ENV` | Environment | `development` | `development`, `staging`, `production` |
| `APP_DEBUG` | Enable debug logging | `true` | `true`, `false` |
| `APP_NAME` | App display name | `Jhamajham Deep Jyoti` | String |
| `ENABLE_MOCK_DATA` | Use mock data instead of API | `true` | `true`, `false` |
| `ENABLE_REAL_API` | Make real API calls | `false` | `true`, `false` |
| `LOG_LEVEL` | Logging verbosity | `debug` | `debug`, `info`, `warn`, `error` |
| `THEME_MODE` | UI theme | `system` | `light`, `dark`, `system` |

### Development Setup

```bash
cd frontend
cp .env.example .env
# Update .env with local development values (optional - defaults should work)
flutter run
```

### Accessing Env in Flutter

Create a configuration class to access env variables:

```dart
class AppConfig {
  static const String apiBaseUrl = 'http://localhost:3000/api';
  static const bool enableMockData = true;
  static const bool enableRealApi = false;
  static const int apiTimeout = 30;
}
```

Or use the `flutter_dotenv` package:

```bash
flutter pub add flutter_dotenv
```

Then in `pubspec.yaml`:
```yaml
assets:
  - .env
```

In code:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

final apiUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/api';
```

### Switching Between Mock & Real API

**Development (Mock):**
```env
ENABLE_MOCK_DATA=true
ENABLE_REAL_API=false
```

**Production (Real API):**
```env
ENABLE_MOCK_DATA=false
ENABLE_REAL_API=true
API_BASE_URL=https://api.jhamajham.com/api
```

## Backend Configuration

### Location: `backend/.env`

**Available Variables:**

| Variable | Description | Default | Example |
|----------|-------------|---------|---------|
| `PORT` | Server port | `3000` | `3000`, `8080` |
| `NODE_ENV` | Environment | `development` | `development`, `production` |
| `JWT_SECRET` | Token signing key | ⚠️ **CHANGE THIS** | Random 32+ chars |
| `API_VERSION` | API version | `v1` | `v1`, `v2` |
| `API_TIMEOUT` | Request timeout (ms) | `30000` | `30000` |
| `MOODLE_BASE_URL` | Moodle instance URL | (optional) | `https://moodle.com` |
| `MOODLE_API_TOKEN` | Moodle API token | (optional) | Token string |
| `MOODLE_ADMIN_USER` | Moodle admin user | (optional) | Username |
| `DB_TYPE` | Database type | (optional) | `postgresql`, `mongodb` |
| `DB_HOST` | Database host | (optional) | `localhost` |
| `DB_PORT` | Database port | (optional) | `5432` |
| `DB_NAME` | Database name | (optional) | `jhamajham_db` |
| `DB_USER` | Database user | (optional) | Username |
| `DB_PASSWORD` | Database password | (optional) | Password |
| `CORS_ORIGIN` | CORS allowed origins | `*` | `*`, `https://domain.com` |
| `MAX_FILE_SIZE` | Max upload size (bytes) | `5242880` | `5242880` |
| `UPLOAD_DIR` | Upload directory | `./uploads` | Path |
| `LOG_LEVEL` | Log verbosity | `debug` | `debug`, `info`, `warn`, `error` |
| `LOG_FORMAT` | Log format | `combined` | `combined`, `json` |

### Development Setup

```bash
cd backend
cp .env.example .env
npm install
npm run dev
```

The `.env` file is already configured with sensible defaults for local development.

### Environment-Specific Configuration

#### Development (`.env`)
```env
PORT=3000
NODE_ENV=development
JWT_SECRET=dev-secret-key-12345
CORS_ORIGIN=*
LOG_LEVEL=debug
```

#### Staging (`.env.staging`)
```env
PORT=3000
NODE_ENV=staging
JWT_SECRET=staging-secret-key-change-this
CORS_ORIGIN=https://staging.jhamajham.com
LOG_LEVEL=info
```

#### Production (`.env.production`)
```env
PORT=3000
NODE_ENV=production
JWT_SECRET=<GENERATE_STRONG_SECRET>
CORS_ORIGIN=https://jhamajham.com
LOG_LEVEL=warn
DB_HOST=db.production.com
DB_NAME=jhamajham_prod
```

### Using Environment Files

```bash
# Development (uses .env)
npm run dev

# Staging
NODE_ENV=staging npm start

# Production
NODE_ENV=production npm start
```

Or use `dotenv-cli`:

```bash
npm install -D dotenv-cli

# Development
npx dotenv -e .env npm run dev

# Production
npx dotenv -e .env.production npm start
```

## Security Guidelines

### 🔒 Secrets Management

1. **Never commit `.env` files** - They contain secrets
   - Add to `.gitignore` (already done)

2. **Generate strong JWT_SECRET** (32+ characters):
   ```bash
   # Generate random string
   openssl rand -hex 32
   ```

3. **Different secrets per environment**:
   - Development: Can be simple (included in example)
   - Staging: Generated secret
   - Production: Strong random secret (store in vault)

4. **Store secrets securely**:
   - GitHub Secrets (CI/CD)
   - AWS Secrets Manager
   - HashiCorp Vault
   - 1Password / LastPass

### ✅ .env.example Best Practices

- Include `.env.example` in git ✅
- All values should be non-sensitive
- Include comments explaining each variable
- Use realistic placeholder values
- Update when adding new variables

### ❌ Never include in .env.example

- Real API keys
- Real database credentials
- Real JWT secrets
- Personal information

## CI/CD Integration

### GitHub Actions Example

```yaml
- name: Setup Backend Environment
  run: |
    cp backend/.env.example backend/.env
    echo "JWT_SECRET=${{ secrets.JWT_SECRET }}" >> backend/.env
    echo "DB_PASSWORD=${{ secrets.DB_PASSWORD }}" >> backend/.env
```

### Docker Example

```dockerfile
# Use build arguments for secrets
ARG JWT_SECRET
ARG DB_PASSWORD

ENV JWT_SECRET=$JWT_SECRET
ENV DB_PASSWORD=$DB_PASSWORD
```

## Troubleshooting

### Frontend Issues

**"API connection refused"**
- Verify `API_BASE_URL` matches running backend
- Check backend is running: `npm run dev` in `backend/` folder
- Verify port 3000 is not blocked

**"Using mock data instead of real API"**
- Set `ENABLE_MOCK_DATA=false` and `ENABLE_REAL_API=true`
- Ensure `API_BASE_URL` points to backend

### Backend Issues

**"CORS error"**
- Check `CORS_ORIGIN` allows frontend domain
- For development: use `*`
- For production: specify exact domain

**"Port already in use"**
- Change `PORT` in `.env`
- Or kill process: `lsof -i :3000`

**"JWT token invalid"**
- Ensure `JWT_SECRET` is same across deployments
- Token expires after 30 days by default

## Quick Reference

### Reset to Defaults

```bash
# Frontend
cd frontend
cp .env.example .env

# Backend
cd backend
cp .env.example .env
```

### Check Configuration

```bash
# Frontend (in Flutter code)
// Read from your config class or dotenv package

# Backend
cd backend
npm run dev
# Look for startup message with config values
```

### Document New Variables

When adding new environment variables:

1. Add to `.env.example` with default/placeholder
2. Add to this documentation
3. Update README.md if user-facing
4. Add comments in code using the variable

## Additional Resources

- [Flutter Dotenv Package](https://pub.dev/packages/flutter_dotenv)
- [Node Dotenv](https://www.npmjs.com/package/dotenv)
- [12 Factor App - Config](https://12factor.net/config)
- [GitHub Secrets](https://docs.github.com/en/actions/security-guides/encrypted-secrets)
