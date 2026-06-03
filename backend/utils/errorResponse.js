function serverError(res, err) {
  res.status(500).json({
    message: 'Server error',
    error: err.message || err.sqlMessage || err.code || 'Unknown error',
  });
}

module.exports = { serverError };
