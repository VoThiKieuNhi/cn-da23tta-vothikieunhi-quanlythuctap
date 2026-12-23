import StudentDashboardContent from '../../components/StudentDashboardContent'
import WelcomeBanner from '../../components/dashboard/WelcomeBanner'
import { registrationLabels } from '../../utils/statusLabels'

export default function StudentDashboardView({ data, summary, onRetry }) {
  const r = data.registration
  return <div className="dash">
    <WelcomeBanner title={`Xin chào, ${data.student.hoTen}`} subtitle="Chúc bạn một ngày học tập và thực tập hiệu quả!"
      chips={[{ icon: 'id-card', label: data.student.maSinhVien }, { icon: 'school', label: data.student.lop }, { icon: 'calendar3', label: r?.hocKy ? `${r.hocKy} · ${r.namHoc}` : '' }, { icon: 'briefcase', label: r ? registrationLabels[r.trangThai] : '' }]} />
    <StudentDashboardContent data={data} summary={summary} onRetry={onRetry} />
  </div>
}
