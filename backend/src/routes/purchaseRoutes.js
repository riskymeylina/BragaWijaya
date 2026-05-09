const express = require('express');
const purchaseController = require('../controllers/purchaseController');
const { requireAuth, requireRole } = require('../middleware/authMiddleware');
const { uploadPaymentProof } = require('../middleware/paymentProofUploadMiddleware');

const router = express.Router();

router.use(requireAuth);

router.post('/', requireRole('buyer'), purchaseController.createPurchase);
router.get('/my-orders', requireRole('buyer'), purchaseController.listMyOrders);
router.post('/:id/payment-proof', requireRole('buyer'), uploadPaymentProof, purchaseController.uploadPaymentProof);
router.get('/orders', requireRole('marketing', 'admin'), purchaseController.listAllOrders);
router.patch('/:id/status', requireRole('marketing', 'admin'), purchaseController.updatePurchaseStatus);
router.get('/:id', requireRole('buyer', 'marketing', 'admin'), purchaseController.getPurchaseDetail);

module.exports = router;
