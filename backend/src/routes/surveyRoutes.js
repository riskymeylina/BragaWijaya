const express = require('express');
const surveyController = require('../controllers/surveyController');
const { requireAuth, requireRole } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(requireAuth);

router.post('/', requireRole('buyer'), surveyController.createSurveyRequest);
router.get('/my-requests', requireRole('buyer'), surveyController.listMySurveyRequests);
router.get('/requests', requireRole('marketing', 'admin'), surveyController.listSurveyRequestsForMarketing);
router.patch('/:id/status', requireRole('marketing', 'admin'), surveyController.updateSurveyRequestStatus);

module.exports = router;
