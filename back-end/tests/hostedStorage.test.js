const test = require('node:test');
const assert = require('node:assert/strict');

process.env.SUPABASE_URL = 'https://project.example.supabase.co';
process.env.SUPABASE_SERVICE_ROLE_KEY = 'test-service-key';
process.env.SUPABASE_STORAGE_BUCKET = 'private-files';
const storage = require('../src/services/objectStorage');

test('hosted storage uploads, reads and removes objects using the private service API', async () => {
  const originalFetch = global.fetch;
  const calls = [];
  global.fetch = async (url, options) => {
    calls.push({ url: String(url), options });
    if (options.method === 'GET') return new Response(Buffer.from('file bytes'));
    return new Response('{}', { status: 200 });
  };
  try {
    const data = Buffer.from('file bytes');
    assert.equal(await storage.put('reports/report_4_1_aabbccdd-aabb-ccdd-aabb-ccddeeff0011.pdf', data, 'application/pdf'), true);
    assert.deepEqual(await storage.get('reports/report_4_1_aabbccdd-aabb-ccdd-aabb-ccddeeff0011.pdf'), data);
    assert.equal(await storage.remove('reports/report_4_1_aabbccdd-aabb-ccdd-aabb-ccddeeff0011.pdf'), true);
    assert.equal(calls.length, 3);
    assert.ok(calls.every(call => call.options.headers.Authorization === 'Bearer test-service-key'));
    assert.match(calls[0].url, /private-files\/reports\/report_4_1_/);
    assert.equal(calls[2].options.method, 'DELETE');
  } finally { global.fetch = originalFetch; }
});

test('production refuses to run with ephemeral local upload storage', () => {
  const previous = process.env.NODE_ENV;
  process.env.NODE_ENV = 'production';
  const oldUrl = process.env.SUPABASE_URL;
  const oldKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
  delete process.env.SUPABASE_URL;
  delete process.env.SUPABASE_SERVICE_ROLE_KEY;
  try { assert.throws(() => storage.assertProductionStorage(), /Persistent object storage/); }
  finally {
    process.env.NODE_ENV = previous;
    if (oldUrl === undefined) delete process.env.SUPABASE_URL; else process.env.SUPABASE_URL = oldUrl;
    if (oldKey === undefined) delete process.env.SUPABASE_SERVICE_ROLE_KEY; else process.env.SUPABASE_SERVICE_ROLE_KEY = oldKey;
  }
});

test('hosted sample seeding requires an explicit remote target opt-in', () => {
  const seed = require('../scripts/seed-realistic-dataset');
  const previousFlag = process.env.HOSTED_DEMO_SEED;
  const previousUrl = process.env.DATABASE_URL;
  try {
    process.env.HOSTED_DEMO_SEED = 'true';
    process.env.DATABASE_URL = 'postgres://demo:secret@db.example.supabase.co:5432/postgres';
    assert.equal(seed.isExplicitHostedDemoTarget({ name: 'postgres' }), true);
    process.env.DATABASE_URL = 'postgres://demo:secret@localhost:5432/postgres';
    assert.equal(seed.isExplicitHostedDemoTarget({ name: 'postgres' }), false);
    process.env.HOSTED_DEMO_SEED = 'false';
    process.env.DATABASE_URL = 'postgres://demo:secret@db.example.supabase.co:5432/postgres';
    assert.equal(seed.isExplicitHostedDemoTarget({ name: 'postgres' }), false);
  } finally {
    if (previousFlag === undefined) delete process.env.HOSTED_DEMO_SEED; else process.env.HOSTED_DEMO_SEED = previousFlag;
    if (previousUrl === undefined) delete process.env.DATABASE_URL; else process.env.DATABASE_URL = previousUrl;
  }
});
