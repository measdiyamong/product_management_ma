const express = require('express');
const router = express.Router();
const { verifyToken } = require('../middleware/auth');
const { placeOrder, getOrders, getOrderById } = require('../controllers/orderController');

// All order routes require login
router.use(verifyToken);

router.post('/', placeOrder);        // Place order (Sale)
router.get('/', getOrders);          // View orders (Admin = all, Sale = own)
router.get('/:id', getOrderById);    // View order receipt

module.exports = router;
