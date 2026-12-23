import AppShell from './AppShell'
import NotificationMenu from '../components/NotificationMenu'
import { mentorNav } from '../config/navigation'

export default function MentorLayout() {
  let user = {}
  try { user = JSON.parse(localStorage.getItem('currentUser') || '{}') || {} } catch { /* ProtectedRoute đã xác thực phiên */ }
  return <AppShell config={mentorNav} loginPath="/login" allowPasswordChange
    user={{ name: user.hoTen || user.email || 'Cán bộ hướng dẫn', sub: 'Cán bộ hướng dẫn doanh nghiệp', initial: (user.hoTen || user.email || 'M').trim()[0]?.toUpperCase() || 'M' }}
    accountRows={[['Email', user.email], ['Vai trò', 'Cán bộ hướng dẫn doanh nghiệp']]}
    headerTools={<NotificationMenu title="Thông báo doanh nghiệp" />} />
}
