module.exports = (sequelize, DataTypes) => {
  const AssetCategory = sequelize.define('AssetCategory', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    name: {
      type: DataTypes.STRING,
      allowNull: false,
      unique: true
    },
    description: {
      type: DataTypes.TEXT,
      allowNull: true
    },
    type: {
      type: DataTypes.ENUM('Durable', 'Consumable'),
      allowNull: false,
      defaultValue: 'Durable'
    }
  }, {
    tableName: 'asset_categories',
    timestamps: true
  });

  return AssetCategory;
};

