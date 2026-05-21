const pool = require('../config/db');
const purchaseService = require('./purchaseService');

function buildDateConditions({ from, to } = {}) {
  const conditions = [`pp.status = 'confirmed'`];
  const params = [];

  if (from) {
    conditions.push('DATE(COALESCE(pp.processed_at, pp.updated_at, pp.created_at)) >= ?');
    params.push(from);
  }

  if (to) {
    conditions.push('DATE(COALESCE(pp.processed_at, pp.updated_at, pp.created_at)) <= ?');
    params.push(to);
  }

  return { conditions, params };
}

async function getSalesReport({ from, to } = {}) {
  const { conditions, params } = buildDateConditions({ from, to });
  const whereClause = `WHERE ${conditions.join(' AND ')}`;

  const [rows] = await pool.execute(
    `SELECT pp.id,
            pp.buyer_user_id,
            pp.property_id,
            pp.payment_method,
            pp.payment_account_number,
            pp.payment_account_name,
            pp.payment_amount,
            pp.payment_due_at,
            pp.cancelled_at,
            pp.buyer_name_snapshot,
            pp.buyer_phone_snapshot,
            pp.buyer_address_snapshot,
            pp.notes,
            pp.status,
            pp.payment_proof_path,
            pp.payment_proof_uploaded_at,
            pp.processed_by_user_id,
            pp.processed_by_name,
            pp.rejection_reason,
            pp.processed_at,
            pp.created_at,
            pp.updated_at,
            p.title AS property_title,
            p.location AS property_location,
            p.price AS property_price
     FROM property_purchases pp
     INNER JOIN properties p ON p.id = pp.property_id
     ${whereClause}
     ORDER BY COALESCE(pp.processed_at, pp.updated_at, pp.created_at) DESC`,
    params,
  );

  const totalRevenue = rows.reduce((total, row) => total + Number(row.property_price || 0), 0);
  return { rows, totalRevenue };
}

async function getAvailabilityReport() {
  const [summaryRows] = await pool.execute(
    `SELECT status, COUNT(*) AS total
     FROM properties
     GROUP BY status
     ORDER BY status ASC`,
  );

  const [properties] = await pool.execute(
    `SELECT id, slug, title, category, location, address, price, status, is_featured, updated_at
     FROM properties
     ORDER BY status ASC, title ASC`,
  );

  return { summaryRows, properties };
}

async function getGlobalReport() {
  const [summaryRows] = await pool.execute(
    `SELECT
       (SELECT COUNT(*) FROM properties) AS total_properties,
       (SELECT COUNT(*) FROM properties WHERE status = 'available') AS available_properties,
       (SELECT COUNT(*) FROM properties WHERE status = 'sold') AS sold_properties,
       (SELECT COUNT(*) FROM users WHERE role = 'pembeli') AS total_buyers,
       (SELECT COUNT(*) FROM users WHERE role = 'staf') AS total_staff,
       (SELECT COUNT(*) FROM property_purchases) AS total_transactions,
       (SELECT COUNT(*) FROM property_purchases WHERE status = 'confirmed') AS confirmed_transactions,
       COALESCE((
         SELECT SUM(p.price)
         FROM property_purchases pp
         INNER JOIN properties p ON p.id = pp.property_id
         WHERE pp.status = 'confirmed'
       ), 0) AS total_revenue`,
  );

  return summaryRows[0];
}

async function getTransactions({ status } = {}) {
  return purchaseService.findAllPurchases({ status });
}

module.exports = {
  getSalesReport,
  getAvailabilityReport,
  getGlobalReport,
  getTransactions,
};
