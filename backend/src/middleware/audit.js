const { AuditLog } = require('../models');

// Log all actions for audit trail
exports.logAction = (action, entityType) => {
  return async (req, res, next) => {
    const originalJson = res.json;

    res.json = function(data) {
      // Only log successful operations
      if (res.statusCode < 400 && req.user) {
        AuditLog.create({
          userId: req.user.id,
          action: action,
          entityType: entityType,
          entityId: req.params.id || req.body.id || null,
          oldValues: req.body.oldValues || null,
          newValues: req.method !== 'GET' ? req.body : null,
          ipAddress: req.ip || req.connection.remoteAddress,
          userAgent: req.get('user-agent')
        }).catch(err => {
          console.error('Audit log error:', err);
        });
      }
      return originalJson.call(this, data);
    };

    next();
  };
};

