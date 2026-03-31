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
    multipleStatements: true,
  });
}

async function ensureMigrationTable(connection) {
  await connection.query(`
    CREATE TABLE IF NOT EXISTS schema_migrations (
      id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
      filename VARCHAR(255) NOT NULL,
      applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (id),
      UNIQUE KEY schema_migrations_filename_unique (filename)
    )
  `);
}

async function getMigrationFiles() {
  const migrationsDir = path.join(__dirname, '..', '..', 'migrations');
  const files = await fs.readdir(migrationsDir);
  return files.filter((file) => file.endsWith('.sql')).sort();
}

async function getAppliedMigrations(connection) {
  const [rows] = await connection.query('SELECT filename FROM schema_migrations ORDER BY filename ASC');
  return new Set(rows.map((row) => row.filename));
}

async function applyMigration(connection, file) {
  const filePath = path.join(__dirname, '..', '..', 'migrations', file);
  const sql = await fs.readFile(filePath, 'utf8');
  await connection.query(sql);
  await connection.query('INSERT INTO schema_migrations (filename) VALUES (?)', [file]);
  console.log(`Applied migration: ${file}`);
}

async function migrate() {
  const connection = await getConnection();

  try {
    await ensureMigrationTable(connection);
    const files = await getMigrationFiles();
    const applied = await getAppliedMigrations(connection);

    for (const file of files) {
      if (applied.has(file)) {
        console.log(`Skipped migration: ${file}`);
        continue;
      }

      await applyMigration(connection, file);
    }

    console.log('Migration completed');
  } finally {
    await connection.end();
  }
}

migrate().catch((error) => {
  console.error('Migration failed:', error.message);
  process.exit(1);
});
