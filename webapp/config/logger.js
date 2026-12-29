const winston = require('winston');
const fs = require('fs');
const path = require('path');

// Always prefer the primary path
const primaryLogDir = '/var/log/application';
const fallbackLogDir = path.join(process.cwd(), 'logs');

// Debug info
console.log('Checking primary log directory:', primaryLogDir);

let logDir;
try {
    // Explicitly try to write a test file to the primary directory
    const testFile = path.join(primaryLogDir, '.write-test');
    fs.writeFileSync(testFile, 'test');
    fs.unlinkSync(testFile); // Remove the test file

    // If we get here, we have write access
    logDir = primaryLogDir;
    console.log('Using primary log directory:', primaryLogDir);
} catch (error) {
    // Log detailed error for debugging
    console.error('Error writing to primary log directory:', error.message);
    logDir = fallbackLogDir;
    console.log('Falling back to:', fallbackLogDir);

    // Create fallback directory if needed
    if (!fs.existsSync(fallbackLogDir)) {
        try {
            fs.mkdirSync(fallbackLogDir, { recursive: true });
        } catch (mkdirError) {
            console.error('Failed to create fallback log directory:', mkdirError.message);
        }
    }
}

// Define the log format
const logFormat = winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
);

// Create transports array
const transports = [];

// Always add console transport
transports.push(
    new winston.transports.Console({
        format: winston.format.combine(
            winston.format.colorize(),
            winston.format.simple()
        )
    })
);

// Add file transports
transports.push(
    new winston.transports.File({
        filename: path.join(logDir, 'error.log'),
        level: 'error'
    }),
    new winston.transports.File({
        filename: path.join(logDir, 'api.log'),
        level: 'http'
    }),
    new winston.transports.File({
        filename: path.join(logDir, 'app.log')
    })
);

// Create Winston logger
const logger = winston.createLogger({
    level: process.env.LOG_LEVEL || 'info',
    format: logFormat,
    defaultMeta: {
        service: 'webapp',
        environment: process.env.NODE_ENV || 'development'
    },
    transports: transports
});

module.exports = logger;