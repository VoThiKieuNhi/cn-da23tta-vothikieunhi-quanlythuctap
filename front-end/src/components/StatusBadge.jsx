import Badge from './ui/Badge'
import { registrationLabels, reportLabels, periodLabels } from '../utils/statusLabels'

const tones = { CHO_DUYET: 'warning', DA_DUYET: 'success', TU_CHOI: 'danger', DANG_THUC_TAP: 'info', HOAN_THANH: 'purple', DA_NOP: 'info', CAN_CHINH_SUA: 'warning', SAP_MO: 'warning', DANG_MO_DANG_KY: 'success', CHO_BAT_DAU: 'purple', DA_KET_THUC: 'neutral' }
const labels = { ...periodLabels, ...reportLabels, ...registrationLabels }

export default function StatusBadge({ status, label }) {
  return <Badge tone={tones[status] || 'neutral'}>{label || labels[status] || 'Chưa có dữ liệu'}</Badge>
}
