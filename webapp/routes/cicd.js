const express = require('express');
const router = express.Router();
const { sequelize, HealthCheck } = require('../models');
const logger = require('../config/logger');
const { timeDbOperation } = require('../config/metrics');

// Health check route to check service health and database connection
router.get('/', async (req, res) => {
    try {
        // Ensure the request body is empty
        if (Object.keys(req.body).length !== 0) {
            logger.warn({
                message: 'Health check failed: Request body should be empty',
                requestId: req.requestId
            });
            return res.status(400).set('Cache-Control', 'no-cache').end(); // Bad Request
        }

        // Verify database connection with metrics
        logger.info({
            message: 'Health check: Verifying database connection',
            requestId: req.requestId
        });

        await timeDbOperation('health_check_authenticate', async () => {
            return await sequelize.authenticate();
        });

        // Insert a record in the health check table with metrics
        await timeDbOperation('health_check_create', async () => {
            return await HealthCheck.create({});
        });

        logger.info({
            message: 'Health check successful',
            requestId: req.requestId
        });

        // If the connection is successful, send a 200 OK response
        res.status(200).set('Cache-Control', 'no-cache').end();
    } catch (error) {
        logger.error({
            message: 'Database health check failed',
            error: error.stack,
            requestId: req.requestId
        });
        res.status(503).set('Cache-Control', 'no-cache').end();
    }
});

// Handle unsupported HTTP methods
router.all('/', (req, res) => {
    if (req.method !== 'GET') {
        logger.warn({
            message: `Health check: Unsupported method ${req.method}`,
            requestId: req.requestId
        });
        res.status(405).set('Cache-Control', 'no-cache').end();
    }
});

module.exports = router;