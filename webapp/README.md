# AppHealthX Web Application

Node.js REST API backend providing file management services with comprehensive monitoring and cloud integration.

## 🎯 Overview

AppHealthX is a cloud-native web application built with Node.js and Express.js, demonstrating enterprise-level backend development practices with AWS integration, robust error handling, and production-ready observability.

## ✨ Features

### Core Functionality
- **File Management API**: Upload, retrieve, and delete files with validation
- **Health Monitoring**: Comprehensive health check endpoints
- **Cloud Storage**: S3 integration for scalable file storage
- **Database Management**: PostgreSQL with connection pooling
- **Structured Logging**: Winston logger with multiple transports
- **Custom Metrics**: StatsD integration for CloudWatch

### API Capabilities
- RESTful endpoint design
- Request validation and sanitization
- Comprehensive error handling
- Response compression
- CORS configuration
- Request rate limiting

## 📁 Project Structure
```
webapp/
├── src/
│   ├── config/
│   │   ├── database.js          # Database configuration
│   │   ├── logger.js            # Winston logger setup
│   │   └── cloudwatch.js        # CloudWatch metrics config
│   │
│   ├── models/
│   │   ├── User.js              # User model
│   │   └── File.js              # File model
│   │
│   ├── routes/
│   │   ├── health.js            # Health check routes
│   │   ├── files.js             # File management routes
│   │   └── users.js             # User routes
│   │
│   ├── middleware/
│   │   ├── auth.js              # Authentication middleware
│   │   ├── errorHandler.js     # Global error handler
│   │   ├── validation.js        # Request validation
│   │   └── metrics.js           # Metrics collection
│   │
│   ├── services/
│   │   ├── s3Service.js         # S3 operations
│   │   ├── dbService.js         # Database operations
│   │   └── metricsService.js    # Metrics publishing
│   │
│   ├── utils/
│   │   ├── helpers.js           # Utility functions
│   │   └── constants.js         # Application constants
│   │
│   └── app.js                   # Express app configuration
│       server.js                # Server entry point
│
├── tests/
│   ├── unit/                    # Unit tests
│   ├── integration/             # Integration tests
│   └── setup.js                 # Test configuration
│
├── .env.example                 # Environment variables template
├── package.json                 # Dependencies and scripts
├── jest.config.js               # Jest configuration
└── README.md                    # This file
```

## 🚀 Getting Started

### Prerequisites
```bash
# Node.js (v18 or higher)
node --version

# npm or yarn
npm --version

# PostgreSQL (local development)
psql --version

# AWS CLI (for S3 integration)
aws --version
```

### Installation
```bash
# Clone repository
git clone https://github.com/YOUR_USERNAME/AppHealthX.git
cd AppHealthX/webapp

# Install dependencies
npm install

# Copy environment variables
cp .env.example .env

# Edit .env with your configuration
nano .env
```

### Environment Configuration

Create `.env` file with the following variables:
```bash
# Application Configuration
NODE_ENV=development
PORT=3000
HOST=0.0.0.0

# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_NAME=apphealthx
DB_USER=postgres
DB_PASSWORD=your_password
DB_DIALECT=postgres
DB_POOL_MAX=5
DB_POOL_MIN=0
DB_POOL_ACQUIRE=30000
DB_POOL_IDLE=10000

# AWS Configuration
AWS_REGION=us-east-1
AWS_S3_BUCKET=apphealthx-storage
AWS_ACCESS_KEY_ID=your_access_key      # Or use IAM role
AWS_SECRET_ACCESS_KEY=your_secret_key  # Or use IAM role

# Logging Configuration
LOG_LEVEL=info
LOG_FILE=logs/app.log

# Metrics Configuration
STATSD_HOST=localhost
STATSD_PORT=8125
METRICS_ENABLED=true

# Security
JWT_SECRET=your_jwt_secret_here
BCRYPT_ROUNDS=10

# CORS
CORS_ORIGIN=http://localhost:3000

# Rate Limiting
RATE_LIMIT_WINDOW_MS=900000  # 15 minutes
RATE_LIMIT_MAX_REQUESTS=100
```

### Database Setup
```bash
# Create database
createdb apphealthx

# Or using psql
psql -U postgres
CREATE DATABASE apphealthx;
\q

# Run migrations (if applicable)
npm run migrate

# Seed database (optional)
npm run seed
```

### Running the Application
```bash
# Development mode (with hot reload)
npm run dev

# Production mode
npm start

# Run with PM2 (process manager)
pm2 start server.js --name apphealthx
```

**Application should be running at:** `http://localhost:3000`

## 📡 API Documentation

### Health Check Endpoints

#### GET /health
Check application health status

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2025-01-15T10:30:00.000Z",
  "uptime": 3600,
  "environment": "development"
}
```

#### GET /health/db
Check database connectivity

**Response:**
```json
{
  "status": "healthy",
  "database": "connected",
  "latency": 12
}
```

### File Management Endpoints

#### POST /api/v1/files
Upload a file

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/files \
  -H "Content-Type: multipart/form-data" \
  -F "file=@document.pdf" \
  -F "description=Important document"
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "uuid-here",
    "filename": "document.pdf",
    "size": 1024000,
    "uploadDate": "2025-01-15T10:30:00.000Z",
    "url": "https://s3.amazonaws.com/bucket/files/uuid-here"
  }
}
```

#### GET /api/v1/files/:id
Retrieve file metadata

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "uuid-here",
    "filename": "document.pdf",
    "size": 1024000,
    "contentType": "application/pdf",
    "uploadDate": "2025-01-15T10:30:00.000Z",
    "url": "https://s3.amazonaws.com/bucket/files/uuid-here"
  }
}
```

#### DELETE /api/v1/files/:id
Delete a file

**Response:**
```json
{
  "success": true,
  "message": "File deleted successfully"
}
```

### User Endpoints

#### POST /api/v1/users
Create a new user

**Request:**
```json
{
  "email": "user@example.com",
  "password": "SecurePass123!",
  "firstName": "John",
  "lastName": "Doe"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "uuid-here",
    "email": "user@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "createdAt": "2025-01-15T10:30:00.000Z"
  }
}
```

#### GET /api/v1/users/:id
Get user information

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "uuid-here",
    "email": "user@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "createdAt": "2025-01-15T10:30:00.000Z",
    "updatedAt": "2025-01-15T10:30:00.000Z"
  }
}
```

### Error Responses

All endpoints return consistent error format:
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid file format",
    "details": {
      "field": "file",
      "allowedFormats": ["pdf", "jpg", "png"]
    }
  }
}
```

**Common HTTP Status Codes:**
- `200` - Success
- `201` - Created
- `400` - Bad Request
- `401` - Unauthorized
- `404` - Not Found
- `500` - Internal Server Error

## 🗄️ Database Schema

### Users Table
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  account_status VARCHAR(20) DEFAULT 'active'
);

CREATE INDEX idx_users_email ON users(email);
```

### Files Table
```sql
CREATE TABLE files (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  filename VARCHAR(255) NOT NULL,
  original_filename VARCHAR(255) NOT NULL,
  size BIGINT NOT NULL,
  content_type VARCHAR(100),
  s3_key VARCHAR(500) NOT NULL,
  s3_bucket VARCHAR(100) NOT NULL,
  upload_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  last_accessed TIMESTAMP,
  status VARCHAR(20) DEFAULT 'active'
);

CREATE INDEX idx_files_user_id ON files(user_id);
CREATE INDEX idx_files_upload_date ON files(upload_date);
```

## 📊 Logging & Monitoring

### Winston Logger Configuration
```javascript
// Logs are written to:
// - Console (development)
// - File: logs/app.log
// - File: logs/error.log (errors only)
// - CloudWatch Logs (production)

logger.info('User created', { userId: user.id });
logger.error('Database error', { error: err.message });
logger.debug('Query executed', { duration: 45 });
```

### Custom Metrics (StatsD)
```javascript
// Metrics sent to CloudWatch:
metrics.increment('api.requests');
metrics.timing('api.response_time', duration);
metrics.gauge('database.connections', pool.total);
```

**CloudWatch Metrics Collected:**
- API request count
- Response time percentiles (p50, p90, p99)
- Error rates
- Database query duration
- S3 operation latency
- Active connections

### Log Levels
```bash
# Set in .env
LOG_LEVEL=debug  # debug, info, warn, error

# Example log output
{
  "level": "info",
  "message": "File uploaded successfully",
  "timestamp": "2025-01-15T10:30:00.000Z",
  "metadata": {
    "fileId": "uuid-here",
    "size": 1024000,
    "duration": 234
  }
}
```

## 🧪 Testing

### Run Tests
```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:coverage

# Run tests in watch mode
npm run test:watch

# Run specific test file
npm test -- tests/unit/fileService.test.js

# Run integration tests only
npm run test:integration
```

### Test Structure
```javascript
// Example unit test
describe('FileService', () => {
  describe('uploadFile', () => {
    it('should upload file to S3 successfully', async () => {
      const result = await fileService.uploadFile(mockFile);
      expect(result).toHaveProperty('s3Key');
      expect(result.status).toBe('success');
    });

    it('should handle upload errors', async () => {
      const invalidFile = { size: 0 };
      await expect(
        fileService.uploadFile(invalidFile)
      ).rejects.toThrow('Invalid file');
    });
  });
});
```

### Coverage Report
```bash
npm run test:coverage

# Outputs coverage to: coverage/lcov-report/index.html
# Minimum coverage thresholds:
# - Statements: 80%
# - Branches: 75%
# - Functions: 80%
# - Lines: 80%
```

## 🔒 Security

### Implemented Security Features

1. **Authentication**
   - JWT token-based authentication
   - Bcrypt password hashing (10 rounds)
   - Token expiration and refresh

2. **Input Validation**
   - Request body validation
   - File type validation
   - Size limits enforcement
   - SQL injection prevention (parameterized queries)

3. **Rate Limiting**
   - 100 requests per 15 minutes per IP
   - Configurable limits per endpoint

4. **CORS**
   - Configured allowed origins
   - Credentials support
   - Method restrictions

5. **Headers Security**
   - Helmet.js middleware
   - HSTS enabled
   - XSS protection
   - Content Security Policy

6. **Environment Variables**
   - No hardcoded secrets
   - .env files in .gitignore
   - Separate configs per environment

### Security Best Practices
```javascript
// Password validation
const PASSWORD_REGEX = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/;

// File upload restrictions
const ALLOWED_FILE_TYPES = ['image/jpeg', 'image/png', 'application/pdf'];
const MAX_FILE_SIZE = 10 * 1024 * 1024; // 10MB

// SQL injection prevention (using Sequelize ORM)
const user = await User.findOne({
  where: { email: req.body.email } // Parameterized query
});
```

## 🚀 Deployment

### Production Deployment
```bash
# Build for production
npm run build

# Set environment
export NODE_ENV=production

# Start with PM2
pm2 start ecosystem.config.js

# Monitor with PM2
pm2 monit

# View logs
pm2 logs apphealthx
```

### PM2 Configuration
```javascript
// ecosystem.config.js
module.exports = {
  apps: [{
    name: 'apphealthx',
    script: './src/server.js',
    instances: 'max',
    exec_mode: 'cluster',
    env: {
      NODE_ENV: 'development'
    },
    env_production: {
      NODE_ENV: 'production'
    }
  }]
};
```

### Docker Deployment
```dockerfile
# Dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .

EXPOSE 3000

CMD ["node", "src/server.js"]
```
```bash
# Build and run
docker build -t apphealthx .
docker run -p 3000:3000 --env-file .env apphealthx
```

## ⚡ Performance Optimization

### Database Optimization
```javascript
// Connection pooling
const pool = {
  max: 5,
  min: 0,
  acquire: 30000,
  idle: 10000
};

// Query optimization
// Add indexes for frequently queried fields
// Use EXPLAIN ANALYZE for query performance
```

### Caching Strategy
```javascript
// Redis caching (optional enhancement)
const cacheMiddleware = async (req, res, next) => {
  const key = `cache:${req.originalUrl}`;
  const cached = await redis.get(key);
  
  if (cached) {
    return res.json(JSON.parse(cached));
  }
  next();
};
```

### Response Compression
```javascript
// Gzip compression enabled for responses > 1KB
app.use(compression());
```

## 📈 Performance Metrics

**Benchmarks (Local Development):**
- Average Response Time: <200ms
- Database Query Time: <50ms
- S3 Upload Time: ~500ms (depends on file size)
- Concurrent Connections: 100+
- Requests per Second: 500+

## 🐛 Troubleshooting

### Common Issues

**Database Connection Errors**
```bash
# Check PostgreSQL is running
sudo service postgresql status

# Verify connection string
psql -h localhost -U postgres -d apphealthx

# Reset connection pool
npm run db:reset
```

**S3 Upload Failures**
```bash
# Verify AWS credentials
aws sts get-caller-identity

# Check bucket permissions
aws s3 ls s3://apphealthx-storage

# Test S3 access
aws s3 cp test.txt s3://apphealthx-storage/test.txt
```

**Port Already in Use**
```bash
# Find process using port 3000
lsof -i :3000

# Kill process
kill -9 <PID>

# Or use different port in .env
PORT=3001
```

### Debug Mode
```bash
# Enable debug logging
DEBUG=* npm run dev

# Or set in .env
LOG_LEVEL=debug
NODE_ENV=development
```

## 📚 Dependencies

### Production Dependencies
```json
{
  "express": "^4.18.0",           // Web framework
  "pg": "^8.11.0",                // PostgreSQL client
  "sequelize": "^6.35.0",         // ORM
  "aws-sdk": "^2.1500.0",         // AWS services
  "winston": "^3.11.0",           // Logging
  "node-statsd": "^0.1.1",        // Metrics
  "bcrypt": "^5.1.1",             // Password hashing
  "jsonwebtoken": "^9.0.2",       // JWT authentication
  "joi": "^17.11.0",              // Validation
  "helmet": "^7.1.0",             // Security headers
  "cors": "^2.8.5",               // CORS middleware
  "compression": "^1.7.4",        // Response compression
  "express-rate-limit": "^7.1.5", // Rate limiting
  "multer": "^1.4.5-lts.1",       // File uploads
  "dotenv": "^16.3.1"             // Environment variables
}
```

### Development Dependencies
```json
{
  "jest": "^29.7.0",              // Testing framework
  "supertest": "^6.3.3",          // HTTP testing
  "nodemon": "^3.0.2",            // Auto-restart
  "eslint": "^8.55.0",            // Linting
  "prettier": "^3.1.1"            // Code formatting
}
```

## 🔄 Migration Guide

### From Development to Production

1. **Environment Variables**
   - Use AWS Secrets Manager for sensitive data
   - Set `NODE_ENV=production`
   - Configure production database

2. **Database**
   - Run migrations
   - Set up read replicas
   - Configure backups

3. **Monitoring**
   - Enable CloudWatch integration
   - Set up alarms
   - Configure log retention

4. **Security**
   - Use IAM roles (no access keys)
   - Enable SSL/TLS
   - Configure WAF rules

## 🤝 Contributing

### Development Workflow

1. Create feature branch
2. Write tests for new features
3. Ensure all tests pass
4. Run linter and fix issues
5. Submit pull request

### Code Style
```bash
# Run linter
npm run lint

# Auto-fix issues
npm run lint:fix

# Format code
npm run format
```

## 📄 License

MIT License - See main project LICENSE file

---

**Questions or Issues?** Open an issue in the main repository.
