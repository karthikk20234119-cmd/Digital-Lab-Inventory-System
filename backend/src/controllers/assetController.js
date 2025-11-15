const { Asset, AssetCategory, Department, QRCode, ConsumablesStock, Transaction } = require('../models');
const { generateQRData, generateQRImage } = require('../utils/qrcode');
const { Op } = require('sequelize');

// Get all assets
exports.getAssets = async (req, res, next) => {
  try {
    const { departmentId, categoryId, status, search, page = 1, limit = 20 } = req.query;
    
    const where = {};
    
    if (departmentId) where.departmentId = departmentId;
    if (categoryId) where.categoryId = categoryId;
    if (status) where.status = status;
    
    if (search) {
      where[Op.or] = [
        { name: { [Op.iLike]: `%${search}%` } },
        { assetCode: { [Op.iLike]: `%${search}%` } },
        { serialNumber: { [Op.iLike]: `%${search}%` } }
      ];
    }

    // Apply role-based filtering
    if (req.user.role === 'Student' || req.user.role === 'Auditor') {
      // Students and auditors can only see available assets
      where.status = 'Available';
    }

    const offset = (parseInt(page) - 1) * parseInt(limit);

    const { count, rows } = await Asset.findAndCountAll({
      where,
      include: [
        { model: Department, as: 'department' },
        { model: AssetCategory, as: 'category' }
      ],
      limit: parseInt(limit),
      offset,
      order: [['createdAt', 'DESC']]
    });

    res.json({
      success: true,
      data: rows,
      pagination: {
        total: count,
        page: parseInt(page),
        limit: parseInt(limit),
        pages: Math.ceil(count / limit)
      }
    });
  } catch (error) {
    next(error);
  }
};

// Get asset by ID
exports.getAssetById = async (req, res, next) => {
  try {
    const asset = await Asset.findByPk(req.params.id, {
      include: [
        { model: Department, as: 'department' },
        { model: AssetCategory, as: 'category' },
        { model: QRCode, as: 'qrCode' },
        { model: ConsumablesStock, as: 'stock' },
        {
          model: Transaction,
          as: 'transactions',
          limit: 10,
          order: [['createdAt', 'DESC']],
          include: [
            { model: require('../models').User, as: 'user' }
          ]
        }
      ]
    });

    if (!asset) {
      return res.status(404).json({
        success: false,
        message: 'Asset not found'
      });
    }

    res.json({
      success: true,
      data: asset
    });
  } catch (error) {
    next(error);
  }
};

// Create asset
exports.createAsset = async (req, res, next) => {
  try {
    const {
      name,
      description,
      categoryId,
      departmentId,
      location,
      purchaseDate,
      purchaseCost,
      warrantyExpiry,
      manufacturer,
      model,
      serialNumber,
      barcode,
      notes
    } = req.body;

    // Generate asset code
    const department = await Department.findByPk(departmentId);
    if (!department) {
      return res.status(404).json({
        success: false,
        message: 'Department not found'
      });
    }

    const timestamp = Date.now().toString().slice(-6);
    const assetCode = `${department.code}-${timestamp}`;

    // Create asset
    const asset = await Asset.create({
      assetCode,
      name,
      description,
      categoryId,
      departmentId,
      location,
      purchaseDate,
      purchaseCost,
      warrantyExpiry,
      manufacturer,
      model,
      serialNumber,
      barcode,
      notes,
      status: 'Available'
    });

    // Generate QR code
    const qrData = generateQRData(asset.id, asset.assetCode);
    const qrImage = await generateQRImage(qrData);

    // Save QR code
    await QRCode.create({
      assetId: asset.id,
      qrCodeData: qrData,
      qrCodeImage: qrImage
    });

    // Update asset with QR code
    await asset.update({ qrCode: qrImage });

    // If consumable, create stock entry
    const category = await AssetCategory.findByPk(categoryId);
    if (category && category.type === 'Consumable') {
      await ConsumablesStock.create({
        assetId: asset.id,
        currentStock: req.body.initialStock || 0,
        minThreshold: req.body.minThreshold || 10,
        maxThreshold: req.body.maxThreshold,
        unit: req.body.unit || 'pieces',
        expiryDate: req.body.expiryDate
      });
    }

    const createdAsset = await Asset.findByPk(asset.id, {
      include: [
        { model: Department, as: 'department' },
        { model: AssetCategory, as: 'category' },
        { model: QRCode, as: 'qrCode' }
      ]
    });

    res.status(201).json({
      success: true,
      message: 'Asset created successfully',
      data: createdAsset
    });
  } catch (error) {
    next(error);
  }
};

// Update asset
exports.updateAsset = async (req, res, next) => {
  try {
    const asset = await Asset.findByPk(req.params.id);

    if (!asset) {
      return res.status(404).json({
        success: false,
        message: 'Asset not found'
      });
    }

    await asset.update(req.body);

    const updatedAsset = await Asset.findByPk(asset.id, {
      include: [
        { model: Department, as: 'department' },
        { model: AssetCategory, as: 'category' }
      ]
    });

    res.json({
      success: true,
      message: 'Asset updated successfully',
      data: updatedAsset
    });
  } catch (error) {
    next(error);
  }
};

// Delete asset
exports.deleteAsset = async (req, res, next) => {
  try {
    const asset = await Asset.findByPk(req.params.id);

    if (!asset) {
      return res.status(404).json({
        success: false,
        message: 'Asset not found'
      });
    }

    // Check if asset is currently issued
    const activeTransaction = await Transaction.findOne({
      where: {
        assetId: asset.id,
        status: 'Active'
      }
    });

    if (activeTransaction) {
      return res.status(400).json({
        success: false,
        message: 'Cannot delete asset that is currently issued'
      });
    }

    await asset.destroy();

    res.json({
      success: true,
      message: 'Asset deleted successfully'
    });
  } catch (error) {
    next(error);
  }
};

// Scan QR/Barcode
exports.scanAsset = async (req, res, next) => {
  try {
    const { qrData, barcode } = req.body;

    let asset;

    if (qrData) {
      // Decode QR data
      const { decodeQRData } = require('../utils/qrcode');
      const decoded = decodeQRData(qrData);
      asset = await Asset.findByPk(decoded.assetId);
    } else if (barcode) {
      asset = await Asset.findOne({ where: { barcode } });
    } else {
      return res.status(400).json({
        success: false,
        message: 'QR data or barcode required'
      });
    }

    if (!asset) {
      return res.status(404).json({
        success: false,
        message: 'Asset not found'
      });
    }

    const assetWithDetails = await Asset.findByPk(asset.id, {
      include: [
        { model: Department, as: 'department' },
        { model: AssetCategory, as: 'category' },
        { model: QRCode, as: 'qrCode' },
        { model: ConsumablesStock, as: 'stock' }
      ]
    });

    res.json({
      success: true,
      data: assetWithDetails
    });
  } catch (error) {
    next(error);
  }
};

// Regenerate QR code
exports.regenerateQR = async (req, res, next) => {
  try {
    const asset = await Asset.findByPk(req.params.id);

    if (!asset) {
      return res.status(404).json({
        success: false,
        message: 'Asset not found'
      });
    }

    // Generate new QR code
    const qrData = generateQRData(asset.id, asset.assetCode);
    const qrImage = await generateQRImage(qrData);

    // Update or create QR code
    const qrCode = await QRCode.findOne({ where: { assetId: asset.id } });
    if (qrCode) {
      await qrCode.update({
        qrCodeData: qrData,
        qrCodeImage: qrImage,
        isActive: true
      });
    } else {
      await QRCode.create({
        assetId: asset.id,
        qrCodeData: qrData,
        qrCodeImage: qrImage
      });
    }

    await asset.update({ qrCode: qrImage });

    res.json({
      success: true,
      message: 'QR code regenerated successfully',
      data: {
        qrCode: qrImage,
        qrData
      }
    });
  } catch (error) {
    next(error);
  }
};

