import { useEffect, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { getMentorProgress, saveMentorProgressComment } from '../../services/mentorService'

export default function MentorProgress() {
  const { registrationId } = useParams()
  const [state, setState] = useState({ loading: true })
  const [notes, setNotes] = useState({})
  const [busy, setBusy] = useState('')
  const [message, setMessage] = useState('')
  const [revision, setRevision] = useState(0)

  useEffect(() => {
    const controller = new AbortController()
    getMentorProgress(registrationId, controller.signal)
      .then(data => {
        if (controller.signal.aborted) return
        setState({ data })
        setNotes(Object.fromEntries(data.progress.map(item => [item.id, item.nhanXetMentor || ''])))
      })
      .catch(error => { if (!controller.signal.aborted) setState({ error: error.response?.data?.message || 'Không thể tải tiến độ.' }) })
    return () => controller.abort()
  }, [registrationId, revision])

  async function save(progressId) {
    setBusy(String(progressId)); setMessage('')
    try {
      await saveMentorProgressComment(registrationId, progressId, notes[progressId] || '')
      setMessage('Đã lưu nhận xét tiến độ.')
      setRevision(value => value + 1)
    } catch (error) { setMessage(error.response?.data?.message || 'Không thể lưu nhận xét.') }
    finally { setBusy('') }
  }

  if (state.loading) return <section className="admin-panel" role="status">Đang tải tiến độ...</section>
  if (state.error) return <section className="admin-panel"><div className="alert alert-danger" role="alert">{state.error}</div><Link to="/mentor/students">Quay lại danh sách</Link></section>
  const { student, progress } = state.data
  return <section className="admin-panel">
    <Link to="/mentor/students">← Danh sách sinh viên</Link>
    <h1 className="mt-3">Tiến độ thực tập</h1>
    <p>{student.hoTen} · {student.maSinhVien} · {student.hocKy} · {student.namHoc}</p>
    {message && <div className="alert alert-info" role="status">{message}</div>}
    {!progress.length ? <p className="text-secondary mb-0">Sinh viên chưa cập nhật tiến độ.</p> : progress.map(item => <article className="border rounded p-3 mb-3" key={item.id}>
      <div className="d-flex flex-wrap justify-content-between gap-2"><h2 className="h5">Tuần {item.soTuan}: {item.tieuDe}</h2><small className="text-secondary">Ngày báo cáo: {item.ngayBaoCao || '—'}</small></div>
      <p className="mb-2">{item.noiDung}</p>
      {item.nhanXetGiangVien && <p className="text-secondary"><strong>Nhận xét giảng viên:</strong> {item.nhanXetGiangVien}</p>}
      <label className="form-label" htmlFor={`mentor-note-${item.id}`}>Nhận xét của bạn</label>
      <textarea id={`mentor-note-${item.id}`} className="form-control" rows="3" maxLength="20000" value={notes[item.id] || ''} disabled={busy === String(item.id)} onChange={event => setNotes(current => ({ ...current, [item.id]: event.target.value }))} />
      <button className="btn btn-primary btn-sm mt-2" disabled={!!busy} onClick={() => save(item.id)}>{busy === String(item.id) ? 'Đang lưu...' : 'Lưu nhận xét'}</button>
      {item.ngayNhanXetMentor && <small className="d-block text-secondary mt-2">Cập nhật: {new Date(item.ngayNhanXetMentor).toLocaleString('vi-VN')}</small>}
    </article>)}
  </section>
}
