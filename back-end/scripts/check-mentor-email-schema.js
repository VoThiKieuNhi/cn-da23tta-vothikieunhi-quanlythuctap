require('dotenv').config();
const pool = require('../src/config/database');

async function main() {
  const { rows } = await pool.query(`
    SELECT c.relname AS table_name, co.conname AS constraint_name,
      co.contype AS constraint_type, pg_get_constraintdef(co.oid) AS definition
    FROM pg_constraint co
    JOIN pg_class c ON c.oid=co.conrelid
    WHERE c.relname = ANY($1::text[])
    ORDER BY c.relname,co.conname
  `, [['nguoi_dung', 'can_bo_huong_dan']]);
  const indexes = await pool.query(`
    SELECT tablename,indexname,indexdef FROM pg_indexes
    WHERE tablename = ANY($1::text[])
    ORDER BY tablename,indexname
  `, [['nguoi_dung', 'can_bo_huong_dan']]);
  const duplicates = await pool.query(`
    SELECT count(*)::int AS account_count
    FROM nguoi_dung GROUP BY lower(email) HAVING count(*)>1
    ORDER BY count(*) DESC
  `);
  const roleEmailViolations = await pool.query(`
    SELECT count(*)::int AS violation_count FROM nguoi_dung
    WHERE (vai_tro='SINH_VIEN' AND lower(email) NOT LIKE '%@st.tvu.edu.vn')
      OR (vai_tro IN ('ADMIN','GIANG_VIEN') AND lower(email) NOT LIKE '%@tvu.edu.vn')
  `);
  console.log(JSON.stringify({ constraints: rows, indexes: indexes.rows, caseInsensitiveDuplicateEmails: duplicates.rows, roleEmailViolations: roleEmailViolations.rows }, null, 2));
}

main().catch(error => {
  console.error('Không thể kiểm tra schema PostgreSQL:', error.code || 'DB_ERROR');
  process.exitCode = 1;
}).finally(() => pool.end());
