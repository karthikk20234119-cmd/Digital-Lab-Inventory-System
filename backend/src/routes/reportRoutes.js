const express = require('express');
const router = express.Router();
const reportController = require('../controllers/reportController');
const { authenticate, authorize } = require('../middleware/auth');

// All routes require authentication
router.use(authenticate);

// Get spending by department
router.get('/spending', 
  authorize('Admin', 'DepartmentHead', 'Auditor'),
  reportController.getSpendingByDepartment
);

// Get asset utilization
router.get('/utilization',
  authorize('Admin', 'DepartmentHead', 'LabManager', 'Auditor'),
  reportController.getAssetUtilization
);

// Get borrowing patterns
router.get('/borrowing',
  authorize('Admin', 'DepartmentHead', 'Auditor'),
  reportController.getBorrowingPatterns
);

// Export report
router.get('/export',
  authorize('Admin', 'DepartmentHead', 'LabManager', 'Auditor'),
  reportController.exportReport
);

module.exports = router;

