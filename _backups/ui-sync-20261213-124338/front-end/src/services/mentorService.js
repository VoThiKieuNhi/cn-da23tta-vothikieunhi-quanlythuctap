import api from './api'
export const getMentorStudents = async signal => (await api.get('/mentor/students', { signal })).data.data
export const getMentorProgress = async (registrationId, signal) => (await api.get(`/mentor/students/${registrationId}/progress`, { signal })).data.data
export const saveMentorProgressComment = async (registrationId, progressId, nhanXet) => (await api.put(`/mentor/students/${registrationId}/progress/${progressId}/comment`, { nhanXet })).data
export const getMentorEvaluation = async (registrationId, signal) => (await api.get(`/mentor/students/${registrationId}/evaluation`, { signal })).data.data
export const saveMentorEvaluation = async (registrationId, data, submit = false) => (await api.request({ method: submit ? 'post' : 'put', url: `/mentor/students/${registrationId}/evaluation`, data })).data
export const getPublishedMentorEvaluation = async signal => (await api.get('/student/mentor-evaluation', { signal })).data.data
