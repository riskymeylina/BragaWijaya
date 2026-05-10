const pool = require('../config/db');

async function findUsers({ role } = {}) {
  const params = [];
  const conditions = [];

  if (role) {
    conditions.push('role = ?');
    params.push(role);
  }

  const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  const [rows] = await pool.execute(
    `SELECT id, name, email, phone, role, profile_photo_path, created_at, updated_at
     FROM users
     ${whereClause}
     ORDER BY created_at DESC, id DESC`,
    params,
  );

  return rows;
}

async function updateUserRole(id, role) {
  await pool.execute(
    `UPDATE users
     SET role = ?, updated_at = CURRENT_TIMESTAMP
     WHERE id = ?`,
    [role, id],
  );

  const [rows] = await pool.execute(
    `SELECT id, name, email, phone, role, profile_photo_path, created_at, updated_at
     FROM users
     WHERE id = ?
     LIMIT 1`,
    [id],
  );

  return rows[0] || null;
}

async function deleteUser(id) {
  const [result] = await pool.execute('DELETE FROM users WHERE id = ?', [id]);
  return result.affectedRows > 0;
}

module.exports = {
  findUsers,
  updateUserRole,
  deleteUser,
};
