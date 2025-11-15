const { Sequelize } = require('sequelize');
const config = require('../config/database.js');

const env = process.env.NODE_ENV || 'development';
const dbConfig = config[env];

const sequelize = new Sequelize(
  dbConfig.database,
  dbConfig.username,
  dbConfig.password,
  {
    host: dbConfig.host,
    port: dbConfig.port,
    dialect: dbConfig.dialect,
    logging: dbConfig.logging,
    pool: dbConfig.pool,
    dialectOptions: dbConfig.dialectOptions
  }
);

// Import models
const User = require('./User')(sequelize, Sequelize.DataTypes);
const Department = require('./Department')(sequelize, Sequelize.DataTypes);
const AssetCategory = require('./AssetCategory')(sequelize, Sequelize.DataTypes);
const Asset = require('./Asset')(sequelize, Sequelize.DataTypes);
const Transaction = require('./Transaction')(sequelize, Sequelize.DataTypes);
const MaintenanceLog = require('./MaintenanceLog')(sequelize, Sequelize.DataTypes);
const Notification = require('./Notification')(sequelize, Sequelize.DataTypes);
const AuditLog = require('./AuditLog')(sequelize, Sequelize.DataTypes);
const QRCode = require('./QRCode')(sequelize, Sequelize.DataTypes);
const ConsumablesStock = require('./ConsumablesStock')(sequelize, Sequelize.DataTypes);

// Define associations
User.belongsTo(Department, { foreignKey: 'departmentId', as: 'department' });
Department.hasMany(User, { foreignKey: 'departmentId', as: 'users' });

Asset.belongsTo(Department, { foreignKey: 'departmentId', as: 'department' });
Department.hasMany(Asset, { foreignKey: 'departmentId', as: 'assets' });

Asset.belongsTo(AssetCategory, { foreignKey: 'categoryId', as: 'category' });
AssetCategory.hasMany(Asset, { foreignKey: 'categoryId', as: 'assets' });

Transaction.belongsTo(User, { foreignKey: 'issuedTo', as: 'user' });
Transaction.belongsTo(User, { foreignKey: 'issuedBy', as: 'issuer' });
Transaction.belongsTo(Asset, { foreignKey: 'assetId', as: 'asset' });
Asset.hasMany(Transaction, { foreignKey: 'assetId', as: 'transactions' });

MaintenanceLog.belongsTo(Asset, { foreignKey: 'assetId', as: 'asset' });
MaintenanceLog.belongsTo(User, { foreignKey: 'performedBy', as: 'technician' });
Asset.hasMany(MaintenanceLog, { foreignKey: 'assetId', as: 'maintenanceLogs' });

Notification.belongsTo(User, { foreignKey: 'userId', as: 'user' });
User.hasMany(Notification, { foreignKey: 'userId', as: 'notifications' });

AuditLog.belongsTo(User, { foreignKey: 'userId', as: 'user' });
User.hasMany(AuditLog, { foreignKey: 'userId', as: 'auditLogs' });

QRCode.belongsTo(Asset, { foreignKey: 'assetId', as: 'asset' });
Asset.hasOne(QRCode, { foreignKey: 'assetId', as: 'qrCode' });

ConsumablesStock.belongsTo(Asset, { foreignKey: 'assetId', as: 'asset' });
Asset.hasOne(ConsumablesStock, { foreignKey: 'assetId', as: 'stock' });

module.exports = {
  sequelize,
  Sequelize,
  User,
  Department,
  AssetCategory,
  Asset,
  Transaction,
  MaintenanceLog,
  Notification,
  AuditLog,
  QRCode,
  ConsumablesStock
};

