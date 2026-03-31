const pool = require('../config/db');
const { hashPassword, comparePassword } = require('../utils/password');

async function findUserByEmail(email) {
  const [rows] = await pool.execute(
    'SELECT id, name, email, phone, password_hash, role, profile_photo_path FROM users WHERE email = ? LIMIT 1',
    [email],
  );

  return rows[0] || null;
}

async function findUserById(id) {
  const [rows] = await pool.execute(
    'SELECT id, name, email, phone, role, profile_photo_path FROM users WHERE id = ? LIMIT 1',
    [id],
  );

  return rows[0] || null;
}

async function createUser({ name, email, phone, password }) {
  const passwordHash = await hashPassword(password);

  const [result] = await pool.execute(
    `INSERT INTO users (name, email, phone, password_hash, role, profile_photo_path)
     VALUES (?, ?, ?, ?, 'buyer', NULL)`,
    [name, email, phone, passwordHash],
  );

  return {
    id: result.insertId,
    name,
    email,
    phone,
    role: 'buyer',
    profile_photo_path: null,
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
    profile_photo_path: user.profile_photo_path,
  };
}

async function updateProfilePhotoPath(userId, profilePhotoPath) {
  await pool.execute('UPDATE users SET profile_photo_path = ? WHERE id = ?', [profilePhotoPath, userId]);
  return findUserById(userId);
}

module.exports = {
  findUserById,
  registerUser,
  loginUser,
  updateProfilePhotoPath,
};
