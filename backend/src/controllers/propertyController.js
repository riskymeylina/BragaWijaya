const propertyService = require('../services/propertyService');

function createError(message, statusCode) {
  const error = new Error(message);
  error.statusCode = statusCode;
  return error;
}

function parseFeaturedQuery(value) {
  return String(value || '').trim().toLowerCase() === 'true';
}

function validatePropertyId(value) {
  const id = Number.parseInt(String(value || ''), 10);

  if (!Number.isInteger(id) || id <= 0) {
    throw createError('ID properti tidak valid', 400);
  }

  return id;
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
    const featuredOnly = parseFeaturedQuery(req.query.featured);
    console.info('[property] list request started', { featuredOnly });
    const properties = await propertyService.findAllAvailableProperties({
      featuredOnly,
    });

    console.info('[property] list request completed', {
      featuredOnly,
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

async function getPropertyDetail(req, res, next) {
  try {
    const propertyId = validatePropertyId(req.params.id);
    console.info('[property] detail request started', { propertyId });
    const property = await propertyService.findPropertyById(propertyId);

    if (!property || property.status !== 'available') {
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
  getPropertyDetail,
};
