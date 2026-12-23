import campus from '../../assets/images/tvu-campus.jpg'
import StudentDashboardContent from '../../components/StudentDashboardContent'

export default function StudentDashboardView({ data, summary, onRetry }) {
  return <div className="dp2">
    <div className="dp2-top"><section className="dp2-hero" style={{ backgroundImage: `linear-gradient(90deg,rgba(3,31,66,.90),rgba(3,31,66,.55) 48%,rgba(3,31,66,.06)),url(${campus})` }}><h1>Xin chào, {data.student.hoTen} 👋</h1><p>Chúc bạn một ngày học tập và thực tập hiệu quả!</p></section></div>
    <StudentDashboardContent data={data} summary={summary} onRetry={onRetry} />
  </div>
}
