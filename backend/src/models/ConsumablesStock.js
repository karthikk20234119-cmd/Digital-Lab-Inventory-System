module.exports = (sequelize, DataTypes) => {
  const ConsumablesStock = sequelize.define('ConsumablesStock', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    assetId: {
      type: DataTypes.UUID,
      allowNull: false,
      unique: true,
      references: {
        model: 'Assets',
        key: 'id'
      }
    },
    currentStock: {
      type: DataTypes.INTEGER,
      allowNull: false,
      defaultValue: 0
    },
    minThreshold: {
      type: DataTypes.INTEGER,
      allowNull: false,
      defaultValue: 10
    },
    maxThreshold: {
      type: DataTypes.INTEGER,
      allowNull: true
    },
    unit: {
      type: DataTypes.STRING,
      allowNull: false,
      defaultValue: 'pieces'
    },
    expiryDate: {
      type: DataTypes.DATE,
      allowNull: true
    },
    lastRestocked: {
      type: DataTypes.DATE,
      allowNull: true
    }
  }, {
    tableName: 'consumables_stock',
    timestamps: true
  });

  return ConsumablesStock;
};

