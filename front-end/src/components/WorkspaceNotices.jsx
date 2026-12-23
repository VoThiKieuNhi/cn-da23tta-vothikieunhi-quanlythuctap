import { Link } from 'react-router-dom'
import { EmptyState } from './StudentWorkspace'
import { Icon } from './ui'
import { workspaceNotices } from '../utils/workspaceNotices'

export default function WorkspaceNotices({ data }) {
  const items = workspaceNotices(data)
  return items.length ? <div className="feed">{items.map(item => <Link key={item.key} className="feed-item" to={`/student/${item.path}`}>
    <span className="feed-icon tone-blue"><Icon name={item.icon} size={18} /></span>
    <div className="feed-body"><strong>{item.title}</strong><p>{item.text}</p></div>
  </Link>)}</div> : <EmptyState icon="bell" text="Chưa có cập nhật mới." detail="Nhận xét, trạng thái báo cáo và kết quả sẽ hiển thị tại đây." />
}
