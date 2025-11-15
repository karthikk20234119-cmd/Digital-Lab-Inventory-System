const express = require('express');
const router = express.Router();
const { body } = require('express-validator');
const transactionController = require('../controllers/transactionController');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../middleware/validation');
const { logAction } = require('../middleware/audit');

// All routes require authentication
router.use(authenticate);

// Get all transactions
router.get('/', transactionController.getTransactions);

// Get transaction by ID
router.get('/:id', transactionController.getTransactionById);

// Issue asset
router.post('/issue',
  authorize('Admin', 'DepartmentHead', 'LabManager'),
  [
    body('assetId').isUUID(),
    body('issuedTo').isUUID(),
    body('expectedReturnDate').optional().isISO8601()
  ],
  validate,
  logAction('ISSUE', 'Transaction'),
  transactionController.issueAsset
);

// Return asset
router.post('/return',
  authorize('Admin', 'DepartmentHead', 'LabManager', 'Student'),
  [
    body('transactionId').isUUID(),
    body('condition').optional().isIn(['Good', 'Fair', 'Poor', 'Damaged'])
  ],
  validate,
  logAction('RETURN', 'Transaction'),
  transactionController.returnAsset
);

module.exports = router;

