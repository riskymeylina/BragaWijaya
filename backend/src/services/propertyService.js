const pool = require('../config/db');

async function findAllAvailableProperties({ featuredOnly = false } = {}) {
  const conditions = [`status = 'available'`];
  const params = [];

  if (featuredOnly) {
    conditions.push('is_featured = ?');
    params.push(true);
  }

  const [rows] = await pool.execute(
    `SELECT id, slug, title, category, location, address, price, thumbnail_url, image_url,
            promo_badge, short_description, description, bedrooms, bathrooms,
            building_area, land_area, status, is_featured, created_at, updated_at
     FROM properties
     WHERE ${conditions.join(' AND ')}
     ORDER BY is_featured DESC, id ASC`,
    params,
  );

  return rows;
}

async function findPropertyById(id) {
  const [rows] = await pool.execute(
    `SELECT id, slug, title, category, location, address, price, thumbnail_url, image_url,
            promo_badge, short_description, description, bedrooms, bathrooms,
            building_area, land_area, status, is_featured, created_at, updated_at
     FROM properties
     WHERE id = ?
     LIMIT 1`,
    [id],
  );

  return rows[0] || null;
}

module.exports = {
  findAllAvailableProperties,
  findPropertyById,
};
