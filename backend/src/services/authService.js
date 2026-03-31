const pool = require('../config/db');
const { hashPassword, comparePassword } = require('../utils/password');

async function findUserByEmail(email) {
  const [rows] = await pool.execute(
    'SELECT id, name, email, phone, password_hash, role FROM users WHERE email = ? LIMIT 1',
    [email],
  );

  return rows[0] || null;
}

async function createUser({ name, email, phone, password }) {
  const passwordHash = await hashPassword(password);

  const [result] = await pool.execute(
    `INSERT INTO users (name, email, phone, password_hash, role)
     VALUES (?, ?, ?, ?, 'buyer')`,
    [name, email, phone, passwordHash],
  );

  return {
    id: result.insertId,
    name,
    email,
    phone,
    role: 'buyer',
  };
}

async function registerUser({ name, email, phone, password }) {
  const existingUser = await findUserByEmail(email);
  if (existingUser) {
    const error = new Error('Email sudah digunakan');
    error.statusCode = 409;
    throw error;
  }

  return createUser({ name, email, phone, password });
}

async function loginUser({ email, password }) {
  const user = await findUserByEmail(email);
  if (!user) {
    const error = new Error('Email atau password salah');
    error.statusCode = 401;
    throw error;
  }

  const isPasswordValid = await comparePassword(password, user.password_hash);
  if (!isPasswordValid) {
    const error = new Error('Email atau password salah');
    error.statusCode = 401;
    throw error;
  }

  return {
    id: user.id,
    name: user.name,
    email: user.email,
    phone: user.phone,
    role: user.role,
  };
}

module.exports = {
  registerUser,
  loginUser,
};
