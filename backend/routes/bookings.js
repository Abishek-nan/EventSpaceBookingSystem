const express = require('express');
const router = express.Router();
const { authMiddleware } = require('../middleware/auth');
const { createBooking, listBookings, cancelBooking } = require('../controllers/bookingController');

router.use(authMiddleware);

router.post('/', createBooking);
router.get('/', listBookings);
router.delete('/:id', cancelBooking);

module.exports = router;
