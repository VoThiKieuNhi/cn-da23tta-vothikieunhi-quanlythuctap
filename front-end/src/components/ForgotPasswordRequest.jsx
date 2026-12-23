import { useState } from 'react'
import api from '../services/api'
import { Button, Icon, Input, Modal } from './ui'
import { isValidEmail } from '../utils/validators'

export default function ForgotPasswordRequest({ initialEmail = '', onClose }) {
  const [email, setEmail] = useState(initialEmail)
  const [error, setError] = useState('')
  const [sent, setSent] = useState(false)
  const [sentMessage, setSentMessage] = useState('')
  const [busy, setBusy] = useState(false)

  async function submit(event) {
    event.preventDefault()
    const normalized = email.trim().toLowerCase()
    if (!isValidEmail(normalized)) { setError('Vui lòng nhập địa chỉ email hợp lệ.'); return }
    setBusy(true); setError('')
    try {
      const { data } = await api.post('/auth/forgot-password-request', { email: normalized })
      setSentMessage(data.message || 'Nếu email tồn tại trong hệ thống, yêu cầu sẽ được ghi nhận.')
      setSent(true)
    } catch (requestError) {
      const status = requestError.response?.status
      if (status === 409) setError('Bạn đã có yêu cầu đặt lại mật khẩu đang chờ xử lý.')
      else if (status === 429) { setSentMessage('Nếu email tồn tại trong hệ thống, yêu cầu sẽ được ghi nhận.'); setSent(true) }
      else { setSentMessage('Nếu email tồn tại trong hệ thống, yêu cầu sẽ được ghi nhận.'); setSent(true) }
    } finally { setBusy(false) }
  }

  return <Modal title="Quên mật khẩu?" eyebrow="Hỗ trợ tài khoản" onClose={onClose} busy={busy}
    footer={sent ? <Button onClick={onClose}>Đóng</Button> : <><Button variant="secondary" onClick={onClose} disabled={busy}>Hủy</Button><Button type="submit" form="forgot-password-form" loading={busy}>Gửi yêu cầu</Button></>}>
    {sent ? <div className="forgot-success" role="status"><Icon name="check-circle" size={24} /><p>{sentMessage}</p></div> : <form id="forgot-password-form" onSubmit={submit} noValidate>
      <p>Nhập email tài khoản sinh viên, giảng viên hoặc cán bộ doanh nghiệp. Quản trị viên sẽ tiếp nhận yêu cầu.</p>
      <Input label="Email tài khoản" icon="envelope" type="email" autoComplete="email" placeholder="Nhập địa chỉ email" value={email} onChange={event => { setEmail(event.target.value); setError('') }} disabled={busy} error={error} />
      {error && <p className="forgot-inline-error" role="alert">{error}</p>}
      <p className="forgot-privacy">Nếu email không tồn tại hoặc tài khoản không hoạt động, hệ thống không tiết lộ trạng thái tài khoản.</p>
    </form>}
  </Modal>
}
