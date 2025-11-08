const express = require('express');
const router = express.Router();
const { listSpaces, createSpace, getSpace, updateSpace, deleteSpace } = require('../controllers/spaceController');
const { authMiddleware, adminOnly } = require('../middleware/auth');

router.get('/', listSpaces);
router.get('/:id', getSpace);

// Admin routes
router.post('/', authMiddleware, adminOnly, createSpace);
router.put('/:id', authMiddleware, adminOnly, updateSpace);
router.delete('/:id', authMiddleware, adminOnly, deleteSpace);

module.exports = router;
