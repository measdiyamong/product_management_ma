const express = require('express');
const router = express.Router();
const { verifyToken, adminOnly } = require('../middleware/auth');
const {
  getAllProducts,
  getProductById,
  searchProducts,
  addProduct,
  updateProduct,
  deleteProduct,
  updateStock,
} = require('../controllers/productController');

// All product routes require login
router.use(verifyToken);

// Both roles can access these
router.get('/', getAllProducts);
router.get('/search', searchProducts);
router.get('/:id', getProductById);

// Admin only routes
router.post('/', adminOnly, addProduct);
router.put('/:id', adminOnly, updateProduct);
router.delete('/:id', adminOnly, deleteProduct);
router.patch('/:id/stock', adminOnly, updateStock);

module.exports = router;
