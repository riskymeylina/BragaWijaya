const authService = require('../services/authService');
const { sendPasswordResetCode } = require('../services/mailService');
const {
  generateToken,
  generateResetCode,
  generateResetSessionToken,
  hashResetValue,
} = require('../utils/token');
const { buildAuthResponse, buildUserResponse } = require('../utils/response');
const { deleteFileIfExists, toPublicProfilePhotoPath } = require('../utils/file');

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const RESET_CODE_LENGTH = 6;
const RESET_CODE_TTL_MINUTES = 15;
const RESET_SESSION_TTL_MINUTES = 10;
const RESET_RESEND_COOLDOWN_SECONDS = 60;
const RESET_MAX_ATTEMPTS = 5;

function createError(message, statusCode) {
  const error = new Error(message);
  error.statusCode = statusCode;
  return error;
}

function normalizeEmail(email) {
  return (email || '').trim().toLowerCase();
}

function isValidEmail(email) {
  return EMAIL_REGEX.test(email);
}

function validateRegisterBody(body) {
  if (!body.name?.trim() || !body.email?.trim() || !body.phone?.trim() || !body.password) {
    throw createError('Semua field wajib diisi', 400);
  }

  if (!isValidEmail(normalizeEmail(body.email))) {
    throw createError('Format email tidak valid', 400);
  }
}

function validateLoginBody(body) {
  if (!body.email?.trim() || !body.password) {
    throw createError('Email dan kata sandi wajib diisi', 400);
  }

  if (!isValidEmail(normalizeEmail(body.email))) {
    throw createError('Format email tidak valid', 400);
  }
}

function validateForgotPasswordBody(body) {
  const email = normalizeEmail(body.email);
  if (!email) {
    throw createError('Email wajib diisi', 400);
  }

  if (!isValidEmail(email)) {
    throw createError('Format email tidak valid', 400);
  }

  return email;
}

function validateVerifyResetCodeBody(body) {
  const email = validateForgotPasswordBody(body);
  const code = String(body.code || '').trim();

  if (!/^\d{6}$/.test(code)) {
    throw createError('Kode verifikasi harus 6 digit', 400);
  }

  return { email, code };
}

function validateResetPasswordBody(body) {
  const email = validateForgotPasswordBody(body);
  const resetToken = String(body.resetToken || '').trim();
  const newPassword = String(body.newPassword || '');

  if (!resetToken) {
    throw createError('Token reset tidak valid', 400);
  }

  if (newPassword.length < 8) {
    throw createError('Kata sandi baru minimal 8 karakter', 400);
  }

  return { email, resetToken, newPassword };
}

function createFutureDate(minutes) {
  return new Date(Date.now() + minutes * 60 * 1000);
}

function normalizeOptionalString(value) {
  return value == null ? '' : String(value).trim();
}

function normalizeOptionalNumber(value, fieldLabel) {
  if (value == null || value == '') {
    return null;
  }

  const number = Number(value);
  if (!Number.isFinite(number) || number <= 0) {
    throw createError(`${fieldLabel} harus lebih dari 0`, 400);
  }

  return Math.trunc(number);
}

function validatePropertyPreferencesBody(body) {
  const rawCategories = Array.isArray(body.preferredCategories) ? body.preferredCategories : [];
  const preferredCategories = rawCategories
    .map((item) => String(item || '').trim())
    .filter((item) => item.length > 0);

  if (preferredCategories.length === 0) {
    throw createError('Minimal satu kategori properti harus dipilih', 400);
  }

  const preferredLocation = normalizeOptionalString(body.preferredLocation);
  if (!preferredLocation) {
    throw createError('Lokasi diminati wajib diisi', 400);
  }

  const minPrice = normalizeOptionalNumber(body.minPrice, 'Harga minimum');
  const maxPrice = normalizeOptionalNumber(body.maxPrice, 'Harga maksimum');
  if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
    throw createError('Harga minimum tidak boleh lebih besar dari harga maksimum', 400);
  }

  return {
    preferredCategories,
    preferredLocation,
    minPrice,
    maxPrice,
    minBedrooms: normalizeOptionalNumber(body.minBedrooms, 'Minimal kamar tidur'),
    minBathrooms: normalizeOptionalNumber(body.minBathrooms, 'Minimal kamar mandi'),
    minBuildingArea: normalizeOptionalNumber(body.minBuildingArea, 'Luas bangunan minimum'),
    minLandArea: normalizeOptionalNumber(body.minLandArea, 'Luas tanah minimum'),
    notes: normalizeOptionalString(body.notes),
  };
}

function buildPropertyPreferencesResponse(message, preferences) {
  return {
    message,
    preferences: {
      preferredCategories: preferences.preferred_categories,
      preferredLocation: preferences.preferred_location,
      minPrice: preferences.min_price,
      maxPrice: preferences.max_price,
      minBedrooms: preferences.min_bedrooms,
      minBathrooms: preferences.min_bathrooms,
      minBuildingArea: preferences.min_building_area,
      minLandArea: preferences.min_land_area,
      notes: preferences.notes,
    },
  };
}

function hasResendCooldown(lastSentAt) {
  if (!lastSentAt) {
    return false;
  }

  const elapsed = Date.now() - new Date(lastSentAt).getTime();
  return elapsed < RESET_RESEND_COOLDOWN_SECONDS * 1000;
}

function isExpired(value) {
  return !value || new Date(value).getTime() <= Date.now();
}

async function register(req, res, next) {
  try {
    validateRegisterBody(req.body);

    const user = await authService.registerUser({
      name: req.body.name.trim(),
      email: normalizeEmail(req.body.email),
      phone: req.body.phone.trim(),
      password: req.body.password,
    });

    const token = generateToken(user);
    return res.status(201).json(buildAuthResponse('Registrasi berhasil', token, user));
  } catch (error) {
    return next(error);
  }
}

async function login(req, res, next) {
  try {
    validateLoginBody(req.body);

    const user = await authService.loginUser({
      email: normalizeEmail(req.body.email),
      password: req.body.password,
    });

    const token = generateToken(user);
    return res.status(200).json(buildAuthResponse('Login berhasil', token, user));
  } catch (error) {
    return next(error);
  }
}

async function forgotPassword(req, res, next) {
  const genericResponse = {
    message: 'Jika email terdaftar, kode verifikasi telah dikirim.',
  };

  try {
    const email = validateForgotPasswordBody(req.body);
    const user = await authService.findUserByEmail(email);

    if (!user) {
      return res.status(200).json(genericResponse);
    }

    const latestRequest = await authService.findLatestPasswordResetRequestByUserId(user.id);
    if (latestRequest && !isExpired(latestRequest.expires_at) && hasResendCooldown(latestRequest.last_sent_at)) {
      return res.status(200).json(genericResponse);
    }

    const resetCode = generateResetCode(RESET_CODE_LENGTH);
    await authService.createPasswordResetRequest({
      userId: user.id,
      codeHash: hashResetValue(resetCode),
      expiresAt: createFutureDate(RESET_CODE_TTL_MINUTES),
    });

    await sendPasswordResetCode({
      toEmail: user.email,
      code: resetCode,
      expiresInMinutes: RESET_CODE_TTL_MINUTES,
    });

    return res.status(200).json(genericResponse);
  } catch (error) {
    return next(error);
  }
}

async function verifyResetCode(req, res, next) {
  try {
    const { email, code } = validateVerifyResetCodeBody(req.body);
    const user = await authService.findUserByEmail(email);

    if (!user) {
      throw createError('Kode verifikasi tidak valid atau sudah kedaluwarsa', 400);
    }

    const latestRequest = await authService.findLatestPasswordResetRequestByUserId(user.id);
    if (!latestRequest || isExpired(latestRequest.expires_at)) {
      throw createError('Kode verifikasi tidak valid atau sudah kedaluwarsa', 400);
    }

    if (latestRequest.attempt_count >= RESET_MAX_ATTEMPTS) {
      await authService.consumePasswordResetRequest(latestRequest.id);
      throw createError('Kode verifikasi sudah tidak dapat digunakan', 400);
    }

    if (latestRequest.code_hash !== hashResetValue(code)) {
      const updatedRequest = await authService.incrementPasswordResetAttempt(latestRequest.id);
      if (updatedRequest.attempt_count >= RESET_MAX_ATTEMPTS) {
        await authService.consumePasswordResetRequest(latestRequest.id);
      }
      throw createError('Kode verifikasi tidak valid atau sudah kedaluwarsa', 400);
    }

    const resetToken = generateResetSessionToken();
    await authService.markPasswordResetVerified(
      latestRequest.id,
      hashResetValue(resetToken),
      createFutureDate(RESET_SESSION_TTL_MINUTES),
    );

    return res.status(200).json({
      message: 'Kode verifikasi berhasil',
      resetToken,
    });
  } catch (error) {
    return next(error);
  }
}

async function resetPassword(req, res, next) {
  try {
    const { email, resetToken, newPassword } = validateResetPasswordBody(req.body);
    const user = await authService.findUserByEmail(email);

    if (!user) {
      throw createError('Permintaan reset password tidak valid', 400);
    }

    const resetRequest = await authService.findValidPasswordResetSession(
      user.id,
      hashResetValue(resetToken),
    );

    if (!resetRequest) {
      throw createError('Permintaan reset password tidak valid atau sudah kedaluwarsa', 400);
    }

    await authService.updateUserPassword(user.id, newPassword);
    await authService.consumePasswordResetRequest(resetRequest.id);
    await authService.invalidatePasswordResetRequests(user.id);

    return res.status(200).json({
      message: 'Kata sandi berhasil diperbarui',
    });
  } catch (error) {
    return next(error);
  }
}

async function me(req, res, next) {
  try {
    const user = await authService.findUserById(req.user.sub);

    if (!user) {
      return res.status(401).json({ message: 'User tidak ditemukan' });
    }

    return res.status(200).json(buildUserResponse('Data user berhasil diambil', user));
  } catch (error) {
    return next(error);
  }
}

async function getPropertyPreferences(req, res, next) {
  try {
    const currentUser = await authService.findUserById(req.user.sub);
    if (!currentUser) {
      throw createError('User tidak ditemukan', 401);
    }

    const preferences = await authService.findUserPropertyPreferencesByUserId(req.user.sub);
    return res.status(200).json(buildPropertyPreferencesResponse('Preferensi properti berhasil diambil', preferences));
  } catch (error) {
    return next(error);
  }
}

async function updatePropertyPreferences(req, res, next) {
  try {
    const currentUser = await authService.findUserById(req.user.sub);
    if (!currentUser) {
      throw createError('User tidak ditemukan', 401);
    }

    const payload = validatePropertyPreferencesBody(req.body);
    const preferences = await authService.upsertUserPropertyPreferences(req.user.sub, payload);
    return res.status(200).json(buildPropertyPreferencesResponse('Preferensi properti berhasil disimpan', preferences));
  } catch (error) {
    return next(error);
  }
}

async function uploadProfilePhoto(req, res, next) {
  const newPublicPath = req.file ? toPublicProfilePhotoPath(req.file.filename) : null;

  try {
    if (!req.file) {
      throw createError('File foto profil wajib diunggah', 400);
    }

    const currentUser = await authService.findUserById(req.user.sub);
    if (!currentUser) {
      throw createError('User tidak ditemukan', 401);
    }

    const previousPhotoPath = currentUser.profile_photo_path;
    const updatedUser = await authService.updateProfilePhotoPath(req.user.sub, newPublicPath);

    await deleteFileIfExists(previousPhotoPath);

    return res.status(200).json(buildUserResponse('Foto profil berhasil diperbarui', updatedUser));
  } catch (error) {
    if (newPublicPath) {
      await deleteFileIfExists(newPublicPath).catch(() => {});
    }
    return next(error);
  }
}

module.exports = {
  register,
  login,
  forgotPassword,
  verifyResetCode,
  resetPassword,
  me,
  getPropertyPreferences,
  updatePropertyPreferences,
  uploadProfilePhoto,
};
