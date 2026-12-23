import { useEffect, useMemo, useRef, useState } from 'react'
import { Link, NavLink, Outlet, matchPath, useLocation, useNavigate } from 'react-router-dom'
import TvuLogo from '../components/TvuLogo'
import { Icon, Modal, Button } from '../components/ui'
import ChangePasswordDialog from '../components/ChangePasswordDialog'
import { useToast } from '../components/ui/Toast'
import { clearSession } from '../services/api'
import '../styles/shell.css'

const COLLAPSE_KEY = 'tvu.sidebar.collapsed'
const readCollapsed = () => { try { return localStorage.getItem(COLLAPSE_KEY) === '1' } catch { return false } }
const isMobile = () => window.matchMedia('(max-width: 991.98px)').matches

function UserMenu({ user, onLogout, onInfo, infoLabel }) {
  const [open, setOpen] = useState(false), root = useRef(null)
  useEffect(() => {
    if (!open) return
    const outside = e => { if (!root.current?.contains(e.target)) setOpen(false) }
    const esc = e => { if (e.key === 'Escape') setOpen(false) }
    document.addEventListener('pointerdown', outside); document.addEventListener('keydown', esc)
    return () => { document.removeEventListener('pointerdown', outside); document.removeEventListener('keydown', esc) }
  }, [open])
  return <div className="shell-user" ref={root}>
    <button type="button" className="shell-user-btn" aria-haspopup="menu" aria-expanded={open} onClick={() => setOpen(v => !v)}>
      <span className="shell-avatar" aria-hidden="true">{user.initial}</span>
      <span className="shell-user-text"><strong>{user.name}</strong><small>{user.sub}</small></span>
      <Icon name="chevron-down" size={16} className="shell-user-caret" />
    </button>
    {open && <div className="shell-popover shell-user-menu" role="menu">
      <div className="shell-user-head"><span className="shell-avatar is-lg" aria-hidden="true">{user.initial}</span><div><strong>{user.name}</strong><small>{user.sub}</small></div></div>
      <button type="button" role="menuitem" onClick={() => { setOpen(false); onInfo() }}><Icon name="person-circle" />{infoLabel}</button>
      <button type="button" role="menuitem" className="is-danger" onClick={onLogout}><Icon name="box-arrow-right" />Đăng xuất</button>
    </div>}
  </div>
}

/**
 * Khung giao diện chung cho mọi vai trò.
 * config: { key, home, space, menu: [{ title, items: [{ to, label, icon }] }], detailCrumbs?: [[pattern, label, parentTo?]] }
 */
export default function AppShell({ config, user, loginPath, headerTools, search, outletContext, accountRows = [], accountTitle = 'Thông tin tài khoản', allowPasswordChange = false }) {
  const [collapsed, setCollapsed] = useState(readCollapsed), [drawerAt, setDrawerAt] = useState(null), [info, setInfo] = useState(false), [passwordChange, setPasswordChange] = useState(false)
  const toast = useToast()
  const [mobile, setMobile] = useState(isMobile)
  const location = useLocation(), navigate = useNavigate()
  // Ngăn kéo tự đóng khi đổi trang vì chỉ mở cho đúng đường dẫn hiện tại.
  const drawer = drawerAt === location.pathname
  const setDrawer = open => setDrawerAt((typeof open === 'function' ? open(drawer) : open) ? location.pathname : null)
  const flat = useMemo(() => config.menu.flatMap(group => group.items.map(item => ({ ...item, group: group.title }))), [config])

  useEffect(() => {
    const mq = window.matchMedia('(max-width: 991.98px)'), on = () => { setMobile(mq.matches); if (!mq.matches) setDrawerAt(null) }
    mq.addEventListener('change', on); return () => mq.removeEventListener('change', on)
  }, [])
  useEffect(() => { const esc = e => { if (e.key === 'Escape') setDrawerAt(null) }; window.addEventListener('keydown', esc); return () => window.removeEventListener('keydown', esc) }, [])
  useEffect(() => { document.body.classList.toggle('shell-lock', drawer); return () => document.body.classList.remove('shell-lock') }, [drawer])

  function toggleCollapse() {
    if (mobile) { setDrawer(v => !v); return }
    setCollapsed(v => { try { localStorage.setItem(COLLAPSE_KEY, v ? '0' : '1') } catch { /* bộ nhớ trình duyệt bị chặn */ } return !v })
  }
  function logout() { clearSession(); navigate(loginPath, { replace: true }) }

  const current = flat.find(item => matchPath({ path: item.to, end: false }, location.pathname))
  const detail = config.detailCrumbs?.find(([pattern]) => matchPath(pattern, location.pathname))
  const crumbs = [{ label: 'Trang chủ', to: config.home }]
  if (current && current.to !== config.home) crumbs.push({ label: current.label, to: detail ? current.to : undefined })
  if (detail) crumbs.push({ label: detail[1] })
  const title = detail?.[1] || current?.label || 'Trang chủ'
  const closedDrawer = mobile && !drawer
  const [scrolled, setScrolled] = useState(false)
  useEffect(() => { const on = () => setScrolled(window.scrollY > 320); on(); window.addEventListener('scroll', on, { passive: true }); return () => window.removeEventListener('scroll', on) }, [])

  return <div className={`shell ${collapsed && !mobile ? 'is-collapsed' : ''} ${drawer ? 'is-drawer-open' : ''}`} data-role={config.key}>
    <a className="skip-link" href="#main-content">Bỏ qua điều hướng</a>
    {drawer && <button type="button" className="shell-overlay" aria-label="Đóng menu" onClick={() => setDrawer(false)} />}
    <aside id="shell-sidebar" className="shell-sidebar" inert={closedDrawer || undefined} aria-label="Thanh điều hướng">
      <Link className="shell-brand" to={config.home} aria-label="Về trang chủ">
        <TvuLogo size={44} />
        <span className="shell-brand-text"><strong>Đại học Trà Vinh</strong><small>Quản lý thực tập</small></span>
      </Link>
      <div className="shell-space"><Icon name={config.spaceIcon || 'layers'} size={15} /><span>{config.space}</span></div>
      <nav className="shell-nav" aria-label={`Menu ${config.space.toLocaleLowerCase('vi')}`}>
        {config.menu.map(group => <div className="shell-nav-group" key={group.title}>
          <p className="shell-nav-title">{group.title}</p>
          {group.items.map(item => <NavLink key={item.to} to={item.to} className="shell-nav-link" title={collapsed && !mobile ? item.label : undefined}><Icon name={item.icon} size={19} /><span>{item.label}</span></NavLink>)}
        </div>)}
      </nav>
      <div className="shell-sidebar-foot">
        <p className="shell-slogan">Tri thức – Sáng tạo – Phát triển</p>
        <button type="button" className="shell-nav-link shell-logout" onClick={logout} title={collapsed && !mobile ? 'Đăng xuất' : undefined}><Icon name="box-arrow-right" size={19} /><span>Đăng xuất</span></button>
      </div>
    </aside>
    <div className="shell-main">
      <header className="shell-header">
        <button type="button" className="ui-icon-btn shell-toggle" onClick={toggleCollapse} aria-label={mobile ? 'Mở menu' : collapsed ? 'Mở rộng thanh bên' : 'Thu gọn thanh bên'} aria-expanded={mobile ? drawer : !collapsed} aria-controls="shell-sidebar"><Icon name={mobile ? 'menu' : collapsed ? 'panel-open' : 'panel-close'} size={20} /></button>
        <div className="shell-heading">
          <nav aria-label="Đường dẫn" className="shell-crumbs"><ol>{crumbs.map((c, i) => <li key={c.label + i}>{c.to && i < crumbs.length - 1 ? <Link to={c.to}>{c.label}</Link> : <span aria-current={i === crumbs.length - 1 ? 'page' : undefined}>{c.label}</span>}{i < crumbs.length - 1 && <Icon name="chevron-right" size={13} />}</li>)}</ol></nav>
          <p className="shell-title">{title}</p>
        </div>
        <div className="shell-header-tools">{search}{headerTools}<UserMenu user={user} onLogout={logout} onInfo={() => setInfo(true)} infoLabel={accountTitle} /></div>
      </header>
      <main id="main-content" className="shell-content" tabIndex={-1}><div className="shell-page" key={location.pathname}><Outlet context={outletContext} /></div></main>
    </div>
    {scrolled && <button type="button" className="shell-top" aria-label="Lên đầu trang" onClick={() => window.scrollTo({ top: 0, behavior: 'smooth' })}><Icon name="arrow-up" size={20} /></button>}
    {info && <Modal title={accountTitle} eyebrow={config.space} size="sm" onClose={() => setInfo(false)} footer={<>
      {allowPasswordChange && <Button variant="soft" icon="lock" onClick={() => { setInfo(false); setPasswordChange(true) }}>Đổi mật khẩu</Button>}
      <Button variant="secondary" onClick={() => setInfo(false)}>Đóng</Button>
    </>}>
      <div className="shell-user-head is-modal"><span className="shell-avatar is-lg" aria-hidden="true">{user.initial}</span><div><strong>{user.name}</strong><small>{user.sub}</small></div></div>
      <dl className="shell-info-list">{accountRows.filter(([, v]) => v).map(([k, v]) => <div key={k}><dt>{k}</dt><dd>{v}</dd></div>)}</dl>
    </Modal>}
    {passwordChange && <ChangePasswordDialog onClose={() => setPasswordChange(false)} onSuccess={message => { setPasswordChange(false); toast.success(message) }} />}
  </div>
}
