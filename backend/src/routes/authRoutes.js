const express = require('express');
const authController = require('../controllers/authController');
const { requireAuth } = require('../middleware/authMiddleware');
const { uploadProfilePhoto } = require('../middleware/uploadMiddleware');

const router = express.Router();

router.post('/register', authController.register);
router.post('/login', authController.login);
router.post('/forgot-password', authController.forgotPassword);
router.post('/verify-reset-code', authController.verifyResetCode);
router.post('/reset-password', authController.resetPassword);
router.get('/me', requireAuth, authController.me);
router.get('/property-preferences', requireAuth, authController.getPropertyPreferences);
router.patch('/property-preferences', requireAuth, authController.updatePropertyPreferences);
router.post('/profile-photo', requireAuth, uploadProfilePhoto, authController.uploadProfilePhoto);

module.exports = router;
