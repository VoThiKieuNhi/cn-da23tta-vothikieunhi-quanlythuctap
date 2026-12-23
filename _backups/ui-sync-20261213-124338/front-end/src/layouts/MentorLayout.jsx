import { Link, NavLink, Outlet, useNavigate } from 'react-router-dom'
import TvuLogo from '../components/TvuLogo'
import { clearSession } from '../services/api'
import '../assets/css/admin.css'
import '../assets/css/student-portal.css'
const menu = [['students', 'Sinh viên được giao', 'people'], ['evaluation', 'Đánh giá Mentor', 'clipboard-check']]
export default function MentorLayout() {
  const navigate = useNavigate()
  let user = {}
  try { user = JSON.parse(localStorage.getItem('currentUser') || '{}') } catch { /* session validated by protected route */ }
  function logout() { clearSession(); navigate('/login', { replace: true }) }
  return <div className="admin-app tvu-admin-portal"><aside className="admin-sidebar"><Link className="admin-brand" to="/mentor/students"><TvuLogo size={58}/><div><strong>ĐẠI HỌC TRÀ VINH</strong><span>Hệ thống quản lý thực tập</span></div></Link><div className="admin-nav-caption">KHÔNG GIAN DOANH NGHIỆP</div><nav aria-label="Menu Mentor">{menu.map(([path,label,icon])=><NavLink key={path} to={`/mentor/${path}`}><i className={`bi bi-${icon}`} aria-hidden="true"/><span>{label}</span></NavLink>)}</nav></aside><div className="admin-main"><header className="admin-topbar"><div><strong>Không gian cán bộ hướng dẫn</strong></div><div className="admin-topbar-right"><span className="admin-user-label"><strong>{user.email || 'Mentor'}</strong><small>Cán bộ hướng dẫn doanh nghiệp</small></span><button className="btn btn-outline-secondary btn-sm" onClick={logout}>Đăng xuất</button></div></header><main className="admin-content"><Outlet/></main></div></div>
}
