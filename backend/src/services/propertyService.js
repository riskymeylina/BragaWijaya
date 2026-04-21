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

async function findPropertyGalleryByPropertyId(id) {
  try {
    const [rows] = await pool.execute(
      `SELECT id, property_id, image_url, title, subtitle, detail_primary, detail_secondary, sort_order
       FROM property_gallery_images
       WHERE property_id = ?
       ORDER BY sort_order ASC, id ASC`,
      [id],
    );

    return rows;
  } catch (error) {
    // Keep detail endpoint backward-compatible if migration has not been applied yet.
    if (error && error.code === 'ER_NO_SUCH_TABLE') {
      console.warn('[property] gallery table missing, returning empty gallery', { propertyId: id });
      return [];
    }

    throw error;
  }
}

module.exports = {
  findAllAvailableProperties,
  findPropertyById,
  findPropertyGalleryByPropertyId,
};
