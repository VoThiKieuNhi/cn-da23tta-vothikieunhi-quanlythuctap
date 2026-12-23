import { periodLabel } from '../utils/lecturerDisplay'
import { Button, EmptyState as UiEmptyState, PageHeader, Pagination, SearchBar, Select, SkeletonRows, StatCard, StatGrid } from './ui'
import { EmptyState } from './StudentWorkspace'

// Tiêu đề trang: breadcrumb đã hiển thị ở header chung, nên ở đây chỉ còn tiêu đề + mô tả.
export function LecturerHeader({ title, subtitle }) { return <PageHeader title={title} subtitle={subtitle} /> }
export function LecturerStats({ items }) {
  return <StatGrid>{items.map(({ label, value, icon, tone = 'blue' }) => <StatCard key={label} label={label} value={value ?? null} icon={icon} tone={tone} />)}</StatGrid>
}
export function LecturerBoundary({ state, retry, empty, children }) {
  if (state.loading) return <SkeletonRows rows={6} columns={6} />
  if (state.error) return <UiEmptyState tone="error" icon="exclamation-circle" title="Không thể tải dữ liệu" description={state.error} action={<Button icon="arrow-clockwise" onClick={retry}>Thử lại</Button>} />
  if (empty) return <EmptyState text={empty} />
  return children
}
export function LecturerFilters({ search, onSearch, status, onStatus, statuses, period, onPeriod, rows, onSubmit, placeholder }) {
  const periods = [...new Set(rows.map(periodLabel).filter(Boolean))]
  return <form className="filter-bar" onSubmit={event => { event.preventDefault(); onSubmit() }}>
    <SearchBar value={search} onChange={onSearch} placeholder={placeholder} label="Tìm kiếm" />
    <Select aria-label="Đợt thực tập" wrapperClass="filter-select" disabled={!periods.length} title={!periods.length ? 'API hiện chưa cung cấp thông tin đợt thực tập.' : undefined} value={period} onChange={event => onPeriod(event.target.value)} placeholder={periods.length ? 'Tất cả đợt thực tập' : 'Chưa có dữ liệu đợt'} options={periods} />
    <Select aria-label="Trạng thái" wrapperClass="filter-select" value={status} onChange={event => onStatus(event.target.value)} placeholder="Tất cả trạng thái" options={Object.entries(statuses).map(([value, label]) => ({ value, label }))} />
    <Button type="submit" icon="refresh" variant="secondary">Làm mới</Button>
  </form>
}
export function LecturerPagination({ total, page, onPage, size = 10 }) { return <Pagination total={total} page={page} onPage={onPage} size={size} /> }
