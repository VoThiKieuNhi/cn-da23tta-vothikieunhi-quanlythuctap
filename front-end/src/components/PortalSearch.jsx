import { useState } from 'react'
import { Link } from 'react-router-dom'
import { Icon } from './ui'

/** Ô tìm kiếm nhanh các mục điều hướng trong thanh header. */
export default function PortalSearch({ placeholder, links }) {
  const [query, setQuery] = useState('')
  const matches = links.filter(item => item.label.toLocaleLowerCase('vi').includes(query.trim().toLocaleLowerCase('vi')))
  return <div className="shell-search"><Icon name="search" size={17} />
    <input type="search" aria-label={placeholder} placeholder={placeholder} value={query} maxLength={200} onChange={event => setQuery(event.target.value)} onKeyDown={event => { if (event.key === 'Escape') setQuery('') }} />
    {query.trim() && <div className="shell-search-results">{matches.length ? matches.map(item => <Link key={item.to} to={item.to} onClick={() => setQuery('')}>{item.label}<Icon name="arrow-up-right" size={14} /></Link>) : <p>Không tìm thấy mục phù hợp.</p>}</div>}
  </div>
}
