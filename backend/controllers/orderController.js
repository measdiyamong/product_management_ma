const db = require('../config/db');
const { serverError } = require('../utils/errorResponse');

// POST /api/orders - Place an order (Sale role)
async function placeOrder(req, res) {
  const { items } = req.body;
  // items = [ { product_id, quantity }, ... ]

  if (!items || items.length === 0) {
    return res.status(400).json({ message: 'Order must have at least one item' });
  }

  try {
    let totalPrice = 0;
    const orderItems = [];

    // Validate each item and calculate total
    for (const item of items) {
      const [rows] = await db.query('SELECT * FROM products WHERE id = ?', [item.product_id]);

      if (rows.length === 0) {
        return res.status(404).json({ message: `Product ID ${item.product_id} not found` });
      }

      const product = rows[0];

      if (product.stock < item.quantity) {
        return res.status(400).json({
          message: `Not enough stock for "${product.name}". Available: ${product.stock}`,
        });
      }

      totalPrice += product.price * item.quantity;
      orderItems.push({ product, quantity: item.quantity });
    }

    // Create the order
    const [orderResult] = await db.query(
      'INSERT INTO orders (user_id, total_price) VALUES (?, ?)',
      [req.user.id, totalPrice]
    );
    const orderId = orderResult.insertId;

    // Insert order items and reduce stock
    for (const item of orderItems) {
      await db.query(
        'INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (?, ?, ?, ?)',
        [orderId, item.product.id, item.quantity, item.product.price]
      );

      // Reduce stock
      await db.query(
        'UPDATE products SET stock = stock - ? WHERE id = ?',
        [item.quantity, item.product.id]
      );
    }

    res.status(201).json({
      message: 'Order placed successfully',
      order_id: orderId,
      total_price: totalPrice,
    });
  } catch (err) {
    serverError(res, err);
  }
}

// GET /api/orders - Get all orders (Admin sees all, Sale sees own)
async function getOrders(req, res) {
  try {
    let query = `
      SELECT o.*, u.username
      FROM orders o
      JOIN users u ON o.user_id = u.id
    `;
    const params = [];

    // Sale users only see their own orders
    if (req.user.role === 'sale') {
      query += ' WHERE o.user_id = ?';
      params.push(req.user.id);
    }

    query += ' ORDER BY o.created_at DESC';

    const [rows] = await db.query(query, params);
    res.json(rows);
  } catch (err) {
    serverError(res, err);
  }
}

// GET /api/orders/:id - Get order details with items
async function getOrderById(req, res) {
  const { id } = req.params;
  try {
    // Get order info
    const [orders] = await db.query(`
      SELECT o.*, u.username
      FROM orders o
      JOIN users u ON o.user_id = u.id
      WHERE o.id = ?
    `, [id]);

    if (orders.length === 0) {
      return res.status(404).json({ message: 'Order not found' });
    }

    const order = orders[0];

    // Sale can only view their own orders
    if (req.user.role === 'sale' && order.user_id !== req.user.id) {
      return res.status(403).json({ message: 'Access denied' });
    }

    // Get order items
    const [items] = await db.query(`
      SELECT oi.*, p.name AS product_name
      FROM order_items oi
      JOIN products p ON oi.product_id = p.id
      WHERE oi.order_id = ?
    `, [id]);

    order.items = items;
    res.json(order);
  } catch (err) {
    serverError(res, err);
  }
}

module.exports = { placeOrder, getOrders, getOrderById };
