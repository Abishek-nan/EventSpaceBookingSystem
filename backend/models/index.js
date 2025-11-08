const { Sequelize } = require('sequelize');
const path = require('path');

const dbUrl = process.env.DATABASE_URL || `sqlite:${path.join(__dirname, '..', 'db.sqlite')}`;

const sequelize = new Sequelize(dbUrl, {
  logging: false
});

const User = require('./user')(sequelize);
const Space = require('./space')(sequelize);
const Booking = require('./booking')(sequelize);

// Associations
User.hasMany(Booking, { foreignKey: 'userId' });
Booking.belongsTo(User, { foreignKey: 'userId' });

Space.hasMany(Booking, { foreignKey: 'spaceId' });
Booking.belongsTo(Space, { foreignKey: 'spaceId' });

module.exports = {
  sequelize,
  Sequelize,
  User,
  Space,
  Booking
};
