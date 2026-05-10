const express = require('express');
const propertyController = require('../controllers/propertyController');

const router = express.Router();

router.get('/', propertyController.listProperties);
router.get('/filters', propertyController.listPropertyFilters);
router.get('/:id', propertyController.getPropertyDetail);

module.exports = router;
