const pool = require('../config/db');

function normalizeTextFilter(value) {
  const text = String(value || '').trim();
  return text.length > 0 ? text : null;
}

function normalizeNumberFilter(value) {
  const number = Number(value);
  return Number.isFinite(number) && number >= 0 ? number : null;
}

async function findAllAvailableProperties({
  featuredOnly = false,
  q,
  category,
  brand,
  size,
  minPrice,
  maxPrice,
} = {}) {
  const conditions = [`status IN ('available', 'booking', 'sold')`];
  const params = [];
  const keyword = normalizeTextFilter(q);
  const categoryFilter = normalizeTextFilter(category || brand);
  const sizeFilter = normalizeTextFilter(size);
  const minPriceFilter = normalizeNumberFilter(minPrice);
  const maxPriceFilter = normalizeNumberFilter(maxPrice);

  if (featuredOnly) {
    conditions.push('is_featured = ?');
    params.push(true);
  }

  if (keyword) {
    conditions.push(
      `(title LIKE ? OR category LIKE ? OR location LIKE ? OR address LIKE ? OR short_description LIKE ?)`,
    );
    const keywordParam = `%${keyword}%`;
    params.push(keywordParam, keywordParam, keywordParam, keywordParam, keywordParam);
  }

  if (categoryFilter) {
    conditions.push('category = ?');
    params.push(categoryFilter);
  }

  if (sizeFilter) {
    if (sizeFilter === 'Kecil') {
      conditions.push('COALESCE(building_area, 0) <= ?');
      params.push(60);
    } else if (sizeFilter === 'Sedang') {
      conditions.push('COALESCE(building_area, 0) > ? AND COALESCE(building_area, 0) <= ?');
      params.push(60, 120);
    } else if (sizeFilter === 'Besar') {
      conditions.push('COALESCE(building_area, 0) > ?');
      params.push(120);
    }
  }

  if (minPriceFilter !== null) {
    conditions.push('price >= ?');
    params.push(minPriceFilter);
  }

  if (maxPriceFilter !== null) {
    conditions.push('price <= ?');
    params.push(maxPriceFilter);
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

async function findAvailablePropertyFilters() {
  const [categoryRows] = await pool.execute(
    `SELECT DISTINCT category
     FROM properties
     WHERE status IN ('available', 'booking', 'sold') AND category IS NOT NULL AND category <> ''
     ORDER BY category ASC`,
  );

  const [areaRows] = await pool.execute(
    `SELECT MIN(building_area) AS min_building_area, MAX(building_area) AS max_building_area
     FROM properties
     WHERE status IN ('available', 'booking', 'sold')`,
  );

  const maxBuildingArea = Number(areaRows[0]?.max_building_area || 0);
  const sizes = [];
  if (maxBuildingArea > 0) {
    sizes.push('Kecil');
  }
  if (maxBuildingArea > 60) {
    sizes.push('Sedang');
  }
  if (maxBuildingArea > 120) {
    sizes.push('Besar');
  }

  return {
    brands: categoryRows.map((row) => row.category).filter(Boolean),
    sizes,
  };
}

async function findPropertyBySlug(slug) {
  const [rows] = await pool.execute(
    `SELECT id, slug, title, category, location, address, price, thumbnail_url, image_url,
            promo_badge, short_description, description, bedrooms, bathrooms,
            building_area, land_area, status, is_featured, created_at, updated_at
     FROM properties
     WHERE slug = ?
     LIMIT 1`,
    [slug],
  );

  return rows[0] || null;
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

async function findAllProperties() {
  const [rows] = await pool.execute(
    `SELECT id, slug, title, category, location, address, price, thumbnail_url, image_url,
            promo_badge, short_description, description, bedrooms, bathrooms,
            building_area, land_area, status, is_featured, created_at, updated_at
     FROM properties
     ORDER BY updated_at DESC, id DESC`,
  );

  return rows;
}

async function createProperty(data) {
  const [result] = await pool.execute(
    `INSERT INTO properties (
       slug, title, category, location, address, price, thumbnail_url, image_url,
       promo_badge, short_description, description, bedrooms, bathrooms,
       building_area, land_area, status, is_featured
     ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      data.slug,
      data.title,
      data.category,
      data.location,
      data.address,
      data.price,
      data.thumbnailUrl,
      data.imageUrl,
      data.promoBadge,
      data.shortDescription,
      data.description,
      data.bedrooms,
      data.bathrooms,
      data.buildingArea,
      data.landArea,
      data.status,
      data.isFeatured,
    ],
  );

  return findPropertyById(result.insertId);
}

async function updateProperty(id, data) {
  await pool.execute(
    `UPDATE properties
     SET slug = ?,
         title = ?,
         category = ?,
         location = ?,
         address = ?,
         price = ?,
         thumbnail_url = ?,
         image_url = ?,
         promo_badge = ?,
         short_description = ?,
         description = ?,
         bedrooms = ?,
         bathrooms = ?,
         building_area = ?,
         land_area = ?,
         status = ?,
         is_featured = ?,
         updated_at = CURRENT_TIMESTAMP
     WHERE id = ?`,
    [
      data.slug,
      data.title,
      data.category,
      data.location,
      data.address,
      data.price,
      data.thumbnailUrl,
      data.imageUrl,
      data.promoBadge,
      data.shortDescription,
      data.description,
      data.bedrooms,
      data.bathrooms,
      data.buildingArea,
      data.landArea,
      data.status,
      data.isFeatured,
      id,
    ],
  );

  return findPropertyById(id);
}

async function deleteProperty(id) {
  await pool.execute(
    `UPDATE properties
     SET status = 'archived', updated_at = CURRENT_TIMESTAMP
     WHERE id = ?`,
    [id],
  );

  return findPropertyById(id);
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
  findAvailablePropertyFilters,
  findAllProperties,
  findPropertyBySlug,
  findPropertyById,
  findPropertyGalleryByPropertyId,
  createProperty,
  updateProperty,
  deleteProperty,
};
