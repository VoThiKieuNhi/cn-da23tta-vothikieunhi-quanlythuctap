import AppShell from './AppShell'
import PortalSearch from '../components/PortalSearch'
import AdminNotificationBell from '../components/AdminNotificationBell'
import { adminNav } from '../config/navigation'

export default function AdminLayout() {
  let user = {}
  try { user = JSON.parse(localStorage.getItem('currentUser') || '{}') || {} } catch { /* đã được ProtectedRoute xác thực */ }
  const links = adminNav.menu.flatMap(group => group.items).map(({ to, label }) => ({ to, label }))
  const name = user.hoTen || user.email || 'Quản trị viên'
  return <AppShell config={adminNav} loginPath="/admin/login" outletContext={undefined}
    user={{ name, sub: 'Quản trị hệ thống', initial: (user.hoTen || user.email || 'A').trim()[0]?.toUpperCase() || 'A' }}
    accountRows={[['Email', user.email], ['Vai trò', 'Quản trị viên']]}
    search={<PortalSearch placeholder="Tìm chức năng…" links={links} />} headerTools={<AdminNotificationBell />} />
}
