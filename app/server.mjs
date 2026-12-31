import { createServer } from 'node:http';
import { readFileSync } from 'node:fs';
import { hostname } from 'node:os';
const page = readFileSync(new URL('./index.html', import.meta.url));

export function createApp(revision = process.env.REVISION || 'local') {
  let ready = true;
  const server = createServer((req, res) => {
    const json = (code, data) => res.writeHead(code, {'content-type':'application/json','cache-control':'no-store'}).end(JSON.stringify(data));
    if (req.method !== 'GET') return json(405, {error:'GET only'});
    switch (req.url) {
      case '/healthz': return json(200, {alive:true});
      case '/readyz': return json(ready ? 200 : 503, {ready});
      case '/api/release': return json(200, {revision, pod:hostname(), uptime:Math.floor(process.uptime()), ready});
      case '/': return res.writeHead(200,{'content-type':'text/html; charset=utf-8','cache-control':'no-store'}).end(page);
      default: return json(404,{error:'No such route'});
    }
  });
  server.drain = () => { ready = false; };
  return server;
}
