import test from 'node:test';
import assert from 'node:assert/strict';
import { createApp } from './app/server.mjs';
test('serve a release, withdraw from routing and keep liveness during drain', async t => {
  const server = createApp('abc123');
  await new Promise(resolve => server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const get = path => fetch('http://127.0.0.1:'+server.address().port+path);
  assert.match(await (await get('/')).text(),/Release monitor/);
  assert.equal((await (await get('/api/release')).json()).revision,'abc123');
  assert.equal((await get('/readyz')).status,200);
  server.drain();
  assert.equal((await get('/readyz')).status,503);
  assert.equal((await get('/healthz')).status,200);
  assert.equal((await get('/missing')).status,404);
});
