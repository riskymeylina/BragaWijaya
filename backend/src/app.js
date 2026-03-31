require('dotenv').config();
const express = require('express');
const cors = require('cors');
const authRoutes = require('./routes/authRoutes');
const errorHandler = require('./middleware/errorHandler');

const app = express();

app.use(
  cors({
    origin: process.env.CORS_ORIGIN || '*',
  }),
);
app.use(express.json());

app.get('/api/health', (req, res) => {
  res.json({ message: 'Backend berjalan' });
});

app.use('/api/auth', authRoutes);
app.use(errorHandler);

module.exports = app;
