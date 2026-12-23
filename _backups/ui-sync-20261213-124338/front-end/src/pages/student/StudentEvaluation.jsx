import StudentEvaluationView from '../../components/StudentEvaluationView'
import { useEffect, useState } from 'react'
import { StudentHeader } from '../../components/StudentWorkspace'
import { getEvaluation } from '../../services/studentEvaluationService'
import { getPublishedMentorEvaluation } from '../../services/mentorService'

const mentorScoreLabels = {
  chuyenCan: 'Chuyên cần',
  thaiDoLamViec: 'Thái độ làm việc',
  tinhThanTrachNhiem: 'Tinh thần trách nhiệm',
  kyNangChuyenMon: 'Kỹ năng chuyên môn',
  kyNangGiaoTiep: 'Kỹ năng giao tiếp',
  lamViecNhom: 'Làm việc nhóm',
  hoanThanhCongViec: 'Hoàn thành công việc',
}

export default function StudentEvaluation() {
  const [state, setState] = useState({ loading: true })
  const [revision, setRevision] = useState(0)

  useEffect(() => {
    const controller = new AbortController()
    Promise.all([getEvaluation(controller.signal), getPublishedMentorEvaluation(controller.signal)])
      .then(([data, mentor]) => { if (!controller.signal.aborted) setState({ data, mentor: mentor || [] }) })
      .catch(error => { if (!controller.signal.aborted) setState({ error: error.response?.data?.message || 'Không thể tải kết quả đánh giá.' }) })
    return () => controller.abort()
  }, [revision])

  function reload() {
    setState({ loading: true })
    setRevision(value => value + 1)
  }

  return <>
    <StudentHeader title="Kết quả đánh giá thực tập" subtitle="Xem kết quả đánh giá của giảng viên sau khi hoàn thành thực tập.">
      <button className="btn btn-light" onClick={reload}>Làm mới</button>
    </StudentHeader>
    {state.loading ? <div className="admin-loading" role="status">Đang tải kết quả...</div> : state.error ? <div className="alert alert-danger" role="alert">{state.error}<button className="btn btn-link" onClick={reload}>Thử lại</button></div> : <>
      <StudentEvaluationView data={state.data} />
      <section className="admin-panel mt-3">
        <h2>Nhận xét từ cán bộ hướng dẫn doanh nghiệp</h2>
        {state.mentor?.length ? <>
          <p className="text-secondary">Đánh giá riêng từ cán bộ hướng dẫn doanh nghiệp; không gộp vào điểm đánh giá của giảng viên.</p>
          {state.mentor.map(item => <div className="border rounded p-3 mb-3" key={item.assessmentId}>
            <h3 className="h6">{item.hocKy} · {item.namHoc} — {item.tenDoanhNghiep || 'Doanh nghiệp tự tìm'}</h3>
            <p className="text-secondary mb-2">Cán bộ hướng dẫn: {item.mentor || 'Chưa có dữ liệu'} · Gửi ngày: {item.ngayGui ? new Date(item.ngayGui).toLocaleString('vi-VN') : '—'}</p>
            <div className="table-responsive"><table className="table align-middle"><thead><tr><th>Tiêu chí</th><th>Điểm</th></tr></thead><tbody>
              {Object.entries(mentorScoreLabels).map(([key, label]) => <tr key={key}><td>{label}</td><td>{item.scores?.[key] ?? 'Chưa đánh giá'}</td></tr>)}
            </tbody></table></div>
            <p className="mb-0"><strong>Nhận xét:</strong> {item.nhanXet || 'Chưa có nhận xét.'}</p>
          </div>)}
        </> : <p className="text-secondary mb-0">Chưa có đánh giá doanh nghiệp được công bố.</p>}
      </section>
    </>}
  </>
}
