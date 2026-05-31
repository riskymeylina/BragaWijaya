const propertyService = require('../services/propertyService');

function createError(message, statusCode) {
  const error = new Error(message);
  error.statusCode = statusCode;
  return error;
}

function parseFeaturedQuery(value) {
  return String(value || '').trim().toLowerCase() === 'true';
}

function parsePropertyListQuery(query) {
  return {
    featuredOnly: parseFeaturedQuery(query.featured),
    q: query.q,
    category: query.category,
    brand: query.brand,
    size: query.size,
    minPrice: query.minPrice,
    maxPrice: query.maxPrice,
  };
}

function validatePropertyId(value) {
  const id = Number.parseInt(String(value || ''), 10);

  if (!Number.isInteger(id) || id <= 0) {
    throw createError('ID properti tidak valid', 400);
  }

  return id;
}

function optionalString(value) {
  const text = String(value ?? '').trim();
  return text || null;
}

function requiredString(value, fieldName) {
  const text = String(value ?? '').trim();
  if (!text) {
    throw createError(`${fieldName} wajib diisi`, 400);
  }
  return text;
}

function optionalNumber(value) {
  if (value === null || value === undefined || value === '') {
    return null;
  }

  const number = Number(value);
  if (!Number.isFinite(number) || number < 0) {
    throw createError('Nilai numerik properti tidak valid', 400);
  }

  return number;
}

function validatePropertyBody(body) {
  const price = Number(body.price);
  if (!Number.isFinite(price) || price < 0) {
    throw createError('Harga properti tidak valid', 400);
  }

  const status = String(body.status || 'available').trim().toLowerCase();
  const validStatuses = new Set(['available', 'booking', 'sold', 'archived']);
  if (!validStatuses.has(status)) {
    throw createError('Status properti tidak valid', 400);
  }

  return {
    slug: requiredString(body.slug, 'Slug'),
    title: requiredString(body.title, 'Judul properti'),
    category: requiredString(body.category, 'Kategori'),
    location: requiredString(body.location, 'Lokasi'),
    address: optionalString(body.address),
    price,
    thumbnailUrl: optionalString(body.thumbnailUrl),
    imageUrl: optionalString(body.imageUrl),
    promoBadge: optionalString(body.promoBadge),
    shortDescription: optionalString(body.shortDescription),
    description: optionalString(body.description),
    bedrooms: optionalNumber(body.bedrooms),
    bathrooms: optionalNumber(body.bathrooms),
    buildingArea: optionalNumber(body.buildingArea),
    landArea: optionalNumber(body.landArea),
    status,
    isFeatured: Boolean(body.isFeatured),
  };
}

function toAssetUrl(req, value) {
  if (!value) {
    return value;
  }

  if (/^https?:\/\//i.test(value)) {
    return value;
  }

  const normalizedPath = value.startsWith('/') ? value : `/${value}`;
  return `${req.protocol}://${req.get('host')}${normalizedPath}`;
}

function buildPropertyPayload(req, property) {
  return {
    id: property.id,
    slug: property.slug,
    title: property.title,
    category: property.category,
    location: property.location,
    address: property.address,
    price: property.price,
    thumbnailUrl: toAssetUrl(req, property.thumbnail_url),
    imageUrl: toAssetUrl(req, property.image_url),
    promoBadge: property.promo_badge,
    shortDescription: property.short_description,
    description: property.description,
    bedrooms: property.bedrooms,
    bathrooms: property.bathrooms,
    buildingArea: property.building_area,
    landArea: property.land_area,
    status: property.status,
    statusLabel: property.status === 'booking'
      ? 'Sedang Dibooking'
      : property.status === 'sold'
        ? 'Terjual'
        : property.status === 'archived'
          ? 'Diarsipkan'
          : 'Tersedia',
    isFeatured: Boolean(property.is_featured),
  };
}

function buildGalleryPayload(req, item) {
  return {
    id: item.id,
    imageUrl: toAssetUrl(req, item.image_url),
    title: item.title,
    subtitle: item.subtitle,
    details: [item.detail_primary, item.detail_secondary].filter(
      (detail) => typeof detail === 'string' && detail.trim().length > 0,
    ),
  };
}

async function listProperties(req, res, next) {
  try {
    const filters = parsePropertyListQuery(req.query);
    console.info('[property] list request started', filters);
    const properties = await propertyService.findAllAvailableProperties(filters);

    console.info('[property] list request completed', {
      featuredOnly: filters.featuredOnly,
      count: properties.length,
    });

    return res.status(200).json({
      message: 'Data properti berhasil diambil',
      properties: properties.map((property) => buildPropertyPayload(req, property)),
    });
  } catch (error) {
    return next(error);
  }
}

async function listPropertyFilters(req, res, next) {
  try {
    const filters = await propertyService.findAvailablePropertyFilters();
    return res.status(200).json({
      message: 'Filter properti berhasil diambil',
      filters,
    });
  } catch (error) {
    return next(error);
  }
}

async function listAdminProperties(req, res, next) {
  try {
    const properties = await propertyService.findAllProperties();
    return res.status(200).json({
      message: 'Data properti admin berhasil diambil',
      properties: properties.map((property) => buildPropertyPayload(req, property)),
    });
  } catch (error) {
    return next(error);
  }
}

async function createAdminProperty(req, res, next) {
  try {
    const payload = validatePropertyBody(req.body);
    const slugOwner = await propertyService.findPropertyBySlug(payload.slug);
    if (slugOwner) {
      throw createError('Slug properti sudah digunakan', 409);
    }

    const property = await propertyService.createProperty(payload);
    return res.status(201).json({
      message: 'Properti berhasil ditambahkan',
      property: buildPropertyPayload(req, property),
    });
  } catch (error) {
    return next(error);
  }
}

async function updateAdminProperty(req, res, next) {
  try {
    const propertyId = validatePropertyId(req.params.id);
    const existing = await propertyService.findPropertyById(propertyId);
    if (!existing) {
      throw createError('Properti tidak ditemukan', 404);
    }

    const payload = validatePropertyBody(req.body);
    const slugOwner = await propertyService.findPropertyBySlug(payload.slug);
    if (slugOwner && Number(slugOwner.id) !== Number(propertyId)) {
      throw createError('Slug properti sudah digunakan', 409);
    }

    const property = await propertyService.updateProperty(propertyId, payload);
    return res.status(200).json({
      message: 'Properti berhasil diperbarui',
      property: buildPropertyPayload(req, property),
    });
  } catch (error) {
    return next(error);
  }
}

async function deleteAdminProperty(req, res, next) {
  try {
    const propertyId = validatePropertyId(req.params.id);
    const existing = await propertyService.findPropertyById(propertyId);
    if (!existing) {
      throw createError('Properti tidak ditemukan', 404);
    }

    const property = await propertyService.deleteProperty(propertyId);
    return res.status(200).json({
      message: 'Properti berhasil diarsipkan',
      property: buildPropertyPayload(req, property),
    });
  } catch (error) {
    return next(error);
  }
}

async function getPropertyDetail(req, res, next) {
  try {
    const propertyId = validatePropertyId(req.params.id);
    console.info('[property] detail request started', { propertyId });
    const property = await propertyService.findPropertyById(propertyId);

    if (!property || property.status === 'archived') {
      console.info('[property] detail request not found', { propertyId });
      throw createError('Properti tidak ditemukan', 404);
    }

    const galleryItems = await propertyService.findPropertyGalleryByPropertyId(propertyId);

    console.info('[property] detail request completed', {
      propertyId,
      galleryCount: galleryItems.length,
    });

    return res.status(200).json({
      message: 'Detail properti berhasil diambil',
      property: {
        ...buildPropertyPayload(req, property),
        gallery: galleryItems.map((item) => buildGalleryPayload(req, item)),
      },
    });
  } catch (error) {
    return next(error);
  }
}

module.exports = {
  listProperties,
  listPropertyFilters,
  listAdminProperties,
  createAdminProperty,
  updateAdminProperty,
  deleteAdminProperty,
  getPropertyDetail,
};
