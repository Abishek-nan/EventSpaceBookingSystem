const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  const Space = sequelize.define('Space', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    name: { type: DataTypes.STRING, allowNull: false },
    location: { type: DataTypes.STRING },
    capacity: { type: DataTypes.INTEGER },
    description: { type: DataTypes.TEXT }
  }, {
    tableName: 'spaces',
    timestamps: true
  });

  return Space;
};
