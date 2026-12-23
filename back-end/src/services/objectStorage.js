const enabled = Boolean(process.env.SUPABASE_URL && process.env.SUPABASE_SERVICE_ROLE_KEY);
const baseUrl = (process.env.SUPABASE_URL || '').replace(/\/+$/, '');
const bucket = process.env.SUPABASE_STORAGE_BUCKET || 'internship-files';
const key = process.env.SUPABASE_SERVICE_ROLE_KEY;

function assertProductionStorage() {
  if (process.env.NODE_ENV === 'production' && (!process.env.SUPABASE_URL || !process.env.SUPABASE_SERVICE_ROLE_KEY)) {
    throw new Error('Persistent object storage must be configured in production.');
  }
  if (Boolean(process.env.SUPABASE_URL) !== Boolean(process.env.SUPABASE_SERVICE_ROLE_KEY)) {
    throw new Error('Both Supabase Storage settings must be provided together.');
  }
}

function endpoint(objectPath) {
  const safePath = String(objectPath).split('/').map(encodeURIComponent).join('/');
  return `${baseUrl}/storage/v1/object/${encodeURIComponent(bucket)}/${safePath}`;
}

async function request(url, options) {
  const response = await fetch(url, {
    ...options,
    headers: {
      apikey: key,
      Authorization: `Bearer ${key}`,
      ...options.headers,
    },
  });
  if (!response.ok) {
    const error = new Error(`Object storage request failed (${response.status}).`);
    error.code = response.status === 404 ? 'ENOENT' : 'OBJECT_STORAGE_ERROR';
    throw error;
  }
  return response;
}

async function put(objectPath, buffer, contentType) {
  if (!enabled) return false;
  await request(endpoint(objectPath), {
    method: 'POST',
    headers: { 'Content-Type': contentType, 'x-upsert': 'false' },
    body: buffer,
  });
  return true;
}

async function get(objectPath) {
  if (!enabled) return null;
  const response = await request(endpoint(objectPath), { method: 'GET' });
  return Buffer.from(await response.arrayBuffer());
}

async function remove(objectPath) {
  if (!enabled) return false;
  const response = await fetch(`${baseUrl}/storage/v1/object/${encodeURIComponent(bucket)}`, {
    method: 'DELETE',
    headers: {
      apikey: key,
      Authorization: `Bearer ${key}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ prefixes: [objectPath] }),
  });
  if (!response.ok && response.status !== 404) {
    const error = new Error(`Object storage delete failed (${response.status}).`);
    error.code = 'OBJECT_STORAGE_ERROR';
    throw error;
  }
  return true;
}

module.exports = { enabled, assertProductionStorage, put, get, remove };
