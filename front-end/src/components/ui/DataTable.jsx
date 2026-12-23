import { SkeletonRows } from './Skeleton'
import EmptyState from './EmptyState'

/** Bảng dữ liệu. columns: [{ key, header, render?(row, index), align?, width?, className? }] */
export default function DataTable({ columns, rows, rowKey = 'id', loading = false, empty, caption, dense = false, className = '' }) {
  if (loading) return <SkeletonRows columns={Math.min(columns.length, 6)} />
  if (!rows?.length) return empty || <EmptyState title="Không có dữ liệu" />
  return <div className={`ui-table-wrap ${className}`.trim()}>
    <table className={`ui-table ${dense ? 'is-dense' : ''}`}>
      {caption && <caption className="visually-hidden">{caption}</caption>}
      <thead><tr>{columns.map(col => <th key={col.key} scope="col" style={{ width: col.width, textAlign: col.align }}>{col.header}</th>)}</tr></thead>
      <tbody>{rows.map((row, i) => <tr key={typeof rowKey === 'function' ? rowKey(row) : row[rowKey] ?? i}>{columns.map(col => <td key={col.key} className={col.className} style={{ textAlign: col.align }} data-label={typeof col.header === 'string' ? col.header : undefined}>{col.render ? col.render(row, i) : row[col.key] ?? '—'}</td>)}</tr>)}</tbody>
    </table>
  </div>
}
