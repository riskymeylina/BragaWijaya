const pool = require('../config/db');

const SELECT_COLUMNS = `
  id,
  user_id,
  title,
  message,
  type,
  action_url,
  image_url,
  read_at,
  created_at,
  updated_at
`;

function normalizeLimit(value) {
  const limit = Number.parseInt(String(value || ''), 10);
  if (!Number.isInteger(limit) || limit <= 0) {
    return 50;
  }
  return Math.min(limit, 100);
}

function normalizeOffset(value) {
  const offset = Number.parseInt(String(value || ''), 10);
  return Number.isInteger(offset) && offset > 0 ? offset : 0;
}

async function findNotificationsByUserId(userId, { search, limit, offset } = {}) {
  const params = [userId];
  const conditions = ['user_id = ?'];

  if (search) {
    conditions.push('(title LIKE ? OR message LIKE ? OR type LIKE ?)');
    const keyword = `%${search}%`;
    params.push(keyword, keyword, keyword);
  }

  const normalizedLimit = normalizeLimit(limit);
  const normalizedOffset = normalizeOffset(offset);

  const [rows] = await pool.execute(
    `SELECT ${SELECT_COLUMNS}
     FROM notifications
     WHERE ${conditions.join(' AND ')}
     ORDER BY created_at DESC, id DESC
     LIMIT ${normalizedLimit} OFFSET ${normalizedOffset}`,
    params,
  );
  return rows;
}

async function findNotificationForUser({ id, userId }) {
  const [rows] = await pool.execute(
    `SELECT ${SELECT_COLUMNS}
     FROM notifications
     WHERE id = ? AND user_id = ?
     LIMIT 1`,
    [id, userId],
  );
  return rows[0] || null;
}

async function markNotificationAsRead({ id, userId }) {
  await pool.execute(
    `UPDATE notifications
     SET read_at = COALESCE(read_at, NOW())
     WHERE id = ? AND user_id = ?`,
    [id, userId],
  );
  return findNotificationForUser({ id, userId });
}

async function deleteNotificationForUser({ id, userId }) {
  const [result] = await pool.execute(
    `DELETE FROM notifications
     WHERE id = ? AND user_id = ?`,
    [id, userId],
  );
  return result.affectedRows > 0;
}

module.exports = {
  findNotificationsByUserId,
  findNotificationForUser,
  markNotificationAsRead,
  deleteNotificationForUser,
};

async function createNotification({ userId, title, message, type = 'info', actionUrl = null, imageUrl = null }) {
  const [result] = await pool.execute(
    `INSERT INTO notifications (user_id, title, message, type, action_url, image_url) VALUES (?, ?, ?, ?, ?, ?)`,
    [userId, title, message, type, actionUrl, imageUrl],
  );

  const [rows] = await pool.execute(
    `SELECT ${SELECT_COLUMNS} FROM notifications WHERE id = ? LIMIT 1`,
    [result.insertId],
  );

  return rows[0] || null;
}

module.exports.createNotification = createNotification;
