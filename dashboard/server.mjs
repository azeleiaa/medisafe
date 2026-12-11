#!/usr/bin/env node
// Dashboard builder - Node murni, port dari env PORT default 4000, root dari --project
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import { execFile } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const args = process.argv.slice(2);
let project = process.cwd();
for (let i = 0; i < args.length; i++) {
  if (args[i] === '--project' && args[i + 1]) project = path.resolve(args[i + 1]);
}
const PORT = Number(process.env.PORT || 4000);
const here = path.dirname(fileURLToPath(import.meta.url));

const MIME = { '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.json': 'application/json', '.png': 'image/png', '.jpg': 'image/jpeg', '.pdf': 'application/pdf', '.md': 'text/markdown; charset=utf-8', '.log': 'text/plain; charset=utf-8', '.yaml': 'text/plain; charset=utf-8', '.txt': 'text/plain; charset=utf-8' };
const ALLOWED = ['.builder/artifacts', '.builder/logs', 'design', 'promo', 'docs'];

function safeFile(urlPath) {
  const rel = decodeURIComponent(urlPath.replace(/^\/files\//, ''));
  const abs = path.resolve(project, rel);
  if (!ALLOWED.some((a) => abs === path.resolve(project, a) || abs.startsWith(path.resolve(project, a) + path.sep))) return null;
  if (!fs.existsSync(abs) || !fs.statSync(abs).isFile()) return null;
  return abs;
}

function readStatus() {
  try {
    const s = JSON.parse(fs.readFileSync(path.join(project, '.builder', 'status.json'), 'utf8'));
    let events = [];
    try {
      const raw = fs.readFileSync(path.join(project, '.builder', 'events.jsonl'), 'utf8').trim().split('\n').filter(Boolean);
      events = raw.slice(-300).map((l) => { try { return JSON.parse(l); } catch { return null; } }).filter(Boolean);
    } catch {}
    return { status: s, events };
  } catch (e) { return { status: null, events: [], error: String(e) }; }
}

const sseClients = new Set();
function broadcast(area) {
  const msg = `event: update\ndata: ${JSON.stringify({ areas: Array.isArray(area) ? area : [area], t: new Date().toISOString() })}\n\n`;
  for (const res of sseClients) { try { res.write(msg); } catch {} }
}

let debounce = null;
function watchRecursive(dir, onChange) {
  try {
    if (!fs.existsSync(dir)) return;
    fs.watch(dir, { recursive: true }, (ev, name) => {
      const full = name ? path.join(dir, name) : dir;
      if (full.includes('artifacts' + path.sep + 'live')) return;
      onChange(full);
    });
    for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
      if (e.isDirectory() && e.name !== 'live' && e.name !== 'node_modules' && !e.name.startsWith('.git')) {
        // recursive:true already covers subdirs on Windows; no-op
      }
    }
  } catch {}
}

const server = http.createServer((req, res) => {
  const u = new URL(req.url, 'http://localhost');
  if (u.pathname === '/') {
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    fs.createReadStream(path.join(here, 'index.html')).pipe(res);
    return;
  }
  if (u.pathname === '/api/status') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify(readStatus()));
    return;
  }
  if (u.pathname === '/api/log') {
    const p = u.searchParams.get('path') || '';
    const lines = Number(u.searchParams.get('lines') || 300);
    const abs = path.resolve(project, p);
    const allowedDir = path.resolve(project, '.builder', 'logs');
    if (!abs.startsWith(allowedDir + path.sep) && abs !== allowedDir) {
      res.writeHead(403, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'forbidden' }));
      return;
    }
    try {
      const raw = fs.readFileSync(abs, 'utf8').split('\n');
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ path: p, lines: raw.slice(-lines).join('\n') }));
    } catch (e) {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ path: p, lines: `(belum ada log: ${p})` }));
    }
    return;
  }
  if (u.pathname === '/api/git') {
    execFile('git', ['log', '-n', '30', '--date=iso', '--pretty=format:%h|%ad|%s', '--name-status'], { cwd: project }, (err, stdout) => {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      if (err) { res.end(JSON.stringify({ commits: [] })); return; }
      res.end(JSON.stringify({ commits: stdout.split('\n') }));
    });
    return;
  }
  if (u.pathname === '/events') {
    res.writeHead(200, { 'Content-Type': 'text/event-stream', 'Cache-Control': 'no-cache', Connection: 'keep-alive', 'Access-Control-Allow-Origin': '*' });
    res.write(': connected\n\n');
    sseClients.add(res);
    const hb = setInterval(() => { try { res.write(': hb\n\n'); } catch {} }, 15000);
    req.on('close', () => { clearInterval(hb); sseClients.delete(res); });
    return;
  }
  if (u.pathname.startsWith('/files/')) {
    const abs = safeFile(u.pathname);
    if (!abs) { res.writeHead(404); res.end('not found'); return; }
    const ext = path.extname(abs).toLowerCase();
    res.writeHead(200, { 'Content-Type': MIME[ext] || 'application/octet-stream' });
    fs.createReadStream(abs).pipe(res);
    return;
  }
  res.writeHead(404); res.end('not found');
});

for (const d of ['.builder', 'design', 'promo', 'docs']) watchRecursive(path.join(project, d), (full) => {
  let area = 'status';
  if (full.includes('design')) area = 'design';
  else if (full.includes('promo')) area = 'promo';
  else if (full.includes('docs')) area = 'docs';
  else if (full.endsWith('.log')) area = 'log';
  clearTimeout(debounce);
  debounce = setTimeout(() => broadcast(area), 300);
});

server.listen(PORT, () => console.log(`builder dashboard: http://localhost:${PORT} project=${project}`));
