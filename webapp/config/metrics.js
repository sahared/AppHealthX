const StatsD = require('hot-shots');
const logger = require('./logger');

// Initialize StatsD client for metrics
const statsd = new StatsD({
    host: 'localhost',
    port: 8125,
    prefix: 'webapp.',
    errorHandler: (error) => {
        logger.error(`StatsD error: ${error.message}`);
    }
});

// Middleware to track API requests
const apiMetrics = (req, res, next) => {
    const start = Date.now();

    // Create a normalized path for metrics (replace variable parts like IDs with placeholders)
    let metricPath = req.path;

    // Convert /v1/file/123 to /v1/file/:id to avoid metric explosion
    metricPath = metricPath.replace(/\/(\d+)$/g, '/:id');

    // Create a clean path for metric names
    const cleanPath = metricPath.replace(/\//g, '_').replace(/^_/, '') || 'root';
    const method = req.method.toLowerCase();
    const metricKey = `api.${method}.${cleanPath}`;

    // Count API call
    statsd.increment(metricKey);

    // Track response time
    const originalEnd = res.end;
    res.end = function(...args) {
        const duration = Date.now() - start;
        statsd.timing(`${metricKey}.time`, duration);

        // Track status code
        statsd.increment(`${metricKey}.${res.statusCode}`);

        return originalEnd.apply(this, args);
    };

    next();
};

// Function to measure database query time
const timeDbOperation = async (operationName, operation) => {
    const start = Date.now();
    try {
        return await operation();
    } finally {
        const duration = Date.now() - start;
        statsd.timing(`database.${operationName}.time`, duration);
    }
};

// Function to measure S3 operation time
const timeS3Operation = async (operationName, operation) => {
    const start = Date.now();
    try {
        return await operation();
    } finally {
        const duration = Date.now() - start;
        statsd.timing(`s3.${operationName}.time`, duration);
    }
};

module.exports = {
    statsd,
    apiMetrics,
    timeDbOperation,
    timeS3Operation
};