import { useStudentWorkspace, registrationLabels, formatDate, internshipSteps } from '../utils/studentWorkspace'
import { EmptyState as UiEmptyState, PageHeader, Panel, SkeletonCard, SkeletonStats, StatCard, StatGrid, Timeline, Button } from './ui'

export function StudentHeader({ title, subtitle, children }) { return <PageHeader title={title} subtitle={subtitle} actions={children} /> }
export function StudentCard({ title, icon, children, className = '' }) { return <Panel title={title} icon={icon} className={className}>{children}</Panel> }
export function EmptyState({ text = 'Chưa có dữ liệu', icon = 'inbox', detail }) { return <UiEmptyState compact icon={icon} title={text} description={detail} /> }
export function StudentStats({ items }) {
  return <StatGrid>{items.map(({ label, value, detail, icon, tone = 'blue' }) => <StatCard key={label} label={label} value={value ?? null} hint={detail} icon={icon} tone={tone} />)}</StatGrid>
}
export function WorkspaceBoundary({ children }) {
  const { state, refresh } = useStudentWorkspace()
  if (state.loading) return <><SkeletonStats /><SkeletonCard lines={4} /></>
  if (state.error) return <Panel><UiEmptyState tone="error" icon="exclamation-circle" title="Không thể tải dữ liệu" description={state.error} action={<Button icon="arrow-clockwise" onClick={refresh}>Thử lại</Button>} /></Panel>
  return children(state.data)
}
export function StudentTimeline({ data }) {
  const steps = internshipSteps(data)
  const firstOpen = steps.findIndex(step => !step.done)
  return <Timeline steps={steps.map((step, i) => ({ title: step.label, note: step.note, state: step.done ? 'done' : i === firstOpen ? 'current' : 'todo' }))} />
}
export function RegistrationFacts({ data }) {
  const r = data.registration
  if (!r) return <EmptyState text="Bạn chưa có đăng ký thực tập." />
  return <dl className="info-list">{[['Doanh nghiệp', r.tenDoanhNghiep], ['Địa chỉ', r.diaChi], ['Thời gian thực tập', `${formatDate(r.ngayBatDau)} – ${formatDate(r.ngayKetThuc)}`], ['Giảng viên hướng dẫn', data.lecturers.map(x => x.hoTen).join(', ') || 'Chưa phân công'], ['Trạng thái thực tập', registrationLabels[r.trangThai]], ['Vị trí', r.viTriThucTap]].map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value || 'Chưa có dữ liệu'}</dd></div>)}</dl>
}
