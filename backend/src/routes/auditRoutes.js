const express = require('express');
const router = express.Router();
const auditController = require('../controllers/auditController');
const { authenticate, authorize } = require('../middleware/auth');

// All routes require authentication
router.use(authenticate);

// Get audit logs (Admin and Auditor only)
router.get('/',
  authorize('Admin', 'Auditor'),
  auditController.getAuditLogs
);

// Get audit log by ID
router.get('/:id',
  authorize('Admin', 'Auditor'),
  auditController.getAuditLogById
);

module.exports = router;

