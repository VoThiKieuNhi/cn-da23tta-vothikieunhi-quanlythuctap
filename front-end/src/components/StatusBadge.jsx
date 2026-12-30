import Badge from './ui/Badge'
import { registrationLabels, reportLabels, periodLabels, reviewLabels, documentLabels, evaluationLabels } from '../utils/statusLabels'

const tones = {
  CHO_DUYET: 'warning', CHO_KIEM_DUYET: 'warning', CHO_KIEM_TRA: 'warning', CAN_BO_SUNG: 'warning',
  DA_DUYET: 'success', TU_CHOI: 'danger', DANG_THUC_TAP: 'info', HOAN_THANH: 'purple',
  DA_NOP: 'info', CAN_CHINH_SUA: 'warning', SAP_MO: 'warning', DANG_MO_DANG_KY: 'success',
  CHO_BAT_DAU: 'purple', DA_KET_THUC: 'neutral', SUBMITTED: 'success', DRAFT: 'neutral',
}
const labels = { ...periodLabels, ...reportLabels, ...registrationLabels, ...reviewLabels, ...documentLabels, ...evaluationLabels }

export default function StatusBadge({ status, label }) {
  return <Badge tone={tones[status] || 'neutral'}>{label || labels[status] || 'Chưa có dữ liệu'}</Badge>
}
