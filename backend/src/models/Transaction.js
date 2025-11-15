module.exports = (sequelize, DataTypes) => {
  const Transaction = sequelize.define('Transaction', {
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
    transactionType: {
      type: DataTypes.ENUM('Issue', 'Return'),
      allowNull: false
    },
    issuedTo: {
      type: DataTypes.UUID,
      allowNull: false,
      references: {
        model: 'Users',
        key: 'id'
      }
    },
    issuedBy: {
      type: DataTypes.UUID,
      allowNull: false,
      references: {
        model: 'Users',
        key: 'id'
      }
    },
    issueDate: {
      type: DataTypes.DATE,
      allowNull: false,
      defaultValue: DataTypes.NOW
    },
    expectedReturnDate: {
      type: DataTypes.DATE,
      allowNull: true
    },
    actualReturnDate: {
      type: DataTypes.DATE,
      allowNull: true
    },
    status: {
      type: DataTypes.ENUM('Pending', 'Active', 'Completed', 'Overdue'),
      defaultValue: 'Active'
    },
    condition: {
      type: DataTypes.ENUM('Good', 'Fair', 'Poor', 'Damaged'),
      allowNull: true
    },
    notes: {
      type: DataTypes.TEXT,
      allowNull: true
    },
    returnNotes: {
      type: DataTypes.TEXT,
      allowNull: true
    }
  }, {
    tableName: 'transactions',
    timestamps: true
  });

  return Transaction;
};

