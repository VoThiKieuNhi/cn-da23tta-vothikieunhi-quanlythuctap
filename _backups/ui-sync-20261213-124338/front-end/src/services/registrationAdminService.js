import api from './api'
const path = '/admin/registrations'
export const getRegistrations = async (params, signal) => (await api.get(path, { params, signal })).data
export const getRegistrationById = async (id, signal) => (await api.get(`${path}/${id}`, { signal })).data.data
export const approveRegistration = async id => (await api.put(`${path}/${id}/approve`)).data
export const rejectRegistration = async (id, lyDo) => (await api.put(`${path}/${id}/reject`, { lyDo })).data
export const reviewSelfFound = async (id, trangThai, lyDo) => (await api.patch(`${path}/${id}/self-review`, { trangThai, lyDo })).data
export const verifySelfFoundCompany = async (id, data) => (await api.put(`${path}/${id}/verify-company`, data)).data
export async function downloadAcceptance(id, name = 'giay-tiep-nhan') { const { data } = await api.get(`${path}/${id}/acceptance`, { responseType: 'blob' }); const url = URL.createObjectURL(data); const a = document.createElement('a'); a.href = url; a.download = name; a.click(); URL.revokeObjectURL(url) }
