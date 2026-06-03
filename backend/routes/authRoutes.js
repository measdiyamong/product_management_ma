const express = require('express');
const router = express.Router();
const { login, logout } = require('../controllers/authController');
const { verifyToken } = require('../middleware/auth');

// Public route - login
router.post('/login', login);

// Protected route - logout
router.post('/logout', verifyToken, logout);

module.exports = router;
