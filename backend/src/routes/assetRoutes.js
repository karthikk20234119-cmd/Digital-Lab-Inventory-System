const express = require('express');
const router = express.Router();
const { body } = require('express-validator');
const assetController = require('../controllers/assetController');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../middleware/validation');
const { logAction } = require('../middleware/audit');

// All routes require authentication
router.use(authenticate);

// Get all assets
router.get('/', assetController.getAssets);

// Get asset by ID
router.get('/:id', assetController.getAssetById);

// Scan asset
router.post('/scan',
  [
    body('qrData').optional().notEmpty(),
    body('barcode').optional().notEmpty()
  ],
  validate,
  assetController.scanAsset
);

// Create asset (requires LabManager or higher)
router.post('/',
  authorize('Admin', 'DepartmentHead', 'LabManager'),
  [
    body('name').trim().notEmpty(),
    body('categoryId').isUUID(),
    body('departmentId').isUUID()
  ],
  validate,
  logAction('CREATE', 'Asset'),
  assetController.createAsset
);

// Update asset (requires LabManager or higher)
router.put('/:id',
  authorize('Admin', 'DepartmentHead', 'LabManager', 'Technician'),
  logAction('UPDATE', 'Asset'),
  assetController.updateAsset
);

// Delete asset (requires Admin or DepartmentHead)
router.delete('/:id',
  authorize('Admin', 'DepartmentHead'),
  logAction('DELETE', 'Asset'),
  assetController.deleteAsset
);

// Regenerate QR code (requires LabManager or higher)
router.post('/:id/regenerate-qr',
  authorize('Admin', 'DepartmentHead', 'LabManager'),
  assetController.regenerateQR
);

module.exports = router;

