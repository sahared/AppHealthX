// routes/files.js
const express = require('express');
const router = express.Router();
const multer = require('multer');
const upload = multer({
    storage: multer.memoryStorage(),
    limits: { fileSize: 10 * 1024 * 1024 } // 10MB limit
});
const { S3Client, PutObjectCommand, DeleteObjectCommand } = require('@aws-sdk/client-s3');
const { File } = require('../models');
const logger = require('../config/logger');
const { timeDbOperation, timeS3Operation } = require('../config/metrics');

// Initialize S3 client - will use IAM role credentials
const s3Client = new S3Client({ region: 'us-east-1' });
const bucketName = process.env.S3_BUCKET;

// Upload file
router.post('/v1/file', upload.single('file'), async (req, res) => {
    try {
        const file = req.file;
        if (!file) {
            logger.warn({
                message: 'No file uploaded',
                requestId: req.requestId
            });
            return res.status(400).json({ error: 'No file uploaded' });
        }

        // Generate unique S3 key
        const key = `files/${Date.now()}-${file.originalname}`;

        // Upload to S3 with metrics
        const params = {
            Bucket: bucketName,
            Key: key,
            Body: file.buffer,
            ContentType: file.mimetype
        };

        logger.info({
            message: 'Uploading file to S3',
            fileName: file.originalname,
            fileSize: file.size,
            fileType: file.mimetype,
            requestId: req.requestId
        });

        await timeS3Operation('put_object', async () => {
            return await s3Client.send(new PutObjectCommand(params));
        });

        // Save metadata to database with metrics
        const fileRecord = await timeDbOperation('create_file', async () => {
            return await File.create({
                file_name: file.originalname,
                s3_object_key: key,
                file_type: file.mimetype,
                size: file.size
            });
        });

        logger.info({
            message: 'File uploaded successfully',
            fileId: fileRecord.id,
            fileName: fileRecord.file_name,
            requestId: req.requestId
        });

        res.status(201).json({
            id: fileRecord.id,
            file_name: fileRecord.file_name,
            s3_bucket_path: `s3://${bucketName}/${fileRecord.s3_object_key}`,
            file_type: fileRecord.file_type,
            size: fileRecord.size,
            created_at: fileRecord.createdAt,
            updated_at: fileRecord.updatedAt
        });
    } catch (error) {
        logger.error({
            message: 'Error uploading file',
            error: error.stack,
            requestId: req.requestId
        });
        res.status(500).json({ error: 'Failed to upload file' });
    }
});

// Define 405 handlers for each HTTP method on /v1/file except POST
router.head('/v1/file', (req, res) => {
    res.status(405).set('Allow', 'POST').set('Cache-Control', 'no-cache').end();
});

router.options('/v1/file', (req, res) => {
    res.status(405).set('Allow', 'POST').set('Cache-Control', 'no-cache').end();
});

router.patch('/v1/file', (req, res) => {
    res.status(405).set('Allow', 'POST').set('Cache-Control', 'no-cache').end();
});

router.put('/v1/file', (req, res) => {
    res.status(405).set('Allow', 'POST').set('Cache-Control', 'no-cache').end();
});

// Define 400 handlers for GET and DELETE on /v1/file
router.get('/v1/file', (req, res) => {
    logger.warn({
        message: 'Bad request: GET on /v1/file without ID',
        requestId: req.requestId
    });
    res.status(400).json({ error: 'Bad Request' });
});

router.delete('/v1/file', (req, res) => {
    logger.warn({
        message: 'Bad request: DELETE on /v1/file without ID',
        requestId: req.requestId
    });
    res.status(400).json({ error: 'Bad Request' });
});

module.exports = router;

router.head('/v1/file/:id', (req, res) => {
    res.status(405).set('Allow', 'GET, DELETE').set('Cache-Control', 'no-cache').end();
});

// Get file metadata by ID
router.get('/v1/file/:id', async (req, res) => {
    try {
        const fileRecord = await timeDbOperation('find_file_by_id', async () => {
            return await File.findByPk(req.params.id);
        });

        if (!fileRecord) {
            logger.warn({
                message: 'File not found',
                fileId: req.params.id,
                requestId: req.requestId
            });
            return res.status(404).json({ error: 'File not found' });
        }

        logger.info({
            message: 'File metadata retrieved',
            fileId: fileRecord.id,
            fileName: fileRecord.file_name,
            requestId: req.requestId
        });

        res.status(200).json({
            id: fileRecord.id,
            file_name: fileRecord.file_name,
            s3_bucket_path: `s3://${bucketName}/${fileRecord.s3_object_key}`,
            file_type: fileRecord.file_type,
            size: fileRecord.size,
            created_at: fileRecord.createdAt,
            updated_at: fileRecord.updatedAt
        });
    } catch (error) {
        logger.error({
            message: 'Error fetching file metadata',
            error: error.stack,
            fileId: req.params.id,
            requestId: req.requestId
        });
        res.status(500).json({ error: 'Failed to fetch file metadata' });
    }
});

// Delete file

// Define 405 handlers for each HTTP method on /v1/file/:id
router.options('/v1/file/:id', (req, res) => {
    res.status(405).set('Allow', 'GET, DELETE').set('Cache-Control', 'no-cache').end();
});

router.patch('/v1/file/:id', (req, res) => {
    res.status(405).set('Allow', 'GET, DELETE').set('Cache-Control', 'no-cache').end();
});

router.put('/v1/file/:id', (req, res) => {
    res.status(405).set('Allow', 'GET, DELETE').set('Cache-Control', 'no-cache').end();
});

router.post('/v1/file/:id', (req, res) => {
    res.status(405).set('Allow', 'GET, DELETE').set('Cache-Control', 'no-cache').end();
});

router.delete('/v1/file/:id', async (req, res) => {
    try {
        const fileRecord = await timeDbOperation('find_file_by_id', async () => {
            return await File.findByPk(req.params.id);
        });

        if (!fileRecord) {
            logger.warn({
                message: 'File not found for deletion',
                fileId: req.params.id,
                requestId: req.requestId
            });
            return res.status(404).json({ error: 'File not found' });
        }

        logger.info({
            message: 'Deleting file from S3',
            fileId: fileRecord.id,
            fileName: fileRecord.file_name,
            s3ObjectKey: fileRecord.s3_object_key,
            requestId: req.requestId
        });

        // Delete from S3 with metrics
        const params = {
            Bucket: bucketName,
            Key: fileRecord.s3_object_key
        };

        await timeS3Operation('delete_object', async () => {
            return await s3Client.send(new DeleteObjectCommand(params));
        });

        // Delete metadata from database with metrics
        await timeDbOperation('delete_file', async () => {
            return await fileRecord.destroy();
        });

        logger.info({
            message: 'File deleted successfully',
            fileId: req.params.id,
            requestId: req.requestId
        });

        res.status(204).end();
    } catch (error) {
        logger.error({
            message: 'Error deleting file',
            error: error.stack,
            fileId: req.params.id,
            requestId: req.requestId
        });
        res.status(500).json({ error: 'Failed to delete file' });
    }
});