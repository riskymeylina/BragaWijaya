const adminUserService = require('../services/adminUserService');
const authService = require('../services/authService');

const VALID_ROLES = new Set(['pembeli', 'staf', 'admin']);

function createError(message, statusCode) {
  const error = new Error(message);
  error.statusCode = statusCode;
  return error;
}

function validateUserId(value) {
  const id = Number.parseInt(String(value || ''), 10);
  if (!Number.isInteger(id) || id <= 0) {
    throw createError('ID user tidak valid', 400);
  }
  return id;
}

function normalizeRole(value) {
  const role = String(value || '').trim().toLowerCase();
  if (role && !VALID_ROLES.has(role)) {
    throw createError('Role user tidak valid', 400);
  }
  return role || null;
}

function buildUserPayload(user) {
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    phone: user.phone,
    role: user.role,
    profilePhotoPath: user.profile_photo_path,
    createdAt: user.created_at,
    updatedAt: user.updated_at,
  };
}

async function listUsers(req, res, next) {
  try {
    const role = normalizeRole(req.query.role);
    const users = await adminUserService.findUsers({ role });
    return res.status(200).json({
      message: 'Data user berhasil diambil',
      users: users.map(buildUserPayload),
    });
  } catch (error) {
    return next(error);
  }
}

async function updateUserRole(req, res, next) {
  try {
    const userId = validateUserId(req.params.id);
    const role = normalizeRole(req.body.role);
    if (!role) {
      throw createError('Role user wajib diisi', 400);
    }

    const user = await authService.findUserById(userId);
    if (!user) {
      throw createError('User tidak ditemukan', 404);
    }

    const updated = await adminUserService.updateUserRole(userId, role);
    return res.status(200).json({
      message: 'Role user berhasil diperbarui',
      user: buildUserPayload(updated),
    });
  } catch (error) {
    return next(error);
  }
}

async function deleteUser(req, res, next) {
  try {
    const userId = validateUserId(req.params.id);
    if (Number(userId) === Number(req.user.sub)) {
      throw createError('Admin tidak dapat menghapus akun sendiri', 400);
    }

    const user = await authService.findUserById(userId);
    if (!user) {
      throw createError('User tidak ditemukan', 404);
    }

    await adminUserService.deleteUser(userId);
    return res.status(200).json({ message: 'User berhasil dihapus' });
  } catch (error) {
    return next(error);
  }
}

module.exports = {
  listUsers,
  updateUserRole,
  deleteUser,
};
