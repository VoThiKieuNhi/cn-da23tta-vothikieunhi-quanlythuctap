import Icon from './Icon'

/** Phân trang theo trang hiện tại (page bắt đầu từ 1). */
export default function Pagination({ page, total, size = 10, onPage, label = 'kết quả' }) {
  const pages = Math.max(1, Math.ceil(total / size)), current = Math.min(Math.max(1, page), pages)
  const first = total ? (current - 1) * size + 1 : 0, last = Math.min(current * size, total)
  const start = Math.max(1, Math.min(current - 2, pages - 4))
  const numbers = Array.from({ length: Math.min(5, pages) }, (_, i) => start + i)
  return <footer className="ui-pagination">
    <span className="ui-pagination-info" aria-live="polite">Hiển thị {first}–{last} trong {total.toLocaleString('vi-VN')} {label}</span>
    <nav aria-label="Phân trang">
      <button type="button" className="ui-page-btn" aria-label="Trang trước" disabled={current <= 1} onClick={() => onPage(current - 1)}><Icon name="chevron-left" size={16} /></button>
      {numbers.map(n => <button type="button" key={n} className={`ui-page-btn ${n === current ? 'is-active' : ''}`} aria-current={n === current ? 'page' : undefined} onClick={() => onPage(n)}>{n}</button>)}
      <button type="button" className="ui-page-btn" aria-label="Trang sau" disabled={current >= pages} onClick={() => onPage(current + 1)}><Icon name="chevron-right" size={16} /></button>
    </nav>
  </footer>
}
