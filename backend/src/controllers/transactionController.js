const { Transaction, Asset, User, Notification } = require('../models');
const { createNotification } = require('../utils/notifications');
const { Op } = require('sequelize');

// Issue asset
exports.issueAsset = async (req, res, next) => {
  try {
    const { assetId, issuedTo, expectedReturnDate, notes } = req.body;

    // Find asset
    const asset = await Asset.findByPk(assetId);
    if (!asset) {
      return res.status(404).json({
        success: false,
        message: 'Asset not found'
      });
    }

    // Check if asset is available
    if (asset.status !== 'Available') {
      return res.status(400).json({
        success: false,
        message: `Asset is currently ${asset.status}`
      });
    }

    // Find user
    const user = await User.findByPk(issuedTo);
    if (!user || !user.isActive) {
      return res.status(404).json({
        success: false,
        message: 'User not found or inactive'
      });
    }

    // Create transaction
    const transaction = await Transaction.create({
      assetId,
      transactionType: 'Issue',
      issuedTo,
      issuedBy: req.user.id,
      issueDate: new Date(),
      expectedReturnDate: expectedReturnDate ? new Date(expectedReturnDate) : null,
      status: 'Active',
      notes
    });

    // Update asset status
    await asset.update({ status: 'Issued' });

    // Send notification to user
    await createNotification(
      issuedTo,
      'AssetIssue',
      'Asset Issued',
      `Asset ${asset.name} (${asset.assetCode}) has been issued to you.${expectedReturnDate ? ` Expected return date: ${new Date(expectedReturnDate).toLocaleDateString()}` : ''}`,
      {
        transactionId: transaction.id,
        assetId: asset.id
      }
    );

    const transactionWithDetails = await Transaction.findByPk(transaction.id, {
      include: [
        { model: Asset, as: 'asset' },
        { model: User, as: 'user' },
        { model: User, as: 'issuer' }
      ]
    });

    res.status(201).json({
      success: true,
      message: 'Asset issued successfully',
      data: transactionWithDetails
    });
  } catch (error) {
    next(error);
  }
};

// Return asset
exports.returnAsset = async (req, res, next) => {
  try {
    const { transactionId, condition, returnNotes } = req.body;

    // Find transaction
    const transaction = await Transaction.findByPk(transactionId, {
      include: [{ model: Asset, as: 'asset' }]
    });

    if (!transaction) {
      return res.status(404).json({
        success: false,
        message: 'Transaction not found'
      });
    }

    if (transaction.transactionType !== 'Issue' || transaction.status !== 'Active') {
      return res.status(400).json({
        success: false,
        message: 'Invalid transaction status'
      });
    }

    // Update transaction
    await transaction.update({
      status: 'Completed',
      actualReturnDate: new Date(),
      condition: condition || 'Good',
      returnNotes
    });

    // Update asset status
    const asset = transaction.asset;
    await asset.update({ status: 'Available' });

    // Send notification to user
    await createNotification(
      transaction.issuedTo,
      'AssetReturn',
      'Asset Returned',
      `Asset ${asset.name} (${asset.assetCode}) has been returned successfully.`,
      {
        transactionId: transaction.id,
        assetId: asset.id
      }
    );

    const updatedTransaction = await Transaction.findByPk(transaction.id, {
      include: [
        { model: Asset, as: 'asset' },
        { model: User, as: 'user' },
        { model: User, as: 'issuer' }
      ]
    });

    res.json({
      success: true,
      message: 'Asset returned successfully',
      data: updatedTransaction
    });
  } catch (error) {
    next(error);
  }
};

// Get all transactions
exports.getTransactions = async (req, res, next) => {
  try {
    const {
      assetId,
      userId,
      transactionType,
      status,
      page = 1,
      limit = 20
    } = req.query;

    const where = {};

    if (assetId) where.assetId = assetId;
    if (transactionType) where.transactionType = transactionType;
    if (status) where.status = status;

    // Role-based filtering
    if (req.user.role === 'Student') {
      where.issuedTo = req.user.id;
    } else if (userId) {
      where.issuedTo = userId;
    }

    const offset = (parseInt(page) - 1) * parseInt(limit);

    const { count, rows } = await Transaction.findAndCountAll({
      where,
      include: [
        { model: Asset, as: 'asset' },
        { model: User, as: 'user' },
        { model: User, as: 'issuer' }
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

// Get transaction by ID
exports.getTransactionById = async (req, res, next) => {
  try {
    const transaction = await Transaction.findByPk(req.params.id, {
      include: [
        { model: Asset, as: 'asset' },
        { model: User, as: 'user' },
        { model: User, as: 'issuer' }
      ]
    });

    if (!transaction) {
      return res.status(404).json({
        success: false,
        message: 'Transaction not found'
      });
    }

    // Check authorization
    if (req.user.role === 'Student' && transaction.issuedTo !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Access denied'
      });
    }

    res.json({
      success: true,
      data: transaction
    });
  } catch (error) {
    next(error);
  }
};

