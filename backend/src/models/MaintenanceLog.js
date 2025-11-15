module.exports = (sequelize, DataTypes) => {
  const MaintenanceLog = sequelize.define('MaintenanceLog', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    assetId: {
      type: DataTypes.UUID,
      allowNull: false,
      references: {
        model: 'Assets',
        key: 'id'
      }
    },
    maintenanceType: {
      type: DataTypes.ENUM('Scheduled', 'Emergency', 'Repair', 'Inspection'),
      allowNull: false
    },
    performedBy: {
      type: DataTypes.UUID,
      allowNull: false,
      references: {
        model: 'Users',
        key: 'id'
      }
    },
    scheduledDate: {
      type: DataTypes.DATE,
      allowNull: true
    },
    performedDate: {
      type: DataTypes.DATE,
      allowNull: false,
      defaultValue: DataTypes.NOW
    },
    cost: {
      type: DataTypes.DECIMAL(10, 2),
      allowNull: true
    },
    description: {
      type: DataTypes.TEXT,
      allowNull: true
    },
    status: {
      type: DataTypes.ENUM('Scheduled', 'InProgress', 'Completed', 'Cancelled'),
      defaultValue: 'Scheduled'
    },
    nextMaintenanceDate: {
      type: DataTypes.DATE,
      allowNull: true
    }
  }, {
    tableName: 'maintenance_logs',
    timestamps: true
  });

  return MaintenanceLog;
};

