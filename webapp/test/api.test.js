const request = require('supertest');
const { expect } = require('chai');
const sinon = require('sinon');
const app = require('../server');
const { sequelize } = require('../models');

describe('Health Check API Tests', () => {

    it('should return 200 status when the service is healthy', async () => {
        const res = await request(app).get('/healthz');
        expect(res.status).to.equal(200);
    });

    it('should return 503 status when the database is not connected', async () => {
        // Mock sequelize.authenticate() to simulate database failure
        const authenticateStub = sinon.stub(sequelize, 'authenticate').rejects(new Error('Database connection failed'));

        const res = await request(app).get('/healthz');
        expect(res.status).to.equal(503);

        // Restore the original function after the test
        authenticateStub.restore();
    });

    it('should return 405 status for unsupported methods (like POST with invalid JSON)', async () => {
        const res = await request(app)
            .post('/healthz')
            .send('{"invalidJson":'); // Deliberately malformed JSON
        expect(res.status).to.equal(405);
    });

    it('should return 405 status for unsupported methods (like PUT)', async () => {
        const res = await request(app).put('/healthz');
        expect(res.status).to.equal(405);
    });

});