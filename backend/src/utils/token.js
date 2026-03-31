const jwt = require('jsonwebtoken');

function generateToken(user) {
  return jwt.sign(
    {
      sub: user.id,
      email: user.email,
      role: user.role,
    },
    process.env.JWT_SECRET || 'change-me',
    { expiresIn: '7d' },
  );
}

module.exports = {
  generateToken,
};
