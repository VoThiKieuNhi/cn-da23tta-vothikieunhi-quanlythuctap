import { useEffect, useRef, useState } from 'react'
import { useSearchParams } from 'react-router-dom'
import EvaluationDialog from '../../components/EvaluationDialog'
import StatusBadge from '../../components/StatusBadge'
import { getEvaluations, getEvaluationDetail, createEvaluation, updateEvaluation } from '../../services/lecturerEvaluationService'
import { downloadReport } from '../../services/lecturerReportService'
import { formatScore } from '../../utils/evaluationScores'
import * as adminEvaluation from '../../services/adminEvaluationService'
import { LecturerHeader, LecturerStats, LecturerBoundary, LecturerFilters, LecturerPagination } from '../../components/LecturerWorkspace'
import api from '../../services/api'

export default function LecturerEvaluations({ readOnly = false }) {
  const [state, setState] = useState({ loading: true }), [mentorRows, setMentorRows] = useState([]), [mentorError, setMentorError] = useState('')
  const [search, setSearch] = useState(''), [status, setStatus] = useState(''), [period, setPeriod] = useState(''), [page, setPage] = useState(1)
  const [revision, setRevision] = useState(0), [modal, setModal] = useState(null), [error, setError] = useState(''), [notice, setNotice] = useState(''), [busy, setBusy] = useState(false)
  const [searchParams] = useSearchParams(), handledRequest = useRef('')

  useEffect(() => {
    const controller = new AbortController()
    const requests = [
      (readOnly ? adminEvaluation.getEvaluations : getEvaluations)({}, controller.signal),
      readOnly ? Promise.resolve({ data: { data: [] } }) : api.get('/lecturer/mentor-evaluations', { signal: controller.signal }),
    ]
    Promise.allSettled(requests).then(([evaluationResult, mentorResult]) => {
      if (controller.signal.aborted) return
      if (evaluationResult.status === 'fulfilled') setState({ data: evaluationResult.value })
      else setState({ error: evaluationResult.reason.response?.data?.message || 'Không thể tải danh sách đánh giá.' })
      if (mentorResult.status === 'fulfilled') { setMentorRows(mentorResult.value.data.data || []); setMentorError('') }
      else { setMentorRows([]); setMentorError('Chưa tải được đánh giá của doanh nghiệp.') }
    })
    return () => controller.abort()
  }, [revision, readOnly])

  const all = state.data?.data || [], stats = state.data?.stats
  const rowStatus = row => row.evaluation ? 'DA_DANH_GIA' : row.eligibleForEvaluation ? 'CHUA_DANH_GIA' : 'CHO_DIEU_KIEN'
  const statuses = { CHUA_DANH_GIA: 'Chưa đánh giá', DA_DANH_GIA: 'Đã đánh giá', CHO_DIEU_KIEN: 'Chờ đủ điều kiện' }
  const rows = all.filter(row => `${row.maSinhVien} ${row.hoTen} ${row.tenDoanhNghiep}`.toLocaleLowerCase('vi').includes(search.trim().toLocaleLowerCase('vi')) && (!status || rowStatus(row) === status) && (!period || [row.hocKy, row.namHoc].filter(Boolean).join(' / ') === period))
  const current = Math.min(page, Math.max(1, Math.ceil(rows.length / 10)))

  async function open(mode, row) {
    if (busy || readOnly && mode !== 'view') return
    setBusy(true); setError('')
    try {
      const data = await (readOnly ? adminEvaluation.getEvaluationDetail : getEvaluationDetail)(row.registrationId)
      const mentorEvaluation = mentorRows.find(item => String(item.registrationId) === String(row.registrationId))
      setModal({ mode, data: { ...data, mentorEvaluation: mentorEvaluation ? { nhanXet: mentorEvaluation.nhanXet, scores: mentorEvaluation.scores } : null }, registrationId: row.registrationId })
    } catch (err) { setError(err.response?.data?.message || 'Không thể mở đánh giá.') }
    finally { setBusy(false) }
  }

  useEffect(() => {
    const registrationId = searchParams.get('registrationId')
    if (readOnly || !registrationId || !all.length || handledRequest.current === registrationId) return
    handledRequest.current = registrationId
    const row = all.find(item => String(item.registrationId) === registrationId)
    if (!row) { setError('Không tìm thấy sinh viên trong danh sách được phân công.'); return }
    if (row.evaluation) { open('view', row); return }
    if (!row.canEvaluate) { setError(row.baoCao?.trangThai !== 'DA_DUYET' ? 'Chưa thể chấm điểm: báo cáo cuối kỳ chưa được duyệt.' : 'Chưa thể chấm điểm: đăng ký chưa được duyệt hoặc sinh viên chưa đủ điều kiện.'); return }
    open('create', row)
  // The URL request is intentionally handled once per registration to avoid reopening after save.
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [all, readOnly, searchParams])

  function reload() { setState({ loading: true }); setRevision(value => value + 1) }
  async function save(body) {
    if (readOnly) return
    if (modal.mode === 'edit') await updateEvaluation(modal.registrationId, body)
    else await createEvaluation(modal.registrationId, body)
    setNotice('Đã lưu kết quả đánh giá.'); reload()
  }

  const companyAssessment = registrationId => mentorRows.find(row => String(row.registrationId) === String(registrationId))
  return <>
    <LecturerHeader title="Đánh giá thực tập" subtitle="Đánh giá kết quả thực tập của sinh viên được phân công." />
    <LecturerStats items={[
      { label: 'Tổng sinh viên', value: stats?.tongSinhVien, icon: 'people' },
      { label: 'Chưa đánh giá', value: state.data ? all.filter(row => !row.evaluation && row.eligibleForEvaluation).length : null, icon: 'shield-check', tone: 'green' },
      { label: 'Đã đánh giá', value: stats?.daDanhGia, icon: 'clipboard-check', tone: 'orange' },
      { label: 'Chờ đủ điều kiện', value: state.data ? all.filter(row => !row.evaluation && !row.eligibleForEvaluation).length : null, icon: 'hourglass', tone: 'purple' },
    ]} />
    {notice && <div className="alert alert-success" role="status">{notice}</div>}{error && <div className="alert alert-danger" role="alert">{error}</div>}
    <LecturerFilters search={search} onSearch={value => { setSearch(value); setPage(1) }} status={status} onStatus={value => { setStatus(value); setPage(1) }} statuses={statuses} period={period} onPeriod={value => { setPeriod(value); setPage(1) }} rows={all} onSubmit={reload} placeholder="Tìm kiếm MSSV, họ tên..." />
    <section className="lec-table-card"><LecturerBoundary state={state} retry={reload} empty={!rows.length && (all.length ? 'Không có sinh viên phù hợp bộ lọc.' : 'Chưa có sinh viên được phân công.') }>
      <div className="table-responsive"><table className="table align-middle lecturer-evaluations-table"><thead><tr>{['MSSV', 'Sinh viên', 'Doanh nghiệp', 'Đợt thực tập', 'Báo cáo cuối kỳ', 'Đánh giá doanh nghiệp', 'Đánh giá giảng viên', 'Thao tác'].map(label => <th key={label}>{label}</th>)}</tr></thead><tbody>{rows.slice((current - 1) * 10, current * 10).map(row => {
        const mentor = companyAssessment(row.registrationId)
        const actionLabel = row.evaluation ? (!readOnly && !row.evaluation.congBo ? 'Chỉnh sửa' : 'Xem đánh giá') : row.canEvaluate && !readOnly ? 'Chấm điểm' : 'Chưa đủ điều kiện'
        return <tr key={row.registrationId}>
          <td>{row.maSinhVien}</td><td>{row.hoTen}</td><td>{row.tenDoanhNghiep}</td><td>{[row.hocKy, row.namHoc].filter(Boolean).join(' / ') || '—'}</td>
          <td><StatusBadge status={row.baoCao?.trangThai} /></td>
          <td>{mentor ? <StatusBadge status={mentor.congBo ? 'DA_DUYET' : 'DA_NOP'} label={mentor.congBo ? 'Đã công bố' : 'Đã gửi'} /> : <span className="lec-muted">Chưa gửi</span>}</td>
          <td>{row.evaluation ? <><StatusBadge status={row.evaluation.congBo ? 'DA_DUYET' : 'DA_NOP'} label={row.evaluation.congBo ? 'Đã công bố' : 'Đã chấm'} /><small className="d-block">{formatScore(row.evaluation.diemTong)} / 10</small></> : <StatusBadge status={row.eligibleForEvaluation ? 'CAN_CHINH_SUA' : 'CHO_BAT_DAU'} label={row.eligibleForEvaluation ? 'Chưa chấm' : 'Chờ điều kiện'} />}</td>
          <td><button className="btn btn-outline-primary btn-sm" disabled={busy || readOnly && !row.evaluation || !row.evaluation && !row.canEvaluate} title={!row.evaluation && !row.canEvaluate ? 'Chỉ chấm sau khi đăng ký và báo cáo cuối kỳ được duyệt.' : undefined} onClick={() => open(row.evaluation ? (!readOnly && !row.evaluation.congBo ? 'edit' : 'view') : 'create', row)}>{actionLabel}</button></td>
        </tr>
      })}</tbody></table></div><LecturerPagination total={rows.length} page={current} onPage={setPage} />
    </LecturerBoundary></section>

    {!readOnly && <section className="lec-table-card mt-3"><h2 className="h5">Đánh giá từ cán bộ hướng dẫn doanh nghiệp</h2>{mentorError && <p className="alert alert-warning m-3">{mentorError}</p>}<div className="table-responsive"><table className="table align-middle"><thead><tr><th>Sinh viên</th><th>Doanh nghiệp</th><th>Cán bộ hướng dẫn</th><th>Đợt</th><th>Ngày gửi</th><th>Nhận xét</th><th>Tiêu chí</th></tr></thead><tbody>
      {mentorRows.map(row => <tr key={row.assessmentId}><td>{row.hoTen}<small className="d-block">{row.maSinhVien}</small></td><td>{row.tenDoanhNghiep}</td><td>{row.mentor}</td><td>{row.hocKy} · {row.namHoc}</td><td>{row.ngayGui?.slice(0, 10) || '—'}</td><td>{row.nhanXet || '—'}</td><td><details><summary>Xem</summary><dl className="mb-0">{Object.entries(row.scores || {}).map(([key, value]) => <div key={key}><dt>{key}</dt><dd>{value ?? '—'}</dd></div>)}</dl></details></td></tr>)}
      {!mentorRows.length && <tr><td colSpan="7" className="text-center">Chưa có đánh giá doanh nghiệp đã gửi cho sinh viên được phân công.</td></tr>}
    </tbody></table></div></section>}
    {modal && <EvaluationDialog {...modal} scoreStep="0.1" onClose={() => setModal(null)} onSave={save} onDownloadReport={report => downloadReport(report.id, report.tenFile)} />}
  </>
}
