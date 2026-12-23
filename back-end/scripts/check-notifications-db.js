require('dotenv').config();
const pool = require('../src/config/database');
const service = require('../src/services/notificationService');
const { randomUUID } = require('node:crypto');

(async () => {
  try {
    for (const role of ['SINH_VIEN', 'GIANG_VIEN', 'MENTOR', 'ADMIN']) {
      const { rows } = await pool.query("SELECT id FROM nguoi_dung WHERE vai_tro=$1 AND dang_hoat_dong=true ORDER BY id LIMIT 1", [role]);
      if (!rows.length) { console.log(`${role}: no active account to exercise`); continue; }
      const result = await service.list(rows[0].id, role);
      console.log(`${role}: OK (${result.items.length} notices; ${result.unreadCount} unread)`);
    }

    const admin = await pool.query("SELECT id FROM nguoi_dung WHERE vai_tro='ADMIN' AND dang_hoat_dong=true ORDER BY id LIMIT 1");
    const other = await pool.query("SELECT id FROM nguoi_dung WHERE id<>$1 AND dang_hoat_dong=true ORDER BY id LIMIT 1", [admin.rows[0]?.id || 0]);
    if (admin.rowCount && other.rowCount) {
      const key = `SMOKE_${randomUUID()}`;
      const inserted = await pool.query(`INSERT INTO thong_bao_nguoi_dung(nguoi_dung_id,loai,khoa_su_kien,tieu_de,noi_dung)
        VALUES($1,'SMOKE',$2,'Notification check','Temporary database smoke test') RETURNING id`, [admin.rows[0].id, key]);
      const id = inserted.rows[0].id;
      try {
        let denied = false;
        try { await service.markRead(other.rows[0].id, 'SINH_VIEN', id); } catch (error) { denied = error.status === 404; }
        if (!denied) throw new Error('cross-account read was not rejected');
        let current = await service.markRead(admin.rows[0].id, 'ADMIN', id);
        if (!current.items.some(item => String(item.id) === String(id) && item.isRead)) throw new Error('read receipt was not retained');
        current = await service.markAllRead(admin.rows[0].id, 'ADMIN');
        if (current.unreadCount !== 0) throw new Error('mark-all did not clear the unread count');
        console.log('per-account read, mark-all, persistence, and ownership: OK');
      } finally { await pool.query('DELETE FROM thong_bao_nguoi_dung WHERE id=$1 AND nguoi_dung_id=$2', [id, admin.rows[0].id]); }
    } else console.log('notification ownership smoke test: SKIP (needs two active accounts)');
  } catch (error) {
    console.error('Notification DB check failed:', error.code || 'CHECK_FAILED', error.message);
    process.exitCode = 1;
  } finally { await pool.end(); }
})();
