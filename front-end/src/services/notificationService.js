import api from './api'

const unwrap = response => response.data
export const getNotifications = signal => api.get('/notifications', { signal }).then(unwrap)
export const markNotificationRead = id => api.patch(`/notifications/${encodeURIComponent(id)}/read`).then(unwrap)
export const markAllNotificationsRead = () => api.patch('/notifications/read-all').then(unwrap)
