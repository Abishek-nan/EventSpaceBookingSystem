const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  const Booking = sequelize.define('Booking', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    startTime: { type: DataTypes.DATE, allowNull: false },
    endTime: { type: DataTypes.DATE, allowNull: false },
    purpose: { type: DataTypes.STRING },
    status: { type: DataTypes.ENUM('confirmed', 'cancelled', 'pending'), defaultValue: 'confirmed' }
  }, {
    tableName: 'bookings',
    timestamps: true
  });

  return Booking;
};
