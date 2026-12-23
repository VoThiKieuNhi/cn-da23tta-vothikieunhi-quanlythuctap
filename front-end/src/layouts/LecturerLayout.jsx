import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import AppShell from './AppShell'
import NotificationMenu from '../components/NotificationMenu'
import { Icon } from '../components/ui'
import { lecturerNav } from '../config/navigation'

function LecturerSearch() {
  const [value, setValue] = useState(''), navigate = useNavigate()
  return <form className="shell-search" role="search" onSubmit={e => { e.preventDefault(); navigate(`/lecturer/students?search=${encodeURIComponent(value.trim())}`) }}>
    <Icon name="search" size={17} /><input type="search" aria-label="Tìm sinh viên, nhấn Enter để tìm" placeholder="Tìm sinh viên…" value={value} maxLength={200} onChange={e => setValue(e.target.value)} />
  </form>
}

export default function LecturerLayout() {
  let user = {}
  try { user = JSON.parse(localStorage.getItem('currentUser') || '{}') || {} } catch { /* ProtectedRoute đã xác thực phiên */ }
  return <AppShell config={lecturerNav} loginPath="/login"
    user={{ name: user.hoTen || user.email || 'Giảng viên', sub: 'Giảng viên hướng dẫn', initial: (user.hoTen || user.email || 'G').trim()[0]?.toUpperCase() || 'G' }}
    accountRows={[['Email', user.email], ['Vai trò', 'Giảng viên hướng dẫn']]}
    search={<LecturerSearch />}
    headerTools={<NotificationMenu title="Thông báo giảng viên" />} />
}
