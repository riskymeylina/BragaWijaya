const authService = require('../services/authService');
const { generateToken } = require('../utils/token');
const { buildAuthResponse, buildUserResponse } = require('../utils/response');
const { deleteFileIfExists, toPublicProfilePhotoPath } = require('../utils/file');

function validateRegisterBody(body) {
  if (!body.name?.trim() || !body.email?.trim() || !body.phone?.trim() || !body.password) {
    const error = new Error('Semua field wajib diisi');
    error.statusCode = 400;
    throw error;
  }
}

function validateLoginBody(body) {
  if (!body.email?.trim() || !body.password) {
    const error = new Error('Email dan kata sandi wajib diisi');
    error.statusCode = 400;
    throw error;
  }
}

async function register(req, res, next) {
  try {
    validateRegisterBody(req.body);

    const user = await authService.registerUser({
      name: req.body.name.trim(),
      email: req.body.email.trim().toLowerCase(),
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
      email: req.body.email.trim().toLowerCase(),
      password: req.body.password,
    });

    const token = generateToken(user);
    return res.status(200).json(buildAuthResponse('Login berhasil', token, user));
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

async function uploadProfilePhoto(req, res, next) {
  const newPublicPath = req.file ? toPublicProfilePhotoPath(req.file.filename) : null;

  try {
    if (!req.file) {
      const error = new Error('File foto profil wajib diunggah');
      error.statusCode = 400;
      throw error;
    }

    const currentUser = await authService.findUserById(req.user.sub);
    if (!currentUser) {
      const error = new Error('User tidak ditemukan');
      error.statusCode = 401;
      throw error;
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
  me,
  uploadProfilePhoto,
};
