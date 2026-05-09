const express = require('express');
const consultationController = require('../controllers/consultationController');
const { requireAuth, requireRole } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(requireAuth);

router.post('/', requireRole('pembeli'), consultationController.createConsultationRequest);
router.get('/my-requests', requireRole('pembeli'), consultationController.listMyConsultationRequests);
router.get('/requests', requireRole('staf', 'admin'), consultationController.listConsultationRequestsForStaff);
router.get('/:id', requireRole('pembeli', 'staf', 'admin'), consultationController.getConsultationDetail);
router.patch('/:id/status', requireRole('staf', 'admin'), consultationController.updateConsultationStatus);

module.exports = router;
