const path = require('node:path');
require('dotenv').config({ path: path.join(__dirname, '.env') });

const express = require('express');
const cors = require('cors');
const pool = require('./src/config/database');
require('./src/services/objectStorage').assertProductionStorage();

const app = express();
const port = process.env.PORT || 5000;
if (process.env.NODE_ENV === 'production') app.set('trust proxy', 1);

app.disable('x-powered-by');
app.use((_req, res, next) => {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
  res.setHeader('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
  next();
});

// FRONTEND_URL is preferred; retain CLIENT_ORIGIN for existing deployments.
const allowedOrigins = [
  ...(process.env.FRONTEND_URLS || '').split(',').map(origin => origin.trim()).filter(Boolean),
  process.env.FRONTEND_URL || process.env.CLIENT_ORIGIN,
].filter(Boolean);
if (process.env.NODE_ENV !== 'production') {
  allowedOrigins.push(
    'http://localhost:5173',
    'http://localhost:5174',
    'http://127.0.0.1:5173',
    'http://127.0.0.1:5174'
  );
}
app.use(cors({
  origin: [...new Set(allowedOrigins)],
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));
app.use(express.json());
app.use('/api/auth', require('./src/routes/authRoutes'));
app.use('/api/admin', require('./src/routes/adminRoutes'));
app.use('/api/student', require('./src/routes/studentRoutes'));
app.use('/api/lecturer', require('./src/routes/lecturerRoutes'));
app.use('/api/mentor', require('./src/routes/mentorRoutes'));
app.use('/api/documents', require('./src/routes/documentRoutes'));
app.use('/api/notifications', require('./src/routes/notificationRoutes'));
app.use('/api/reference', require('./src/routes/referenceRoutes'));

app.get('/api/health', (_req, res) => {
  res.json({
    success: true,
    message: 'Internship Management API is running',
  });
});

app.get('/api/health/database', async (_req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({
      success: true,
      status: 'ok',
    });
  } catch {
    console.error('PostgreSQL health check failed.');
    res.status(500).json({
      success: false,
      status: 'unavailable',
    });
  }
});

app.listen(port, async () => {
  console.log(`Internship Management API listening on port ${port}`);
  try {
    await pool.query('SELECT 1');
    console.log('Ket noi PostgreSQL thanh cong');
  } catch {
    console.error('Ket noi PostgreSQL that bai. Kiem tra DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD va dich vu PostgreSQL.');
  }
});
