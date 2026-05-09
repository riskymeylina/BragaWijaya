const pool = require('../config/db');

const SELECT_COLUMNS = `
  cr.id,
  cr.buyer_user_id,
  cr.property_id,
  cr.topic,
  cr.preferred_contact_method,
  cr.message,
  cr.status,
  cr.staff_notes,
  cr.processed_by_user_id,
  cr.processed_at,
  cr.created_at,
  cr.updated_at,
  buyer.name AS buyer_name,
  p.title AS property_title,
  p.location AS property_location,
  processor.name AS processed_by_name
`;

const BASE_JOIN = `
  FROM property_consultation_requests cr
  INNER JOIN users buyer ON buyer.id = cr.buyer_user_id
  LEFT JOIN properties p ON p.id = cr.property_id
  LEFT JOIN users processor ON processor.id = cr.processed_by_user_id
`;

async function findConsultationById(id) {
  const [rows] = await pool.execute(
    `SELECT ${SELECT_COLUMNS} ${BASE_JOIN} WHERE cr.id = ? LIMIT 1`,
    [id],
  );
  return rows[0] || null;
}

async function findConsultationsByBuyerId(buyerUserId) {
  const [rows] = await pool.execute(
    `SELECT ${SELECT_COLUMNS} ${BASE_JOIN}
     WHERE cr.buyer_user_id = ?
     ORDER BY FIELD(cr.status, 'pending', 'contacted', 'resolved', 'rejected'), cr.created_at DESC, cr.id DESC`,
    [buyerUserId],
  );
  return rows;
}

async function findAllConsultations({ status } = {}) {
  const params = [];
  const conditions = [];

  if (status) {
    conditions.push('cr.status = ?');
    params.push(status);
  }

  const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  const [rows] = await pool.execute(
    `SELECT ${SELECT_COLUMNS} ${BASE_JOIN}
     ${whereClause}
     ORDER BY FIELD(cr.status, 'pending', 'contacted', 'resolved', 'rejected'), cr.created_at DESC, cr.id DESC`,
    params,
  );
  return rows;
}

async function createConsultationRequest({
  buyerUserId,
  propertyId,
  topic,
  preferredContactMethod,
  message,
}) {
  const [result] = await pool.execute(
    `INSERT INTO property_consultation_requests (
       buyer_user_id,
       property_id,
       topic,
       preferred_contact_method,
       message,
       status
     ) VALUES (?, ?, ?, ?, ?, 'pending')`,
    [buyerUserId, propertyId || null, topic, preferredContactMethod, message],
  );

  return findConsultationById(result.insertId);
}

async function updateConsultationStatus({ id, status, staffNotes, processedByUserId }) {
  await pool.execute(
    `UPDATE property_consultation_requests
     SET status = ?,
         staff_notes = ?,
         processed_by_user_id = ?,
         processed_at = NOW()
     WHERE id = ?`,
    [status, staffNotes || null, processedByUserId, id],
  );
  return findConsultationById(id);
}

async function findPropertyForConsultation(propertyId) {
  const [rows] = await pool.execute(
    `SELECT id, title, location, status FROM properties WHERE id = ? LIMIT 1`,
    [propertyId],
  );
  return rows[0] || null;
}

module.exports = {
  findConsultationById,
  findConsultationsByBuyerId,
  findAllConsultations,
  createConsultationRequest,
  updateConsultationStatus,
  findPropertyForConsultation,
};
