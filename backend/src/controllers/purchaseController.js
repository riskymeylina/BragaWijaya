const purchaseService = require('../services/purchaseService');
const authService = require('../services/authService');

const VALID_PAYMENT_METHODS = new Set(['Cash Payment', 'Transfer Bank']);
const VALID_REVIEW_STATUSES = new Set(['confirmed', 'rejected']);
const VALID_FILTER_STATUSES = new Set([
  'pending_payment',
  'payment_uploaded',
  'payment_review',
  'confirmed',
  'rejected',
  'cancelled',
]);

function createError(message, statusCode) {
  const error = new Error(message);
  error.statusCode = statusCode;
  return error;
}

function validatePurchaseId(value) {
  const id = Number.parseInt(String(value || ''), 10);

  if (!Number.isInteger(id) || id <= 0) {
    throw createError('ID pemesanan tidak valid', 400);
  }

  return id;
}

function validatePropertyId(value) {
  const id = Number.parseInt(String(value || ''), 10);

  if (!Number.isInteger(id) || id <= 0) {
    throw createError('Properti tidak valid', 400);
  }

  return id;
}

function validateCreateBody(body) {
  const propertyId = validatePropertyId(body.propertyId);

  const paymentMethod = String(body.paymentMethod || '').trim();
  if (!VALID_PAYMENT_METHODS.has(paymentMethod)) {
    throw createError('Metode pembayaran tidak valid. Pilih: Cash Payment atau Transfer Bank', 400);
  }

  const buyerName = String(body.buyerName || '').trim();
  const buyerPhone = String(body.buyerPhone || '').trim();
  const buyerAddress = String(body.buyerAddress || '').trim();
  const notes = String(body.notes || '').trim();

  if (!buyerName) {
    throw createError('Nama pemesan wajib diisi', 400);
  }

  return {
    propertyId,
    paymentMethod,
    buyerName,
    buyerPhone: buyerPhone || null,
    buyerAddress: buyerAddress || null,
    notes: notes || null,
  };
}

function validateStatusUpdateBody(body) {
  const status = String(body.status || '').trim().toLowerCase();

  if (!VALID_REVIEW_STATUSES.has(status)) {
    throw createError('Status tidak valid. Gunakan: confirmed atau rejected', 400);
  }

  if (status === 'rejected') {
    const reason = String(body.rejectionReason || '').trim();
    if (!reason) {
      throw createError('Alasan penolakan wajib diisi', 400);
    }
    return { status, rejectionReason: reason };
  }

  return { status, rejectionReason: null };
}

function resolveAssetUrl(req, relPath) {
  if (!relPath) return null;
  if (/^https?:\/\//i.test(relPath)) return relPath;
  const normalised = relPath.startsWith('/') ? relPath : `/${relPath}`;
  return `${req.protocol}://${req.get('host')}${normalised}`;
}

function buildPurchasePayload(req, item) {
  return {
    id: item.id,
    buyerUserId: item.buyer_user_id,
    propertyId: item.property_id,
    propertyTitle: item.property_title,
    propertyLocation: item.property_location,
    propertyThumbnailUrl: resolveAssetUrl(req, item.property_thumbnail_url),
    propertyPrice: item.property_price,
    paymentMethod: item.payment_method,
    paymentAccountNumber: item.payment_account_number,
    paymentAccountName: item.payment_account_name,
    paymentBankNote: purchaseService.PAYMENT_BANK_NOTE,
    paymentAmount: item.payment_amount,
    paymentDueAt: item.payment_due_at,
    cancelledAt: item.cancelled_at,
    buyerNameSnapshot: item.buyer_name_snapshot,
    buyerPhoneSnapshot: item.buyer_phone_snapshot,
    buyerAddressSnapshot: item.buyer_address_snapshot,
    notes: item.notes,
    status: item.status,
    paymentProofUrl: resolveAssetUrl(req, item.payment_proof_path),
    paymentProofUploadedAt: item.payment_proof_uploaded_at,
    processedByUserId: item.processed_by_user_id,
    processedByName: item.processed_by_name,
    rejectionReason: item.rejection_reason,
    processedAt: item.processed_at,
    createdAt: item.created_at,
    updatedAt: item.updated_at,
  };
}

async function createPurchase(req, res, next) {
  try {
    await purchaseService.cancelOverduePendingPayments();
    const {
      propertyId,
      paymentMethod,
      buyerName,
      buyerPhone,
      buyerAddress,
      notes,
    } = validateCreateBody(req.body);

    const property = await purchaseService.findPropertyForPurchase(propertyId);
    if (!property || property.status !== 'available') {
      throw createError('Properti tidak ditemukan atau tidak tersedia untuk dibeli', 404);
    }

    const purchase = await purchaseService.createPurchase({
      buyerUserId: req.user.sub,
      propertyId,
      paymentMethod,
      buyerNameSnapshot: buyerName,
      buyerPhoneSnapshot: buyerPhone,
      buyerAddressSnapshot: buyerAddress,
      notes,
    });

    return res.status(201).json({
      message: 'Pesanan berhasil dibuat',
      purchase: buildPurchasePayload(req, purchase),
    });
  } catch (error) {
    return next(error);
  }
}

async function listMyOrders(req, res, next) {
  try {
    await purchaseService.cancelOverduePendingPayments();
    const purchases = await purchaseService.findPurchasesByBuyerId(req.user.sub);
    return res.status(200).json({
      message: 'Data pemesanan berhasil diambil',
      purchases: purchases.map((item) => buildPurchasePayload(req, item)),
    });
  } catch (error) {
    return next(error);
  }
}

async function listAllOrders(req, res, next) {
  try {
    await purchaseService.cancelOverduePendingPayments();
    const rawStatus = String(req.query.status || '').trim().toLowerCase();
    const status = rawStatus && VALID_FILTER_STATUSES.has(rawStatus) ? rawStatus : null;

    const purchases = await purchaseService.findAllPurchases({ status });
    return res.status(200).json({
      message: 'Data semua pemesanan berhasil diambil',
      purchases: purchases.map((item) => buildPurchasePayload(req, item)),
    });
  } catch (error) {
    return next(error);
  }
}

async function getPurchaseDetail(req, res, next) {
  try {
    await purchaseService.cancelOverduePendingPayments();
    const purchaseId = validatePurchaseId(req.params.id);
    const purchase = await purchaseService.findPurchaseById(purchaseId);

    if (!purchase) {
      throw createError('Data pemesanan tidak ditemukan', 404);
    }

    const userRole = String(req.user?.role || '').toLowerCase();
    if (userRole === 'pembeli' && purchase.buyer_user_id !== req.user.sub) {
      throw createError('Anda tidak memiliki akses ke pemesanan ini', 403);
    }

    return res.status(200).json({
      message: 'Detail pemesanan berhasil diambil',
      purchase: buildPurchasePayload(req, purchase),
    });
  } catch (error) {
    return next(error);
  }
}

async function uploadPaymentProof(req, res, next) {
  try {
    await purchaseService.cancelOverduePendingPayments();
    const purchaseId = validatePurchaseId(req.params.id);
    const purchase = await purchaseService.findPurchaseById(purchaseId);

    if (!purchase) {
      throw createError('Data pemesanan tidak ditemukan', 404);
    }

    if (purchase.buyer_user_id !== req.user.sub) {
      throw createError('Anda tidak memiliki akses ke pemesanan ini', 403);
    }

    if (purchase.status !== 'pending_payment') {
      throw createError(
        purchase.status === 'cancelled'
          ? 'Pesanan otomatis dibatalkan karena melewati batas waktu pembayaran'
          : 'Bukti pembayaran hanya dapat diunggah saat status masih "Menunggu Pembayaran"',
        400,
      );
    }

    if (!req.file) {
      throw createError('File bukti pembayaran wajib diunggah', 400);
    }

    const relativePath = `/uploads/payment-proofs/${req.file.filename}`;

    const updated = await purchaseService.setPaymentProof({
      id: purchaseId,
      paymentProofPath: relativePath,
    });

    return res.status(200).json({
      message: 'Bukti pembayaran berhasil diunggah',
      purchase: buildPurchasePayload(req, updated),
    });
  } catch (error) {
    return next(error);
  }
}

async function updatePurchaseStatus(req, res, next) {
  try {
    await purchaseService.cancelOverduePendingPayments();
    const purchaseId = validatePurchaseId(req.params.id);
    const { status, rejectionReason } = validateStatusUpdateBody(req.body);

    const purchase = await purchaseService.findPurchaseById(purchaseId);
    if (!purchase) {
      throw createError('Data pemesanan tidak ditemukan', 404);
    }

    const actionableStatuses = new Set(['payment_uploaded', 'payment_review']);
    if (!actionableStatuses.has(purchase.status)) {
      throw createError(
        'Pemesanan ini tidak dalam status yang dapat diproses (sudah dikonfirmasi atau ditolak)',
        400,
      );
    }

    if (!purchase.payment_proof_path) {
      throw createError('Bukti pembayaran belum diunggah oleh pembeli', 400);
    }

    const processor = await authService.findUserById(req.user.sub);
    const processorName = processor ? processor.name : 'Staf';

    const updated = await purchaseService.updatePurchaseStatus({
      id: purchaseId,
      status,
      rejectionReason,
      processedByUserId: req.user.sub,
      processedByName: processorName,
    });

    const isConfirmed = status === 'confirmed';
    return res.status(200).json({
      message: isConfirmed
        ? 'Pemesanan berhasil dikonfirmasi'
        : 'Pemesanan berhasil ditolak',
      purchase: buildPurchasePayload(req, updated),
    });
  } catch (error) {
    return next(error);
  }
}

module.exports = {
  createPurchase,
  listMyOrders,
  listAllOrders,
  getPurchaseDetail,
  uploadPaymentProof,
  updatePurchaseStatus,
};
