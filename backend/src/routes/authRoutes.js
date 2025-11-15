const express = require('express');
const router = express.Router();
const { body } = require('express-validator');
const authController = require('../controllers/authController');
const { authenticate } = require('../middleware/auth');
const { validate } = require('../middleware/validation');

// Register
router.post('/register',
  [
    body('email').isEmail().normalizeEmail(),
    body('password').isLength({ min: 6 }),
    body('firstName').trim().notEmpty(),
    body('lastName').trim().notEmpty(),
    body('role').optional().isIn(['Admin', 'DepartmentHead', 'LabManager', 'Technician', 'Student', 'Auditor'])
  ],
  validate,
  authController.register
);

// Login
router.post('/login',
  [
    body('email').isEmail().normalizeEmail(),
    body('password').notEmpty()
  ],
  validate,
  authController.login
);

// Get current user
router.get('/me', authenticate, authController.getMe);

// Enable 2FA
router.post('/2fa/enable', authenticate, authController.enable2FA);

// Verify 2FA
router.post('/2fa/verify', authenticate,
  [
    body('code').isLength({ min: 6, max: 6 }).isNumeric()
  ],
  validate,
  authController.verify2FA
);

// Disable 2FA
router.post('/2fa/disable', authenticate, authController.disable2FA);

// Refresh token
router.post('/refresh',
  [
    body('refreshToken').notEmpty()
  ],
  validate,
  authController.refreshToken
);

// Logout
router.post('/logout', authenticate, authController.logout);

module.exports = router;

