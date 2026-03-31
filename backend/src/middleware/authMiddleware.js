const jwt = require('jsonwebtoken');

function requireAuth(req, res, next) {
  const authorization = req.headers.authorization || '';
  const [type, token] = authorization.split(' ');

  if (type !== 'Bearer' || !token) {
    return res.status(401).json({ message: 'Token tidak valid atau tidak ditemukan' });
  }

  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET || 'change-me');
    req.user = payload;
    return next();
  } catch (_) {
    return res.status(401).json({ message: 'Token invalid atau sudah kedaluwarsa' });
  }
}

module.exports = {
  requireAuth,
};
