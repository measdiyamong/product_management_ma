const mysql = require('mysql2');

// Create a connection pool to MySQL
const pool = mysql.createPool({
  host: 'localhost',
  user: 'Mong',         // Change to your MySQL username
  password: '123',         // Change to your MySQL password
  database: 'pos_db',
  waitForConnections: true,
  connectionLimit: 10,
});

// Use promise-based queries
const db = pool.promise();

module.exports = db;
