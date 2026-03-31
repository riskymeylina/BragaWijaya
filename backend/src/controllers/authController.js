const authService = require('../services/authService');
const { generateToken } = require('../utils/token');
const { buildAuthResponse } = require('../utils/response');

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

module.exports = {
  register,
  login,
};
