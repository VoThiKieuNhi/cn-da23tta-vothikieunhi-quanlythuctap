import api from './api'
export const getDocuments=async(params={},signal)=>(await api.get('/student/documents',{params,signal})).data.data
export const getDocumentSubmissions=async(signal)=>(await api.get('/student/documents/submissions',{signal})).data.data
export async function submitDocument(form){const {data}=await api.post('/student/documents/submissions',form);return data}
export async function downloadPrivateDocument(kind,id,name){const {data}=await api.get(`/student/documents/${kind}/${id}/download`,{responseType:'blob'});const url=URL.createObjectURL(data);const a=document.createElement('a');a.href=url;a.download=name||'tai-lieu';document.body.appendChild(a);a.click();a.remove();window.setTimeout(()=>URL.revokeObjectURL(url),1000)}
