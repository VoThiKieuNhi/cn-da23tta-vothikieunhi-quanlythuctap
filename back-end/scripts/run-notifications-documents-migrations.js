require('dotenv').config();
const fs = require('node:fs/promises');
const path = require('node:path');
const pool = require('../src/config/database');

async function main() {
  try {
    for (const name of ['014_user_notifications.sql', '015_document_catalog_demo.sql']) {
      const sql = await fs.readFile(path.join(__dirname, '../migrations', name), 'utf8');
      await pool.query(sql);
      console.log(`${name}: applied`);
    }
  } catch (error) {
    console.error('Migration failed:', error.code || 'MIGRATION_FAILED');
    process.exitCode = 1;
  } finally { await pool.end(); }
}

main();
