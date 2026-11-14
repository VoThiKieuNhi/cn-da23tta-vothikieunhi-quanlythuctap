import api from './api'
function responseData(response) {
  const data = response.data
  if (!Number.isInteger(data?.unreadCount) || data.unreadCount < 0 || !Array.isArray(data.items)) {
    throw new Error('Response thông báo không đúng định dạng. Kiểm tra backend đang chạy và VITE_API_URL.')
  }
  return data
}
export const getNotifications = signal => api.get('/admin/notifications', { signal }).then(responseData).catch(error => {
  const safe = value => {
    let message = String(value || '')
    const token = localStorage.getItem('accessToken')
    if (token) message = message.split(token).join('[REDACTED]')
    return message.replace(/eyJ[A-Za-z0-9_-]*\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+/g, '[REDACTED]')
  }
  if (import.meta.env.DEV && error.code !== 'ERR_CANCELED') console.error('ADMIN NOTIFICATION REQUEST ERROR:', {
    url: api.getUri({ url: '/admin/notifications' }),
    status: error.response?.status,
    code: error.code,
    message: safe(error.message),
    response: typeof error.response?.data?.message === 'string' ? safe(error.response.data.message) : 'Không có JSON message',
  })
  throw error
})
export const readNotification = id => api.patch(`/admin/notifications/${encodeURIComponent(id)}/read`).then(responseData)
export const readAllNotifications = () => api.patch('/admin/notifications/read-all').then(responseData)
