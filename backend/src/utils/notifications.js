const { Notification, User, Asset, ConsumablesStock } = require('../models');
const emailService = require('./email');
const smsService = require('./sms');

// Create and send notification
exports.createNotification = async (userId, type, title, message, metadata = {}) => {
  try {
    const notification = await Notification.create({
      userId,
      type,
      title,
      message,
      metadata
    });

    // Send email notification
    const user = await User.findByPk(userId);
    if (user && user.email) {
      try {
        await emailService.sendNotificationEmail(user, notification);
      } catch (error) {
        console.error('Failed to send email notification:', error);
      }
    }

    // Send SMS notification for critical alerts
    if (type === 'OverdueAsset' || type === 'Emergency') {
      if (user && user.phone) {
        try {
          await smsService.sendNotificationSMS(user, notification);
        } catch (error) {
          console.error('Failed to send SMS notification:', error);
        }
      }
    }

    return notification;
  } catch (error) {
    console.error('Notification creation error:', error);
    throw error;
  }
};

// Check and create low stock notifications
exports.checkLowStock = async () => {
  try {
    const lowStockItems = await ConsumablesStock.findAll({
      where: {
        currentStock: {
          [require('sequelize').Op.lte]: require('sequelize').col('minThreshold')
        }
      },
      include: [
        {
          model: Asset,
          as: 'asset',
          include: [
            {
              model: require('../models').Department,
              as: 'department'
            }
          ]
        }
      ]
    });

    for (const item of lowStockItems) {
      // Notify lab managers
      const labManagers = await User.findAll({
        where: {
          role: 'LabManager',
          departmentId: item.asset.departmentId,
          isActive: true
        }
      });

      for (const manager of labManagers) {
        await this.createNotification(
          manager.id,
          'LowStock',
          'Low Stock Alert',
          `Stock for ${item.asset.name} is below threshold. Current stock: ${item.currentStock} ${item.unit}`,
          {
            assetId: item.assetId,
            currentStock: item.currentStock,
            minThreshold: item.minThreshold
          }
        );
      }
    }

    return { checked: lowStockItems.length };
  } catch (error) {
    console.error('Low stock check error:', error);
    throw error;
  }
};

// Check and create maintenance reminders
exports.checkMaintenanceReminders = async () => {
  try {
    const tomorrow = new Date();
    tomorrow.setDate(tomorrow.getDate() + 1);
    tomorrow.setHours(0, 0, 0, 0);

    const assetsDueMaintenance = await Asset.findAll({
      where: {
        nextMaintenanceDate: {
          [require('sequelize').Op.lte]: tomorrow
        },
        status: {
          [require('sequelize').Op.in]: ['Available', 'Issued']
        }
      },
      include: [
        {
          model: require('../models').Department,
          as: 'department'
        }
      ]
    });

    for (const asset of assetsDueMaintenance) {
      const technicians = await User.findAll({
        where: {
          role: 'Technician',
          departmentId: asset.departmentId,
          isActive: true
        }
      });

      for (const technician of technicians) {
        await this.createNotification(
          technician.id,
          'MaintenanceReminder',
          'Maintenance Due',
          `Asset ${asset.name} (${asset.assetCode}) is due for maintenance on ${asset.nextMaintenanceDate?.toLocaleDateString()}`,
          {
            assetId: asset.id,
            maintenanceDate: asset.nextMaintenanceDate
          }
        );
      }
    }

    return { checked: assetsDueMaintenance.length };
  } catch (error) {
    console.error('Maintenance reminder check error:', error);
    throw error;
  }
};

// Check and create overdue asset notifications
exports.checkOverdueAssets = async () => {
  try {
    const { Transaction } = require('../models');
    const { Op } = require('sequelize');

    const overdueTransactions = await Transaction.findAll({
      where: {
        transactionType: 'Issue',
        status: 'Active',
        expectedReturnDate: {
          [Op.lt]: new Date()
        }
      },
      include: [
        {
          model: User,
          as: 'user'
        },
        {
          model: Asset,
          as: 'asset'
        }
      ]
    });

    for (const transaction of overdueTransactions) {
      // Update transaction status
      await transaction.update({ status: 'Overdue' });

      // Notify user
      await this.createNotification(
        transaction.issuedTo,
        'OverdueAsset',
        'Overdue Asset Return',
        `You have an overdue asset: ${transaction.asset.name} (${transaction.asset.assetCode}). Please return it immediately.`,
        {
          transactionId: transaction.id,
          assetId: transaction.assetId,
          expectedReturnDate: transaction.expectedReturnDate
        }
      );
    }

    return { checked: overdueTransactions.length };
  } catch (error) {
    console.error('Overdue assets check error:', error);
    throw error;
  }
};

