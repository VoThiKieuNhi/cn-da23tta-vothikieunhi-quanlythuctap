import Modal from './Modal'
import Button from './Button'
import Icon from './Icon'

/** Hộp thoại xác nhận thao tác. tone: danger | primary */
export default function ConfirmDialog({ title = 'Xác nhận thao tác', message, confirmLabel = 'Xác nhận', cancelLabel = 'Hủy', tone = 'primary', busy = false, onConfirm, onCancel }) {
  return <Modal title={title} size="sm" busy={busy} onClose={onCancel}
    footer={<><Button variant="secondary" disabled={busy} onClick={onCancel}>{cancelLabel}</Button><Button variant={tone === 'danger' ? 'danger' : 'primary'} loading={busy} onClick={onConfirm}>{confirmLabel}</Button></>}>
    <div className="ui-confirm"><span className={`ui-confirm-icon is-${tone}`}><Icon name={tone === 'danger' ? 'exclamation-triangle' : 'info-circle'} size={22} /></span><div>{message}</div></div>
  </Modal>
}
