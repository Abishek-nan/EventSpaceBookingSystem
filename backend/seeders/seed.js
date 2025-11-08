// Run with: npm run seed
require('dotenv').config();
const { sequelize, Space, User } = require('../models');
const bcrypt = require('bcrypt');

(async () => {
  try {
    await sequelize.sync({ force: true });
    console.log('DB synced (force)');

    // Create an admin user
    const passwordHash = await bcrypt.hash('adminpass', 10);
    await User.create({ name: 'Admin', email: 'admin@example.com', passwordHash, isAdmin: true });

    const spaces = [
      { name: 'Grand Ballroom', location: '1st Floor', capacity: 300, description: 'Large ballroom for conferences and weddings.' },
      { name: 'Conference Room A', location: '2nd Floor', capacity: 40, description: 'Medium-sized meeting room with AV.' },
      { name: 'Rooftop Terrace', location: 'Rooftop', capacity: 120, description: 'Open-air space with city views.' }
    ];
    for (const s of spaces) await Space.create(s);
    console.log('Seeded spaces and admin user');
    process.exit(0);
  } catch (err) {
    console.error('Seeding failed', err);
    process.exit(1);
  }
})();
