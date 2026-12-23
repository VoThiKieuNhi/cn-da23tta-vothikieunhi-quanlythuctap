import AdminEvaluationPublication from '../../components/AdminEvaluationPublication'
import AdminMentorEvaluationPublication from '../../components/AdminMentorEvaluationPublication'

export default function AdminEvaluations() {
  return <div className="student-admin admin-evaluations">
    <div className="student-page-heading"><div><h1>Quản lý kết quả đánh giá</h1><p>Kiểm tra kết quả đánh giá của giảng viên và cán bộ hướng dẫn doanh nghiệp trước khi công bố.</p></div></div>
    <AdminEvaluationPublication />
    <div className="mt-3"><AdminMentorEvaluationPublication /></div>
  </div>
}
