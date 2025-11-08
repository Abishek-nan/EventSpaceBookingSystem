const { Booking, Space } = require('../models');
const { Op } = require('sequelize');

function overlaps(startA, endA, startB, endB) {
  return (startA < endB) && (startB < endA);
}

async function createBooking(req, res) {
  const user = req.user;
  const { spaceId, startTime, endTime, purpose } = req.body;
  if (!spaceId || !startTime || !endTime) return res.status(400).json({ error: 'spaceId,startTime,endTime required' });

  const start = new Date(startTime), end = new Date(endTime);
  if (isNaN(start.getTime()) || isNaN(end.getTime()) || start >= end) return res.status(400).json({ error: 'Invalid start/end' });

  const space = await Space.findByPk(spaceId);
  if (!space) return res.status(404).json({ error: 'Space not found' });

  // Check for overlapping bookings
  const conflict = await Booking.findOne({
    where: {
      spaceId,
      status: 'confirmed',
      [Op.and]: [
        { startTime: { [Op.lt]: end } },
        { endTime: { [Op.gt]: start } }
      ]
    }
  });
  if (conflict) return res.status(409).json({ error: 'Space already booked for that time' });

  const booking = await Booking.create({
    userId: user.id,
    spaceId,
    startTime: start,
    endTime: end,
    purpose,
    status: 'confirmed'
  });
  res.status(201).json(booking);
}

async function listBookings(req, res) {
  const user = req.user;
  // Admin can view all
  const where = req.user.isAdmin ? {} : { userId: user.id };
  const bookings = await Booking.findAll({
    where,
    include: [{ model: Space, attributes: ['id', 'name', 'location'] }]
  });
  res.json(bookings);
}

async function cancelBooking(req, res) {
  const booking = await Booking.findByPk(req.params.id);
  if (!booking) return res.status(404).json({ error: 'Booking not found' });
  if (!req.user.isAdmin && booking.userId !== req.user.id) return res.status(403).json({ error: 'Not allowed' });
  booking.status = 'cancelled';
  await booking.save();
  res.json({ success: true });
}

module.exports = { createBooking, listBookings, cancelBooking };
