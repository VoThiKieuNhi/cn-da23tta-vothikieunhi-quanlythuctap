export function Skeleton({ width = '100%', height = 14, radius, className = '', style }) {
  return <span className={`ui-skeleton ${className}`.trim()} style={{ width, height, borderRadius: radius, ...style }} aria-hidden="true" />
}
export function SkeletonRows({ rows = 5, columns = 5 }) {
  return <div className="ui-skeleton-rows" role="status" aria-label="Đang tải dữ liệu">{Array.from({ length: rows }, (_, r) => <div className="ui-skeleton-row" key={r}>{Array.from({ length: columns }, (_, c) => <Skeleton key={c} width={c === 0 ? '12%' : `${60 + ((r + c) * 7) % 30}%`} />)}</div>)}<span className="visually-hidden">Đang tải dữ liệu…</span></div>
}
export function SkeletonCard({ lines = 3 }) {
  return <div className="ui-panel ui-skeleton-card" role="status" aria-label="Đang tải"><Skeleton width="42%" height={16} />{Array.from({ length: lines }, (_, i) => <Skeleton key={i} width={`${90 - i * 14}%`} />)}<span className="visually-hidden">Đang tải…</span></div>
}
export function SkeletonStats({ count = 4 }) {
  return <div className="ui-stat-grid" role="status" aria-label="Đang tải thống kê">{Array.from({ length: count }, (_, i) => <div className="ui-stat" key={i}><Skeleton width={44} height={44} radius="12px" /><div style={{ flex: 1 }}><Skeleton width="55%" height={11} /><Skeleton width="38%" height={24} style={{ marginTop: 10 }} /></div></div>)}</div>
}
export default Skeleton
