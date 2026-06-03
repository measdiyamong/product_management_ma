-- Run this file in MySQL to set up the database

CREATE DATABASE IF NOT EXISTS pos_db;
USE pos_db;

-- Users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(100) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role ENUM('admin', 'sale') NOT NULL DEFAULT 'sale',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Categories table
CREATE TABLE IF NOT EXISTS categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Products table
CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  description TEXT,
  price DECIMAL(10, 2) NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  category_id INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);

-- Orders table
CREATE TABLE IF NOT EXISTS orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  total_price DECIMAL(10, 2) NOT NULL,
  status VARCHAR(50) DEFAULT 'completed',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Order items table
CREATE TABLE IF NOT EXISTS order_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(10, 2) NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Seed: admin user (password: admin123)
INSERT INTO users (username, password, role) VALUES
('admin', '$2a$10$vlTFNwIXAT/6EX/yaR3F2encY8J/EqwbDtEN2H4wUZi./5QkW9qZq', 'admin')
ON DUPLICATE KEY UPDATE
  password = VALUES(password),
  role = VALUES(role);

-- Seed: sale user (password: sale123)
INSERT INTO users (username, password, role) VALUES
('sale', '$2a$10$3VvbJZa3h7rI6cAFOCkrmejiwMjCEWqVUKQcqRYSsee6O43DmXVd.', 'sale')
ON DUPLICATE KEY UPDATE
  password = VALUES(password),
  role = VALUES(role);

-- Seed: categories
INSERT INTO categories (name) VALUES ('Electronics'), ('Drinks'), ('Snacks'), ('Stationery');

-- Seed: products
INSERT INTO products (name, description, price, stock, category_id) VALUES
('Coca Cola', 'Cold drink 330ml', 1.50, 100, 2),
('Pepsi', 'Cold drink 330ml', 1.50, 80, 2),
('Lay\'s Chips', 'Original flavor 50g', 2.00, 60, 3),
('Notebook', 'A5 lined notebook', 3.50, 40, 4),
('USB Cable', 'USB-C charging cable', 5.00, 30, 1),
('Pen', 'Blue ballpoint pen', 0.50, 200, 4),
('Water Bottle', 'Mineral water 500ml', 1.00, 150, 2),
('Chocolate Bar', 'Milk chocolate 50g', 1.80, 90, 3);
