const express = require('express');
const adminUserController = require('../controllers/adminUserController');
const { requireAuth, requireRole } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(requireAuth, requireRole('admin'));

router.get('/', adminUserController.listUsers);
router.patch('/:id/role', adminUserController.updateUserRole);
router.delete('/:id', adminUserController.deleteUser);

module.exports = router;
