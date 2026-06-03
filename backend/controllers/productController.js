const db = require('../config/db');
const { serverError } = require('../utils/errorResponse');

// GET /api/products - Get all products
async function getAllProducts(req, res) {
  try {
    const [rows] = await db.query(`
      SELECT p.*, c.name AS category_name
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      ORDER BY p.id ASC
    `);
    res.json(rows);
  } catch (err) {
    serverError(res, err);
  }
}

// GET /api/products/:id - Get product by ID
async function getProductById(req, res) {
  const { id } = req.params;
  try {
    const [rows] = await db.query(`
      SELECT p.*, c.name AS category_name
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      WHERE p.id = ?
    `, [id]);

    if (rows.length === 0) {
      return res.status(404).json({ message: 'Product not found' });
    }
    res.json(rows[0]);
  } catch (err) {
    serverError(res, err);
  }
}

// GET /api/products/search?q=keyword - Search products by name
async function searchProducts(req, res) {
  const { q } = req.query;
  if (!q) {
    return res.status(400).json({ message: 'Search keyword is required' });
  }
  try {
    const [rows] = await db.query(`
      SELECT p.*, c.name AS category_name
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      WHERE p.name LIKE ?
    `, [`%${q}%`]);
    res.json(rows);
  } catch (err) {
    serverError(res, err);
  }
}

// POST /api/products - Add new product (Admin only)
async function addProduct(req, res) {
  const { name, description, price, stock, category_id } = req.body;

  if (!name || !price) {
    return res.status(400).json({ message: 'Name and price are required' });
  }

  try {
    const [result] = await db.query(
      'INSERT INTO products (name, description, price, stock, category_id) VALUES (?, ?, ?, ?, ?)',
      [name, description || '', price, stock || 0, category_id || null]
    );
    res.status(201).json({ message: 'Product added', id: result.insertId });
  } catch (err) {
    serverError(res, err);
  }
}

// PUT /api/products/:id - Update product (Admin only)
async function updateProduct(req, res) {
  const { id } = req.params;
  const { name, description, price, stock, category_id } = req.body;

  try {
    const [check] = await db.query('SELECT id FROM products WHERE id = ?', [id]);
    if (check.length === 0) {
      return res.status(404).json({ message: 'Product not found' });
    }

    await db.query(
      'UPDATE products SET name = ?, description = ?, price = ?, stock = ?, category_id = ? WHERE id = ?',
      [name, description, price, stock, category_id, id]
    );
    res.json({ message: 'Product updated' });
  } catch (err) {
    serverError(res, err);
  }
}

// DELETE /api/products/:id - Delete product (Admin only)
async function deleteProduct(req, res) {
  const { id } = req.params;
  try {
    const [check] = await db.query('SELECT id FROM products WHERE id = ?', [id]);
    if (check.length === 0) {
      return res.status(404).json({ message: 'Product not found' });
    }

    await db.query('DELETE FROM products WHERE id = ?', [id]);
    res.json({ message: 'Product deleted' });
  } catch (err) {
    serverError(res, err);
  }
}

// PATCH /api/products/:id/stock - Update stock quantity (Admin only)
async function updateStock(req, res) {
  const { id } = req.params;
  const { stock } = req.body;

  if (stock === undefined || stock < 0) {
    return res.status(400).json({ message: 'Valid stock quantity is required' });
  }

  try {
    const [check] = await db.query('SELECT id FROM products WHERE id = ?', [id]);
    if (check.length === 0) {
      return res.status(404).json({ message: 'Product not found' });
    }

    await db.query('UPDATE products SET stock = ? WHERE id = ?', [stock, id]);
    res.json({ message: 'Stock updated' });
  } catch (err) {
    serverError(res, err);
  }
}

module.exports = {
  getAllProducts,
  getProductById,
  searchProducts,
  addProduct,
  updateProduct,
  deleteProduct,
  updateStock,
};
