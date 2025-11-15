const jwt = require('jsonwebtoken');
const config = require('../config/config');

// Generate JWT token
exports.generateToken = (userId) => {
  return jwt.sign({ userId }, config.jwt.secret, {
    expiresIn: config.jwt.expire
  });
};

// Generate refresh token
exports.generateRefreshToken = (userId) => {
  return jwt.sign({ userId }, config.jwt.refreshSecret, {
    expiresIn: config.jwt.refreshExpire
  });
};

// Verify refresh token
exports.verifyRefreshToken = (token) => {
  return jwt.verify(token, config.jwt.refreshSecret);
};

// Decode token without verification
exports.decodeToken = (token) => {
  return jwt.decode(token);
};

