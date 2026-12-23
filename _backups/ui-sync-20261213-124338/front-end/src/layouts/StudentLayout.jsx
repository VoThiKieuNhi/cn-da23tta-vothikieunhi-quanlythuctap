import { useEffect, useRef, useState } from 'react'
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom'
import TvuLogo from '../components/TvuLogo'
import '../assets/css/student-dashboard-shell-v2.css'
import { clearSession } from '../services/api'
import { getStudentWorkspace } from '../services/studentWorkspaceService'
import { getCompanies } from '../services/studentInternshipService'
import '../assets/css/admin.css'
import '../assets/css/student-admin.css'
import '../assets/css/student-workspace.css'
import WorkspaceNotices from '../components/WorkspaceNotices'
import { workspaceNotices } from '../utils/workspaceNotices'
import '../assets/css/student-portal.css'
import '../assets/css/student-design.css'
const menu = [['dashboard', 'Trang chủ', 'grid-1x2'], ['internship-registration', 'Đăng ký thực tập', 'clipboard-check'], ['progress', 'Tiến độ thực tập', 'graph-up'], ['reports', 'Báo cáo thực tập', 'file-earmark-text'], ['documents', 'Thủ tục & biểu mẫu', 'folder2-open'], ['evaluation', 'Kết quả đánh giá', 'award'], ['profile', 'Hồ sơ cá nhân', 'person-circle']]
export default function StudentLayout() {
  const [sidebar, setSidebar] = useState(false), [state, setState] = useState({ loading: true }), [revision, setRevision] = useState(0)
  const [search, setSearch] = useState(''), [results, setResults] = useState({ data: [] }), [accountInfo, setAccountInfo] = useState(false)
  const location = useLocation(), navigate = useNavigate(), account = useRef(null), notifications = useRef(null)
  const ui = names => names.replace(/\b(admin|sw|portal)-/g, 'vp-$1-')
  const student = state.data?.student
  const notices = workspaceNotices(state.data)
  useEffect(() => { const c = new AbortController(); getStudentWorkspace(c.signal).then(data => { if (!c.signal.aborted) setState({ data }) }).catch(err => { if (!c.signal.aborted) setState({ error: err.response?.data?.message || 'Không thể tải thông tin sinh viên.' }) }); return () => c.abort() }, [location.pathname, revision])
  useEffect(() => { const close = e => { if (e.key === 'Escape') { setSidebar(false); setSearch(''); if (account.current) account.current.open = false; if (notifications.current) notifications.current.open = false } }; window.addEventListener('keydown', close); return () => window.removeEventListener('keydown', close) }, [])
  useEffect(() => { if (!search.trim()) return; const c = new AbortController(); const timer = setTimeout(() => { getCompanies(search.trim(), c.signal).then(data => { if (!c.signal.aborted) setResults({ data }) }).catch(() => { if (!c.signal.aborted) setResults({ error: true }) }) }, 250); return () => { clearTimeout(timer); c.abort() } }, [search])
  function refresh() { setState({ loading: true }); setRevision(v => v + 1) }
  function leaveSearch() { setSearch(''); setSidebar(false) }
  const navResults = menu.filter(([, label]) => label.toLocaleLowerCase('vi').includes(search.trim().toLocaleLowerCase('vi')))
  return <div className={`tvu-student-portal ${sidebar ? 'sw-mobile-open' : ''}`}>
    {sidebar && <button className={ui("sw-overlay")} aria-label="Đóng menu" onClick={() => setSidebar(false)} />}
    <aside id="student-sidebar" className={ui("admin-sidebar sw-sidebar")}><Link className={ui("admin-brand")} to="/student/dashboard"><TvuLogo size={60} /><div><strong>ĐẠI HỌC TRÀ VINH</strong><span>Hệ thống quản lý thực tập</span></div></Link><div className={ui("admin-nav-caption")}>KHÔNG GIAN SINH VIÊN</div><nav aria-label="Menu sinh viên">{menu.map(([path, label, icon]) => <NavLink key={path} to={`/student/${path}`} title={label} onClick={leaveSearch}><i className={`bi bi-${icon}`} aria-hidden="true" /><span>{label}</span></NavLink>)}</nav><div className={ui("sw-sidebar-note")}><span className={ui("sw-stat-icon blue")}><i className="bi bi-mortarboard" /></span><strong>Đồng hành cùng bạn</strong><p>Theo dõi hành trình thực tập và cập nhật thông tin tại đây.</p></div></aside>
    <div className={ui("admin-main sw-main")}><header className={ui("admin-topbar sw-topbar")}><button className={ui("admin-icon-button sw-menu-toggle")} onClick={() => setSidebar(!sidebar)} aria-label="Đóng hoặc mở menu" aria-expanded={sidebar} aria-controls="student-sidebar"><i className="bi bi-list" /></button>
      <div className={ui("sw-search")}><i className="bi bi-search" /><input aria-label="Tìm kiếm thông tin, doanh nghiệp, tài liệu hướng dẫn" placeholder="Tìm kiếm..." value={search} maxLength={200} onChange={e => { setSearch(e.target.value); setResults({ loading: true }) }} />{search.trim() && <div className={ui("sw-search-results")}><strong>Điều hướng</strong>{navResults.map(([path, label]) => <Link key={path} to={`/student/${path}`} onClick={leaveSearch}>{label}<i className="bi bi-arrow-up-right" /></Link>)}{!navResults.length && <p>Không có trang phù hợp.</p>}<strong>Doanh nghiệp</strong>{results.loading ? <p>Đang tìm...</p> : results.error ? <p>Không thể tìm kiếm doanh nghiệp.</p> : results.data?.length ? results.data.slice(0, 8).map(company => <Link to="/student/internship-registration" key={company.id} onClick={leaveSearch}><span>{company.tenDoanhNghiep}<small>{company.diaChi}</small></span><i className="bi bi-arrow-up-right" /></Link>) : <p>Không tìm thấy doanh nghiệp.</p>}<p>Tài liệu hướng dẫn: chưa có dữ liệu.</p></div>}</div>
      <div className={ui("admin-topbar-right")}><details className={ui("sw-notifications")} ref={notifications}><summary aria-label="Thông báo" title="Thông báo"><i className="bi bi-bell" />{!!notices.length && <span className={ui("portal-notification-count")}>{notices.length}</span>}</summary><div className={ui("admin-dropdown")}><strong>Thông báo mới nhất</strong><WorkspaceNotices data={state.data} /></div></details><details className={ui("admin-account")} ref={account}><summary><span className={ui("admin-avatar")}>{student?.hoTen?.trim().split(/\s+/).at(-1)?.[0] || <i className="bi bi-person" />}</span><span className={ui("admin-user-label")}><strong>{student?.hoTen || (state.loading ? 'Đang tải...' : 'Sinh viên')}</strong><small>{student?.maSinhVien || 'Chưa có dữ liệu'}</small></span><i className="bi bi-chevron-down" /></summary><div className={ui("admin-dropdown")}><button onClick={() => { setAccountInfo(!accountInfo); account.current.open = false }}><i className="bi bi-person-circle" />Thông tin sinh viên</button><button onClick={() => { clearSession(); navigate('/login', { replace: true }) }}><i className="bi bi-box-arrow-right" />Đăng xuất</button></div></details></div>
    </header><main className={ui("admin-content sw-content")}>{accountInfo && <section className={ui("admin-panel admin-account-info")}><div><h2>Thông tin sinh viên</h2><p>{student ? `${student.hoTen} · ${student.maSinhVien} · ${student.lop || 'Chưa cập nhật lớp'}` : 'Chưa có dữ liệu'}</p></div><button className={ui("admin-icon-button")} aria-label="Đóng thông tin" onClick={() => setAccountInfo(false)}><i className="bi bi-x-lg" /></button></section>}<Outlet context={{ state, refresh }} /></main></div>
  </div>
}
