const rateLimit = require('express-rate-limit');

function createAuthRateLimiter({ windowMinutes, maxRequests, message }) {
  return rateLimit({
    windowMs: windowMinutes * 60 * 1000,
    max: maxRequests,
    standardHeaders: true,
    legacyHeaders: false,
    message: { message },
  });
}

const registerRateLimiter = createAuthRateLimiter({
  windowMinutes: 15,
  maxRequests: 10,
  message: 'Terlalu banyak percobaan pendaftaran. Coba lagi beberapa saat lagi.',
});

const loginRateLimiter = createAuthRateLimiter({
  windowMinutes: 15,
  maxRequests: 8,
  message: 'Terlalu banyak percobaan login. Coba lagi beberapa saat lagi.',
});

const forgotPasswordRateLimiter = createAuthRateLimiter({
  windowMinutes: 15,
  maxRequests: 5,
  message: 'Terlalu banyak permintaan reset password. Coba lagi beberapa saat lagi.',
});

const verifyResetCodeRateLimiter = createAuthRateLimiter({
  windowMinutes: 10,
  maxRequests: 10,
  message: 'Terlalu banyak percobaan verifikasi kode. Coba lagi beberapa saat lagi.',
});

const resetPasswordRateLimiter = createAuthRateLimiter({
  windowMinutes: 15,
  maxRequests: 8,
  message: 'Terlalu banyak percobaan ubah kata sandi. Coba lagi beberapa saat lagi.',
});

module.exports = {
  registerRateLimiter,
  loginRateLimiter,
  forgotPasswordRateLimiter,
  verifyResetCodeRateLimiter,
  resetPasswordRateLimiter,
};
