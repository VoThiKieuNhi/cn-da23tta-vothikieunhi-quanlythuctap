require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const pool = require('../src/config/database');

const SAMPLE_NOTE = 'Dữ liệu mẫu phục vụ kiểm thử chức năng quên mật khẩu.';
const plan = [
  ['SINH_VIEN', 'pending', 0.5],
  ['SINH_VIEN', 'pending', 1],
  ['SINH_VIEN', 'pending', 2],
  ['GIANG_VIEN', 'pending', 3],
  ['GIANG_VIEN', 'pending', 4],
  ['MENTOR', 'pending', 5],
  ['SINH_VIEN', 'resolved', 7],
  ['GIANG_VIEN', 'resolved', 9],
  ['MENTOR', 'resolved', 11],
  ['SINH_VIEN', 'rejected', 13],
];

async function verifyAdminViews(adminId) {
  const passwordResetController = require('../src/controllers/passwordResetController');
  const notifications = require('../src/services/adminNotificationService');
  let responseBody;
  let responseStatus = 200;
  const response = {
    status(status) { responseStatus = status; return this; },
    json(body) { responseBody = body; return this; },
  };
  await passwordResetController.list({ query: { page: '1', limit: '20', status: 'pending' } }, response);
  const noticeData = await notifications.list(adminId);
  const passwordResetNotices = noticeData.items.filter(item => item.type === 'PASSWORD_RESET_REQUEST');
  const roleCounts = responseBody?.data?.reduce((counts, row) => {
    counts[row.vaiTro] = (counts[row.vaiTro] || 0) + 1;
    return counts;
  }, {}) || {};
  if (responseStatus !== 200 || responseBody?.pendingCount !== 6 || responseBody?.total !== 6
    || responseBody?.data?.length !== 6 || noticeData.pendingPasswordResetCount !== 6
    || passwordResetNotices.length !== 6 || passwordResetNotices.some(item => item.isRead)) {
    throw new Error('Admin request-list API or notification-service verification failed.');
  }
  return {
    passwordResetListApi: { status: responseStatus, totalPending: responseBody.total, pendingBadgeCount: responseBody.pendingCount, roles: roleCounts },
    adminNotifications: { pendingPasswordResetCount: noticeData.pendingPasswordResetCount, pendingItems: passwordResetNotices.length, unread: passwordResetNotices.filter(item => !item.isRead).length },
  };
}

function isLocalDatabase() {
  if (process.env.DATABASE_URL) {
    try {
      const hostname = new URL(process.env.DATABASE_URL).hostname.replace(/^\[|\]$/g, '').toLowerCase();
      return ['localhost', '127.0.0.1', '::1'].includes(hostname);
    } catch { return false; }
  }
  return ['localhost', '127.0.0.1', '::1'].includes(String(process.env.DB_HOST || '').replace(/^\[|\]$/g, '').toLowerCase());
}

async function chooseAccounts(client) {
  const { rows } = await client.query(`
    WITH eligible AS (
      SELECT nd.id AS user_id, nd.email, nd.vai_tro,
        COALESCE(sv.ho_ten, gv.ho_ten, cb.ho_ten, nd.email) AS ho_ten,
        ROW_NUMBER() OVER (PARTITION BY nd.vai_tro ORDER BY nd.id) AS role_row
      FROM nguoi_dung nd
      LEFT JOIN sinh_vien sv ON sv.nguoi_dung_id=nd.id
      LEFT JOIN giang_vien gv ON gv.nguoi_dung_id=nd.id
      LEFT JOIN can_bo_huong_dan cb ON cb.nguoi_dung_id=nd.id
      WHERE nd.dang_hoat_dong=true
        AND nd.vai_tro IN ('SINH_VIEN','GIANG_VIEN','MENTOR')
        AND NOT EXISTS (SELECT 1 FROM password_reset_requests pr WHERE pr.user_id=nd.id)
        AND (
          (nd.vai_tro='SINH_VIEN' AND sv.id IS NOT NULL)
          OR (nd.vai_tro='GIANG_VIEN' AND gv.id IS NOT NULL)
          OR (nd.vai_tro='MENTOR' AND cb.id IS NOT NULL AND cb.dang_hoat_dong=true
              AND EXISTS (SELECT 1 FROM doanh_nghiep dn WHERE dn.id=cb.doanh_nghiep_id AND dn.dang_hoat_dong=true))
        )
    )
    SELECT user_id AS "userId", email, vai_tro AS "vaiTro", ho_ten AS "hoTen"
    FROM eligible WHERE role_row <= 5 ORDER BY vai_tro, role_row`);
  const byRole = Object.fromEntries(['SINH_VIEN', 'GIANG_VIEN', 'MENTOR'].map(role => [role, rows.filter(row => row.vaiTro === role)]));
  const required = { SINH_VIEN: 5, GIANG_VIEN: 3, MENTOR: 2 };
  const missing = Object.entries(required).filter(([role, count]) => byRole[role].length < count);
  if (missing.length) throw new Error(`Not enough eligible accounts without previous requests: ${missing.map(([role, count]) => `${role} requires ${count}`).join(', ')}`);

  const next = { SINH_VIEN: 0, GIANG_VIEN: 0, MENTOR: 0 };
  return plan.map(([role, status, ageDays]) => ({ ...byRole[role][next[role]++], status, ageDays }));
}

async function main() {
  if (!isLocalDatabase()) throw new Error('Refusing to write: database host is not localhost/loopback.');
  const client = await pool.connect();
  try {
    const identity = (await client.query(`SELECT current_database() AS database,
      current_setting('server_encoding') AS encoding, inet_server_addr()::text AS address`)).rows[0];
    if (identity.encoding !== 'UTF8') throw new Error('Refusing to write: database encoding is not UTF-8.');
    const existingSampleCount = Number((await client.query(
      'SELECT COUNT(*)::int AS count FROM password_reset_requests WHERE ghi_chu=$1', [SAMPLE_NOTE],
    )).rows[0]?.count || 0);
    if (existingSampleCount === 10) {
      if (process.argv.includes('--verify')) {
        const admin = (await client.query(`SELECT id FROM nguoi_dung
          WHERE vai_tro='ADMIN' AND dang_hoat_dong=true ORDER BY id LIMIT 1`)).rows[0];
        if (!admin) throw new Error('No active admin account is available for notification verification.');
        console.log(JSON.stringify({ database: identity.database, mode: 'verified', sampleRequests: 10, ...(await verifyAdminViews(admin.id)) }, null, 2));
      } else {
        console.log(JSON.stringify({ database: identity.database, mode: 'already-applied', sampleRequests: 10 }, null, 2));
      }
      return;
    }
    if (existingSampleCount !== 0) throw new Error('A partial set of tagged sample requests already exists; refusing to add duplicates.');
    const admin = (await client.query(`SELECT id FROM nguoi_dung
      WHERE vai_tro='ADMIN' AND dang_hoat_dong=true ORDER BY id LIMIT 1`)).rows[0];
    if (!admin) throw new Error('No active admin account is available for resolved/rejected sample records.');
    const accounts = await chooseAccounts(client);

    if (!process.argv.includes('--apply')) {
      console.log(JSON.stringify({ database: identity.database, mode: 'preview', planned: accounts.map(({ userId, email, vaiTro, hoTen, status, ageDays }) => ({ userId, email, vaiTro, hoTen, status, daysAgo: ageDays })), hint: 'Run with --apply to insert these ten sample requests.' }, null, 2));
      return;
    }

    await client.query('BEGIN');
    const inserted = [];
    for (const account of accounts) {
      const result = await client.query(`INSERT INTO password_reset_requests
        (user_id, email, vai_tro, trang_thai, ngay_yeu_cau, ngay_xu_ly, admin_id, ghi_chu)
        VALUES ($1,$2,$3,$4::text,NOW()-($5::numeric::text || ' days')::interval,
          CASE WHEN $4::text='pending' THEN NULL ELSE NOW()-(($5::numeric - 1)::text || ' days')::interval END,
          CASE WHEN $4::text='pending' THEN NULL ELSE $6::bigint END,$7)
        RETURNING id, user_id AS "userId", email, vai_tro AS "vaiTro", trang_thai AS "trangThai", ngay_yeu_cau AS "ngayYeuCau"`,
      [account.userId, account.email, account.vaiTro, account.status, account.ageDays, admin.id, SAMPLE_NOTE]);
      inserted.push(result.rows[0]);
    }
    const counts = (await client.query(`SELECT trang_thai, COUNT(*)::int AS count
      FROM password_reset_requests GROUP BY trang_thai ORDER BY trang_thai`)).rows;
    const sampleCounts = (await client.query(`SELECT trang_thai, COUNT(*)::int AS count
      FROM password_reset_requests WHERE ghi_chu=$1 GROUP BY trang_thai ORDER BY trang_thai`, [SAMPLE_NOTE])).rows;
    if (inserted.length !== 10 || sampleCounts.reduce((sum, row) => sum + row.count, 0) !== 10
      || Number(sampleCounts.find(row => row.trang_thai === 'pending')?.count || 0) !== 6
      || Number(sampleCounts.find(row => row.trang_thai === 'resolved')?.count || 0) !== 3
      || Number(sampleCounts.find(row => row.trang_thai === 'rejected')?.count || 0) !== 1) {
      throw new Error('Inserted sample request counts do not match the requested distribution.');
    }
    await client.query('COMMIT');
    const viewChecks = await verifyAdminViews(admin.id);
    console.log(JSON.stringify({ database: identity.database, mode: 'applied-and-verified', sampleCounts, totalCounts: counts, ...viewChecks, inserted: inserted.map(row => ({ id: row.id, userId: row.userId, email: row.email, vaiTro: row.vaiTro, trangThai: row.trangThai, ngayYeuCau: row.ngayYeuCau })) }, null, 2));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    client.release();
    await pool.end();
  }
}

main().catch(error => {
  console.error(`PASSWORD_RESET_SAMPLE_SEED_FAILED: ${error.message}`);
  process.exitCode = 1;
});
