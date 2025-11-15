const express = require('express');
const router = express.Router();
const { body } = require('express-validator');
const departmentController = require('../controllers/departmentController');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../middleware/validation');
const { logAction } = require('../middleware/audit');

// All routes require authentication
router.use(authenticate);

// Get all departments
router.get('/', departmentController.getDepartments);

// Get department by ID
router.get('/:id', departmentController.getDepartmentById);

// Create department (Admin only)
router.post('/',
  authorize('Admin'),
  [
    body('name').trim().notEmpty(),
    body('code').trim().notEmpty().isLength({ min: 2, max: 10 })
  ],
  validate,
  logAction('CREATE', 'Department'),
  departmentController.createDepartment
);

// Update department (Admin or DepartmentHead)
router.put('/:id',
  authorize('Admin', 'DepartmentHead'),
  logAction('UPDATE', 'Department'),
  departmentController.updateDepartment
);

// Delete department (Admin only)
router.delete('/:id',
  authorize('Admin'),
  logAction('DELETE', 'Department'),
  departmentController.deleteDepartment
);

module.exports = router;

