require('dotenv').config(); // Load environment variables from .env file
const express = require('express');
const { sequelize } = require('./models');
const healthzRoutes = require('./routes/healthz'); // Health check routes
const cicdRoutes = require('./routes/cicd'); //demo
const filesRouter = require('./routes/files');
const { v4: uuidv4 } = require('uuid');
const logger = require('./config/logger');
const { apiMetrics } = require('./config/metrics');

const app = express();

// Request ID and logging middleware
app.use((req, res, next) => {
    // Add request ID
    const requestId = req.headers['x-request-id'] || uuidv4();
    req.requestId = requestId;
    res.setHeader('X-Request-ID', requestId);

    // Log the incoming request
    logger.log({
        level: 'http',
        message: `Incoming request: ${req.method} ${req.originalUrl}`,
        requestId,
        method: req.method,
        url: req.originalUrl,
        ip: req.ip,
        userAgent: req.headers['user-agent']
    });

    // Log response completion
    res.on('finish', () => {
        logger.log({
            level: 'http',
            message: `Request completed: ${req.method} ${req.originalUrl} - ${res.statusCode}`,
            requestId,
            method: req.method,
            url: req.originalUrl,
            statusCode: res.statusCode
        });
    });

    next();
});

// Apply API metrics middleware
app.use(apiMetrics);

// Custom middleware to handle JSON parsing errors
app.use(express.json({
    strict: true, // Ensure only valid JSON is accepted
    verify: (req, res, buf, encoding) => {
        try {
            JSON.parse(buf.toString('utf8')); // Attempt to parse the JSON
        } catch (error) {
            // If JSON is invalid, throw a 400 error
            res.status(400).set('Cache-Control', 'no-cache').end();
            throw new Error('Invalid JSON');
        }
    }
}));

// Health check route
app.use('/healthz', healthzRoutes);
app.use('/cicd', cicdRoutes);

app.use('/', filesRouter);

// Handle unsupported routes
app.use((req, res) => {
    res.status(404).set('Cache-Control', 'no-cache').end();
});

// Global error handler
app.use((err, req, res, next) => {
    logger.error({
        message: `Error processing request: ${err.message}`,
        error: err.stack,
        requestId: req.requestId
    });

    // Don't overwrite headers if they are already sent
    if (!res.headersSent) {
        res.status(500).set('Cache-Control', 'no-cache').end();
    }
});

// Sync database and start server
const PORT = process.env.PORT || 8080;
sequelize.sync()
    .then(() => {
        logger.info('Database synchronized');
        app.listen(PORT, () => logger.info(`Server running on port ${PORT}`));
    })
    .catch(err => {
        logger.error('Database connection failed:', err);
        process.exit(1); // Exit the process with a failure code if DB connection fails
    });

module.exports = app;