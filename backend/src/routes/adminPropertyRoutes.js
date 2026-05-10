const express = require('express');
const propertyController = require('../controllers/propertyController');
const { requireAuth, requireRole } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(requireAuth, requireRole('admin'));

router.get('/', propertyController.listAdminProperties);
router.post('/', propertyController.createAdminProperty);
router.patch('/:id', propertyController.updateAdminProperty);
router.delete('/:id', propertyController.deleteAdminProperty);

module.exports = router;
