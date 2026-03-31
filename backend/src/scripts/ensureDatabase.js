require('dotenv').config();
const mysql = require('mysql2/promise');

async function ensureDatabase() {
  const connection = await mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
  });

  const databaseName = process.env.DB_NAME || 'puimey_auth';
  await connection.query(`CREATE DATABASE IF NOT EXISTS \`${databaseName}\``);
  await connection.end();

  console.log(`Database ready: ${databaseName}`);
}

ensureDatabase().catch((error) => {
  console.error('Failed to ensure database:', error.message);
  process.exit(1);
});
