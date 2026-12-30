require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const { Client } = require('pg');
const { spawnSync } = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');

async function main() {
  const host = process.env.DB_HOST || '127.0.0.1';
  const parent = process.env.DB_NAME;
  if (!['127.0.0.1', 'localhost', '::1'].includes(host) || parent !== 'quan_ly_thuc_tap' || process.env.DATABASE_URL) {
    throw new Error('Refusing to create a test database unless the configured parent is local quan_ly_thuc_tap.');
  }
  const name = `htql_qa_${Date.now()}`;
  const client = new Client({ host, port: Number(process.env.DB_PORT || 5432), user: process.env.DB_USER, password: process.env.DB_PASSWORD, database: 'postgres' });
  let created = false;
  try {
    await client.connect();
    await client.query(`CREATE DATABASE ${name} WITH TEMPLATE template0 ENCODING 'UTF8'`);
    created = true;
  } finally {
    await client.end();
  }
  let code = 1;
  try {
    const schemaClient = new Client({ host, port: Number(process.env.DB_PORT || 5432), user: process.env.DB_USER, password: process.env.DB_PASSWORD, database: name });
    await schemaClient.connect();
    const schema = fs.readFileSync(path.join(__dirname, '../schema.cloud.sql'), 'utf8').replace(/^\\(?:un)?restrict\s+.*$/gm, '');
    await schemaClient.query(schema);
    await schemaClient.end();
    const env = { ...process.env, DB_NAME: name, DATABASE_URL: '', TEST_NOTIFICATION_DB: '1', TEST_DOCUMENT_DB: '1' };
    const result = spawnSync(process.execPath, ['--test', 'tests/adminNotifications.integration.test.js', 'tests/documentWorkflow.integration.test.js'], { cwd: path.join(__dirname, '..'), env, stdio: 'inherit', windowsHide: true });
    code = result.status ?? 1;
  } finally {
    if (created) {
      const cleanup = new Client({ host, port: Number(process.env.DB_PORT || 5432), user: process.env.DB_USER, password: process.env.DB_PASSWORD, database: 'postgres' });
      await cleanup.connect();
      await cleanup.query(`DROP DATABASE ${name} WITH (FORCE)`);
      await cleanup.end();
    }
  }
  if (code !== 0) process.exitCode = code;
  else console.log(JSON.stringify({ isolatedDatabase: name, databaseDroppedAfterTest: true, integrationsPassed: true }));
}

main().catch(error => { console.error('ISOLATED_PG_TEST_FAILED:', error.code || error.message); process.exitCode = 1; });
