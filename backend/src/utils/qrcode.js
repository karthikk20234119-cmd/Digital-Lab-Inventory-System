const QRCode = require('qrcode');
const crypto = require('crypto');
const config = require('../config/config');

// Generate QR code data
exports.generateQRData = (assetId, assetCode) => {
  const data = {
    assetId,
    assetCode,
    timestamp: Date.now()
  };
  
  // Encrypt the data
  const cipher = crypto.createCipher('aes-256-cbc', config.qrCodeSecret);
  let encrypted = cipher.update(JSON.stringify(data), 'utf8', 'hex');
  encrypted += cipher.final('hex');
  
  return encrypted;
};

// Decode QR code data
exports.decodeQRData = (encryptedData) => {
  try {
    const decipher = crypto.createDecipher('aes-256-cbc', config.qrCodeSecret);
    let decrypted = decipher.update(encryptedData, 'hex', 'utf8');
    decrypted += decipher.final('utf8');
    
    return JSON.parse(decrypted);
  } catch (error) {
    throw new Error('Invalid QR code data');
  }
};

// Generate QR code image (base64)
exports.generateQRImage = async (data, options = {}) => {
  try {
    const qrCodeDataURL = await QRCode.toDataURL(data, {
      errorCorrectionLevel: 'M',
      type: 'image/png',
      quality: 0.92,
      margin: 1,
      color: {
        dark: '#000000',
        light: '#FFFFFF'
      },
      width: options.width || 300,
      ...options
    });
    
    return qrCodeDataURL;
  } catch (error) {
    throw new Error(`QR code generation failed: ${error.message}`);
  }
};

// Generate QR code buffer
exports.generateQRBuffer = async (data, options = {}) => {
  try {
    const buffer = await QRCode.toBuffer(data, {
      errorCorrectionLevel: 'M',
      type: 'image/png',
      width: options.width || 300,
      margin: 1
    });
    
    return buffer;
  } catch (error) {
    throw new Error(`QR code generation failed: ${error.message}`);
  }
};

