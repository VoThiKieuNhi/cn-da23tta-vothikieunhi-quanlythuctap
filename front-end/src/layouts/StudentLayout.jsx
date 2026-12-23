import { useEffect, useState } from 'react'
import { Link, useLocation } from 'react-router-dom'
import AppShell from './AppShell'
import NotificationMenu from '../components/NotificationMenu'
import { Icon } from '../components/ui'
import { getStudentWorkspace } from '../services/studentWorkspaceService'
import { getCompanies } from '../services/studentInternshipService'
import { studentNav } from '../config/navigation'

const navItems = studentNav.menu.flatMap(group => group.items)

function StudentSearch() {
  const [search, setSearch] = useState(''), [results, setResults] = useState({ data: [] })
  useEffect(() => {
    if (!search.trim()) return
    const c = new AbortController()
    const timer = setTimeout(() => { getCompanies(search.trim(), c.signal).then(data => { if (!c.signal.aborted) setResults({ data }) }).catch(() => { if (!c.signal.aborted) setResults({ error: true }) }) }, 250)
    return () => { clearTimeout(timer); c.abort() }
  }, [search])
  const navResults = navItems.filter(({ label }) => label.toLocaleLowerCase('vi').includes(search.trim().toLocaleLowerCase('vi')))
  const done = () => setSearch('')
  return <div className="shell-search"><Icon name="search" size={17} />
    <input type="search" aria-label="Tìm kiếm chức năng và doanh nghiệp" placeholder="Tìm chức năng, doanh nghiệp…" value={search} maxLength={200}
      onChange={e => { setSearch(e.target.value); setResults({ loading: true }) }} onKeyDown={e => { if (e.key === 'Escape') done() }} />
    {search.trim() && <div className="shell-search-results">
      <strong>Điều hướng</strong>
      {navResults.map(({ to, label }) => <Link key={to} to={to} onClick={done}>{label}<Icon name="arrow-up-right" size={14} /></Link>)}
      {!navResults.length && <p>Không có trang phù hợp.</p>}
      <strong>Doanh nghiệp</strong>
      {results.loading ? <p>Đang tìm…</p> : results.error ? <p>Không thể tìm kiếm doanh nghiệp.</p> : results.data?.length
        ? results.data.slice(0, 8).map(company => <Link to="/student/internship-registration" key={company.id} onClick={done}><span>{company.tenDoanhNghiep}<small>{company.diaChi}</small></span><Icon name="arrow-up-right" size={14} /></Link>)
        : <p>Không tìm thấy doanh nghiệp.</p>}
    </div>}
  </div>
}

export default function StudentLayout() {
  const [state, setState] = useState({ loading: true }), [revision, setRevision] = useState(0)
  const location = useLocation()
  const student = state.data?.student
  useEffect(() => {
    const c = new AbortController()
    getStudentWorkspace(c.signal).then(data => { if (!c.signal.aborted) setState({ data }) }).catch(err => { if (!c.signal.aborted) setState({ error: err.response?.data?.message || 'Không thể tải thông tin sinh viên.' }) })
    return () => c.abort()
  }, [location.pathname, revision])
  function refresh() { setState({ loading: true }); setRevision(v => v + 1) }
  const lastName = student?.hoTen?.trim().split(/\s+/).at(-1)?.[0]
  return <AppShell config={studentNav} loginPath="/login" outletContext={{ state, refresh }}
    user={{ name: student?.hoTen || (state.loading ? 'Đang tải…' : 'Sinh viên'), sub: student?.maSinhVien || 'Sinh viên', initial: lastName?.toUpperCase() || 'S' }}
    accountTitle="Thông tin sinh viên"
    accountRows={student ? [['Họ và tên', student.hoTen], ['MSSV', student.maSinhVien], ['Lớp', student.lop || 'Chưa cập nhật'], ['Ngành', student.nganh]] : [['Trạng thái', 'Chưa có dữ liệu']]}
    search={<StudentSearch />}
    headerTools={<NotificationMenu title="Thông báo mới nhất" />} />
}
