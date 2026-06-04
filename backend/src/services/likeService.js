const pool = require('../config/db');

async function getLikedProperties(userId) {
  try {
    const [rows] = await pool.execute(
      `SELECT p.* FROM properties p
       INNER JOIN user_liked_properties ulp ON p.id = ulp.property_id
       WHERE ulp.user_id = ?
       ORDER BY ulp.created_at DESC`,
      [userId]
    );
    return { rows, error: null };
  } catch (err) {
    return { rows: [], error: err };
  }
}

async function isPropertyLiked(userId, propertyId) {
  try {
    const [rows] = await pool.execute(
      `SELECT id FROM user_liked_properties
       WHERE user_id = ? AND property_id = ?`,
      [userId, propertyId]
    );
    return { liked: rows.length > 0, error: null };
  } catch (err) {
    return { liked: false, error: err };
  }
}

async function likeProperty(userId, propertyId) {
  try {
    await pool.execute(
      `INSERT INTO user_liked_properties (user_id, property_id)
       VALUES (?, ?)
       ON DUPLICATE KEY UPDATE created_at = CURRENT_TIMESTAMP`,
      [userId, propertyId]
    );
    return { success: true, error: null };
  } catch (err) {
    return { success: false, error: err };
  }
}

async function unlikeProperty(userId, propertyId) {
  try {
    const [result] = await pool.execute(
      `DELETE FROM user_liked_properties
       WHERE user_id = ? AND property_id = ?`,
      [userId, propertyId]
    );
    return { success: result.affectedRows > 0, error: null };
  } catch (err) {
    return { success: false, error: err };
  }
}

module.exports = {
  getLikedProperties,
  isPropertyLiked,
  likeProperty,
  unlikeProperty,
};
