require('dotenv').config();
const fs = require('fs/promises');
const path = require('path');
const mysql = require('mysql2/promise');

async function getConnection() {
  return mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'puimey_auth',
  });
}

async function getMigrationFiles() {
  const migrationsDir = path.join(__dirname, '..', '..', 'migrations');
  const files = await fs.readdir(migrationsDir);
  return files.filter((file) => file.endsWith('.sql')).sort();
}

async function getAppliedFiles(connection) {
  await connection.query(`
    CREATE TABLE IF NOT EXISTS schema_migrations (
      id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
      filename VARCHAR(255) NOT NULL,
      applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (id),
      UNIQUE KEY schema_migrations_filename_unique (filename)
    )
  `);

  const [rows] = await connection.query('SELECT filename, applied_at FROM schema_migrations ORDER BY filename ASC');
  return rows;
}

async function showStatus() {
  const connection = await getConnection();

  try {
    const files = await getMigrationFiles();
    const appliedRows = await getAppliedFiles(connection);
    const appliedMap = new Map(appliedRows.map((row) => [row.filename, row.applied_at]));

    for (const file of files) {
      const appliedAt = appliedMap.get(file);
      console.log(`${appliedAt ? 'APPLIED' : 'PENDING'} ${file}${appliedAt ? ` (${appliedAt})` : ''}`);
    }
  } finally {
    await connection.end();
  }
}

showStatus().catch((error) => {
  console.error('Failed to read migration status:', error.message);
  process.exit(1);
});
