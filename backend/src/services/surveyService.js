const pool = require('../config/db');

async function createSurveyRequest({ buyerUserId, propertyId, requestedDate, requestedTime, notes }) {
  const [result] = await pool.execute(
    `INSERT INTO survey_requests (
      buyer_user_id,
      property_id,
      requested_date,
      requested_time,
      notes,
      status
    ) VALUES (?, ?, ?, ?, ?, 'pending')`,
    [buyerUserId, propertyId, requestedDate, requestedTime, notes],
  );

  return findSurveyRequestById(result.insertId);
}

async function findSurveyRequestsByBuyerId(buyerUserId) {
  const [rows] = await pool.execute(
    `SELECT sr.id, sr.buyer_user_id, sr.property_id, sr.requested_date, sr.requested_time,
            sr.notes, sr.status, sr.approved_schedule_date, sr.approved_schedule_time,
            sr.rejection_reason, sr.processed_by_user_id, sr.processed_at,
            sr.created_at, sr.updated_at,
            p.title AS property_title, p.location AS property_location,
            buyer.name AS buyer_name,
            processor.name AS processed_by_name
     FROM survey_requests sr
     INNER JOIN properties p ON p.id = sr.property_id
     INNER JOIN users buyer ON buyer.id = sr.buyer_user_id
     LEFT JOIN users processor ON processor.id = sr.processed_by_user_id
     WHERE sr.buyer_user_id = ?
     ORDER BY FIELD(sr.status, 'pending', 'approved', 'completed', 'rejected'), sr.requested_date ASC, sr.id DESC`,
    [buyerUserId],
  );

  return rows;
}

async function findSurveyRequestsForMarketing({ status } = {}) {
  const params = [];
  const conditions = [];

  if (status) {
    conditions.push('sr.status = ?');
    params.push(status);
  }

  const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  const [rows] = await pool.execute(
    `SELECT sr.id, sr.buyer_user_id, sr.property_id, sr.requested_date, sr.requested_time,
            sr.notes, sr.status, sr.approved_schedule_date, sr.approved_schedule_time,
            sr.rejection_reason, sr.processed_by_user_id, sr.processed_at,
            sr.created_at, sr.updated_at,
            p.title AS property_title, p.location AS property_location,
            buyer.name AS buyer_name,
            processor.name AS processed_by_name
     FROM survey_requests sr
     INNER JOIN properties p ON p.id = sr.property_id
     INNER JOIN users buyer ON buyer.id = sr.buyer_user_id
     LEFT JOIN users processor ON processor.id = sr.processed_by_user_id
     ${whereClause}
     ORDER BY FIELD(sr.status, 'pending', 'approved', 'completed', 'rejected'), sr.created_at DESC, sr.id DESC`,
    params,
  );

  return rows;
}

async function findSurveyRequestById(id) {
  const [rows] = await pool.execute(
    `SELECT sr.id, sr.buyer_user_id, sr.property_id, sr.requested_date, sr.requested_time,
            sr.notes, sr.status, sr.approved_schedule_date, sr.approved_schedule_time,
            sr.rejection_reason, sr.processed_by_user_id, sr.processed_at,
            sr.created_at, sr.updated_at,
            p.title AS property_title, p.location AS property_location,
            buyer.name AS buyer_name,
            processor.name AS processed_by_name
     FROM survey_requests sr
     INNER JOIN properties p ON p.id = sr.property_id
     INNER JOIN users buyer ON buyer.id = sr.buyer_user_id
     LEFT JOIN users processor ON processor.id = sr.processed_by_user_id
     WHERE sr.id = ?
     LIMIT 1`,
    [id],
  );

  return rows[0] || null;
}

async function findPropertyById(propertyId) {
  const [rows] = await pool.execute(
    `SELECT id, title, location, status
     FROM properties
     WHERE id = ?
     LIMIT 1`,
    [propertyId],
  );

  return rows[0] || null;
}

async function updateSurveyRequestStatus({
  id,
  status,
  approvedScheduleDate,
  approvedScheduleTime,
  rejectionReason,
  processedByUserId,
}) {
  if (status === 'approved') {
    await pool.execute(
      `UPDATE survey_requests
       SET status = 'approved',
           approved_schedule_date = ?,
           approved_schedule_time = ?,
           rejection_reason = NULL,
           processed_by_user_id = ?,
           processed_at = NOW()
       WHERE id = ?`,
      [approvedScheduleDate, approvedScheduleTime, processedByUserId, id],
    );
  } else if (status === 'completed') {
    await pool.execute(
      `UPDATE survey_requests
       SET status = 'completed',
           rejection_reason = NULL,
           processed_by_user_id = ?,
           processed_at = NOW()
       WHERE id = ?`,
      [processedByUserId, id],
    );
  } else {
    await pool.execute(
      `UPDATE survey_requests
       SET status = 'rejected',
           approved_schedule_date = NULL,
           approved_schedule_time = NULL,
           rejection_reason = ?,
           processed_by_user_id = ?,
           processed_at = NOW()
       WHERE id = ?`,
      [rejectionReason, processedByUserId, id],
    );
  }

  return findSurveyRequestById(id);
}

module.exports = {
  createSurveyRequest,
  findSurveyRequestsByBuyerId,
  findSurveyRequestsForMarketing,
  findSurveyRequestById,
  findPropertyById,
  updateSurveyRequestStatus,
};
