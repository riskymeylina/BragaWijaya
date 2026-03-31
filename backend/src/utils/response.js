function buildAuthResponse(message, token, user) {
  return {
    message,
    token,
    user: {
      name: user.name,
      email: user.email,
      phone: user.phone,
      role: user.role,
    },
  };
}

module.exports = {
  buildAuthResponse,
};
