const express = require('express');
const authMiddleware = require('../middleware/authMiddleware');
const likeService = require('../services/likeService');
const propertyService = require('../services/propertyService');

const router = express.Router();

// GET /api/likes - Get all liked properties for current user
router.get('/', authMiddleware.requireAuth, async (req, res) => {
  const userId = req.user?.id;
  if (!userId) {
    return res.status(401).json({ message: 'User tidak teridentifikasi' });
  }

  const { rows, error } = await likeService.getLikedProperties(userId);
  if (error) {
    return res.status(500).json({ message: 'Gagal mengambil data favorit' });
  }

  const properties = rows.map(row => ({
    id: row.id,
    slug: row.slug,
    title: row.title,
    category: row.category,
    location: row.location,
    price: row.price,
    thumbnailUrl: row.thumbnail_url,
    statusLabel: row.status_label || row.status,
  }));

  res.json({ properties });
});

// GET /api/likes/:propertyId - Check if property is liked
router.get('/:propertyId', authMiddleware.requireAuth, async (req, res) => {
  const userId = req.user?.id;
  const propertyId = parseInt(req.params.propertyId, 10);

  if (!userId || !propertyId) {
    return res.status(400).json({ message: 'Parameter tidak valid' });
  }

  const { liked, error } = await likeService.isPropertyLiked(userId, propertyId);
  if (error) {
    return res.status(500).json({ message: 'Gagal mengecek status favorit' });
  }

  res.json({ liked });
});

// POST /api/likes/:propertyId - Like a property
router.post('/:propertyId', authMiddleware.requireAuth, async (req, res) => {
  const userId = req.user?.id;
  const propertyId = parseInt(req.params.propertyId, 10);

  if (!userId || !propertyId) {
    return res.status(400).json({ message: 'Parameter tidak valid' });
  }

  const { success, error } = await likeService.likeProperty(userId, propertyId);
  if (error) {
    return res.status(500).json({ message: 'Gagal menambahkan ke favorit' });
  }

  if (!success) {
    return res.status(400).json({ message: 'Gagal menambahkan ke favorit' });
  }

  res.json({ message: 'Berhasil ditambahkan ke favorit' });
});

// DELETE /api/likes/:propertyId - Unlike a property
router.delete('/:propertyId', authMiddleware.requireAuth, async (req, res) => {
  const userId = req.user?.id;
  const propertyId = parseInt(req.params.propertyId, 10);

  if (!userId || !propertyId) {
    return res.status(400).json({ message: 'Parameter tidak valid' });
  }

  const { success, error } = await likeService.unlikeProperty(userId, propertyId);
  if (error) {
    return res.status(500).json({ message: 'Gagal menghapus dari favorit' });
  }

  if (!success) {
    return res.status(400).json({ message: 'Properti tidak ditemukan di favorit' });
  }

  res.json({ message: 'Berhasil dihapus dari favorit' });
});

module.exports = router;
