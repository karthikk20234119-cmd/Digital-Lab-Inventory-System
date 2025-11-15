const { Asset, Transaction, Department, User } = require('../models');
const { exportToCSV, exportToExcel, exportToPDF } = require('../utils/reports');
const { Op } = require('sequelize');
const path = require('path');
const fs = require('fs').promises;

// Spending by department
exports.getSpendingByDepartment = async (req, res, next) => {
  try {
    const { startDate, endDate } = req.query;

    const where = {};
    if (startDate || endDate) {
      where.purchaseDate = {};
      if (startDate) where.purchaseDate[Op.gte] = new Date(startDate);
      if (endDate) where.purchaseDate[Op.lte] = new Date(endDate);
    }

    const assets = await Asset.findAll({
      where,
      include: [{ model: Department, as: 'department' }],
      attributes: [
        'departmentId',
        [require('sequelize').fn('SUM', require('sequelize').col('purchaseCost')), 'totalSpending'],
        [require('sequelize').fn('COUNT', require('sequelize').col('Asset.id')), 'assetCount']
      ],
      group: ['departmentId', 'department.id', 'department.name', 'department.code'],
      include: [
        {
          model: Department,
          as: 'department',
          attributes: ['id', 'name', 'code']
        }
      ]
    });

    const spendingData = assets.map(asset => ({
      department: asset.department.name,
      departmentCode: asset.department.code,
      totalSpending: parseFloat(asset.dataValues.totalSpending || 0),
      assetCount: parseInt(asset.dataValues.assetCount || 0)
    }));

    res.json({
      success: true,
      data: spendingData
    });
  } catch (error) {
    next(error);
  }
};

// Asset utilization
exports.getAssetUtilization = async (req, res, next) => {
  try {
    const { startDate, endDate } = req.query;

    const where = {
      transactionType: 'Issue',
      status: 'Completed'
    };

    if (startDate || endDate) {
      where.issueDate = {};
      if (startDate) where.issueDate[Op.gte] = new Date(startDate);
      if (endDate) where.issueDate[Op.lte] = new Date(endDate);
    }

    const transactions = await Transaction.findAll({
      where,
      include: [
        { model: Asset, as: 'asset' },
        { model: Department, as: 'asset.department' }
      ],
      attributes: [
        'assetId',
        [require('sequelize').fn('COUNT', require('sequelize').col('Transaction.id')), 'issueCount']
      ],
      group: ['assetId', 'asset.id', 'asset.name', 'asset.assetCode'],
      order: [[require('sequelize').literal('issueCount'), 'DESC']],
      limit: 50
    });

    const utilizationData = transactions.map(t => ({
      assetId: t.assetId,
      assetName: t.asset.name,
      assetCode: t.asset.assetCode,
      issueCount: parseInt(t.dataValues.issueCount || 0)
    }));

    res.json({
      success: true,
      data: utilizationData
    });
  } catch (error) {
    next(error);
  }
};

// Borrowing patterns
exports.getBorrowingPatterns = async (req, res, next) => {
  try {
    const { startDate, endDate } = req.query;

    const where = {
      transactionType: 'Issue'
    };

    if (startDate || endDate) {
      where.issueDate = {};
      if (startDate) where.issueDate[Op.gte] = new Date(startDate);
      if (endDate) where.issueDate[Op.lte] = new Date(endDate);
    }

    const transactions = await Transaction.findAll({
      where,
      include: [
        { model: User, as: 'user' },
        { model: Department, as: 'user.department' }
      ],
      attributes: [
        'issuedTo',
        [require('sequelize').fn('COUNT', require('sequelize').col('Transaction.id')), 'borrowCount']
      ],
      group: ['issuedTo', 'user.id', 'user.firstName', 'user.lastName', 'user.email'],
      order: [[require('sequelize').literal('borrowCount'), 'DESC']],
      limit: 100
    });

    const borrowingData = transactions.map(t => ({
      userId: t.issuedTo,
      userName: `${t.user.firstName} ${t.user.lastName}`,
      userEmail: t.user.email,
      borrowCount: parseInt(t.dataValues.borrowCount || 0)
    }));

    res.json({
      success: true,
      data: borrowingData
    });
  } catch (error) {
    next(error);
  }
};

// Export report
exports.exportReport = async (req, res, next) => {
  try {
    const { reportType, format, startDate, endDate } = req.query;

    let data, headers, title;

    // Fetch data based on report type
    switch (reportType) {
      case 'spending':
        const spendingRes = await this.getSpendingByDepartment(req, res, () => {});
        data = spendingRes.data || [];
        headers = [
          { header: 'Department', key: 'department', width: 20 },
          { header: 'Department Code', key: 'departmentCode', width: 15 },
          { header: 'Total Spending', key: 'totalSpending', width: 15 },
          { header: 'Asset Count', key: 'assetCount', width: 15 }
        ];
        title = 'Spending by Department Report';
        break;

      case 'utilization':
        const utilRes = await this.getAssetUtilization(req, res, () => {});
        data = utilRes.data || [];
        headers = [
          { header: 'Asset Name', key: 'assetName', width: 25 },
          { header: 'Asset Code', key: 'assetCode', width: 20 },
          { header: 'Issue Count', key: 'issueCount', width: 15 }
        ];
        title = 'Asset Utilization Report';
        break;

      case 'borrowing':
        const borrowRes = await this.getBorrowingPatterns(req, res, () => {});
        data = borrowRes.data || [];
        headers = [
          { header: 'User Name', key: 'userName', width: 25 },
          { header: 'User Email', key: 'userEmail', width: 30 },
          { header: 'Borrow Count', key: 'borrowCount', width: 15 }
        ];
        title = 'Borrowing Patterns Report';
        break;

      default:
        return res.status(400).json({
          success: false,
          message: 'Invalid report type'
        });
    }

    // Generate filename
    const timestamp = Date.now();
    let filename, filepath;

    // Export based on format
    switch (format) {
      case 'csv':
        filename = `${reportType}_${timestamp}.csv`;
        filepath = path.join(__dirname, '../../uploads/reports', filename);
        await fs.mkdir(path.dirname(filepath), { recursive: true });
        await exportToCSV(data, headers, filepath);
        break;

      case 'xlsx':
        filename = `${reportType}_${timestamp}.xlsx`;
        filepath = path.join(__dirname, '../../uploads/reports', filename);
        await fs.mkdir(path.dirname(filepath), { recursive: true });
        await exportToExcel(data, headers, filepath, title);
        break;

      case 'pdf':
        filename = `${reportType}_${timestamp}.pdf`;
        filepath = path.join(__dirname, '../../uploads/reports', filename);
        await fs.mkdir(path.dirname(filepath), { recursive: true });
        await exportToPDF(data, headers, filepath, title);
        break;

      default:
        return res.status(400).json({
          success: false,
          message: 'Invalid format. Use csv, xlsx, or pdf'
        });
    }

    // Send file
    res.download(filepath, filename, (err) => {
      if (err) {
        console.error('Download error:', err);
      }
      // Clean up file after download (optional)
      // fs.unlink(filepath).catch(console.error);
    });
  } catch (error) {
    next(error);
  }
};

