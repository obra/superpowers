/**
 * File-error survival tests for the brainstorm server.
 *
 * A file read that fails inside a request must answer with an error response
 * and leave the server running. A failed click write or event-file cleanup
 * must leave it running too, and a failed shutdown write must not change its
 * exit code. Each case starts its own server in a fresh session folder so a
 * broken file or folder cannot leak into another case.
 */

const { spawn } = require('child_process');
const http = require('http');
const WebSocket = require('ws');
const fs = require('fs');
const os = require('os');
const path = require('path');
const assert = require('assert');

const SERVER_PATH = path.join(__dirname, '../../skills/brainstorming/scripts/server.cjs');
const STALE_SESSION_HINT = "If it doesn't, ask your coding agent to check the companion.";

function sleep(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

async function waitFor(condition, message, timeoutMs = 5000) {
  const deadline = Date.now() + timeoutMs;
  while (!condition()) {
    if (Date.now() > deadline) throw new Error(message);
    await sleep(25);
  }
}

function startServer(extraEnv = {}) {
  const sessionDir = fs.mkdtempSync(path.join(os.tmpdir(), 'brainstorm-file-errors-'));
  const contentDir = path.join(sessionDir, 'content');
  const stateDir = path.join(sessionDir, 'state');
  // No BRAINSTORM_TOKEN or BRAINSTORM_PORT: with an explicit token the server
  // refuses its port fallback, so a taken random port would fail the case.
  // The server's own key is read back from its start-up line instead.
  const env = { ...process.env, BRAINSTORM_DIR: sessionDir, ...extraEnv };
  delete env.BRAINSTORM_PORT;
  delete env.BRAINSTORM_TOKEN;
  const child = spawn('node', [SERVER_PATH], { env });
  let stdout = '';
  let stderrText = '';
  child.stdout.on('data', data => { stdout += data.toString(); });
  child.stderr.on('data', data => { stderrText += data.toString(); });
  const server = { child, port: null, key: null, sessionDir, contentDir, stateDir, stderr: () => stderrText };

  return new Promise((resolve, reject) => {
    const deadline = Date.now() + 5000;
    const fail = message => {
      clearInterval(poll);
      stop(server).then(() => reject(new Error(message)), reject);
    };
    const poll = setInterval(() => {
      const line = stdout.split('\n').find(l => l.includes('server-started'));
      if (line && fs.existsSync(path.join(stateDir, 'server-info'))) {
        clearInterval(poll);
        const info = JSON.parse(line);
        server.port = info.port;
        server.key = new URL(info.url).searchParams.get('key');
        resolve(server);
      } else if (!stillRunning(child)) {
        fail(`Server exited before it started. stderr: ${stderrText}`);
      } else if (Date.now() > deadline) {
        fail(`Server didn't start. stderr: ${stderrText}`);
      }
    }, 25);
  });
}

// Sends the session key as a cookie when one is given; the in-process cases
// talk to a bare http server that needs none.
function get(port, pathname, key) {
  return new Promise((resolve, reject) => {
    const headers = key ? { Cookie: `brainstorm-key-${port}=${key}` } : {};
    http.get({ hostname: '127.0.0.1', port, path: pathname, headers }, res => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => resolve({ status: res.statusCode, headers: res.headers, body: data }));
    }).on('error', reject);
  });
}

function openSocket(port, key) {
  const ws = new WebSocket(`ws://localhost:${port}/?key=${key}`);
  return new Promise((resolve, reject) => {
    ws.on('open', () => resolve(ws));
    ws.on('error', reject);
  });
}

// Runs a bare http server with the given handler in this process, capturing
// console.error so the expected "Request failed" lines are asserted, not printed.
async function withInProcessServer(handler, run) {
  const logged = [];
  const realError = console.error;
  console.error = (...args) => logged.push(args.join(' '));
  const server = http.createServer(handler);
  try {
    await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
    await run(server.address().port, logged);
  } finally {
    console.error = realError;
    await new Promise(resolve => server.close(resolve));
  }
}

function stillRunning(child) {
  return child.exitCode === null && child.signalCode === null;
}

// Resolves on 'close', which fires after the child's stdio is fully read,
// so the captured stderr is complete when this resolves.
function exitCode(child, timeoutMs = 5000) {
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error(`process did not exit within ${timeoutMs}ms`)), timeoutMs);
    child.once('close', code => {
      clearTimeout(timer);
      resolve(code);
    });
  });
}

async function stop(server) {
  if (stillRunning(server.child)) {
    const exited = new Promise(resolve => server.child.once('exit', resolve));
    server.child.kill();
    await exited;
  }
  for (const dir of [server.sessionDir, server.contentDir, server.stateDir]) {
    try { fs.chmodSync(dir, 0o755); } catch (e) { /* already gone */ }
  }
  fs.rmSync(server.sessionDir, { recursive: true, force: true, maxRetries: 5 });
}

class SkipTest extends Error {
  constructor(message) {
    super(message);
    this.skip = true;
  }
}

function skip(message) {
  throw new SkipTest(message);
}

function posixOnly() {
  if (process.platform === 'win32') skip('needs POSIX file permissions');
  if (process.getuid && process.getuid() === 0) skip('running as root');
}

let passed = 0;
let failed = 0;
let skipped = 0;

function test(name, fn) {
  return fn().then(() => {
    console.log(`  PASS: ${name}`);
    passed++;
  }).catch(e => {
    if (e.skip) {
      console.log(`  SKIP: ${name}`);
      console.log(`    ${e.message}`);
      skipped++;
      return;
    }
    console.log(`  FAIL: ${name}`);
    console.log(`    ${e.message}`);
    failed++;
  });
}

async function runTests() {
  console.log('\n--- Request File Errors ---');

  await test('GET / answers 500 with the helper script when the newest screen cannot be read', async () => {
    posixOnly();
    const s = await startServer();
    try {
      const screen = path.join(s.contentDir, 'locked.html');
      fs.writeFileSync(screen, '<h2>Locked Screen Body</h2>');
      fs.chmodSync(screen, 0o000);
      const res = await get(s.port, '/', s.key);
      assert.strictEqual(res.status, 500);
      assert(res.body.includes("Couldn't load this screen"));
      assert(res.body.includes(STALE_SESSION_HINT), 'error page must say what to do if no screen arrives');
      assert(res.body.includes('WebSocket'), 'error page must carry the helper script');
      assert.strictEqual(res.headers['x-frame-options'], 'DENY');
      assert.strictEqual(res.headers['cache-control'], 'no-store');
      assert(!res.body.includes(s.contentDir), 'no file path in the page');
      assert(!res.body.includes('EACCES'), 'no error text in the page');
      await waitFor(() => s.stderr().includes('Request failed: GET /'), 'no log line for the failed read');
      fs.chmodSync(screen, 0o644);
      const again = await get(s.port, '/', s.key);
      assert.strictEqual(again.status, 200);
      assert(again.body.includes('Locked Screen Body'));
      assert(stillRunning(s.child));
    } finally { await stop(s); }
  });

  await test('GET /files/<name> answers 500, not 200, when the asset cannot be read', async () => {
    posixOnly();
    const s = await startServer();
    try {
      const asset = path.join(s.contentDir, 'asset.txt');
      fs.writeFileSync(asset, 'asset body');
      fs.chmodSync(asset, 0o000);
      const res = await get(s.port, '/files/asset.txt', s.key);
      assert.strictEqual(res.status, 500);
      assert.strictEqual(res.body, 'Internal error');
      assert.strictEqual(res.headers['x-frame-options'], 'DENY');
      await waitFor(() => s.stderr().includes('Request failed: GET /files/asset.txt'), 'no log line for the failed read');
      const again = await get(s.port, '/', s.key);
      assert.strictEqual(again.status, 200);
      assert(stillRunning(s.child));
    } finally { await stop(s); }
  });

  await test('GET / answers 500 and the server stays up when the content folder is gone', async () => {
    const s = await startServer();
    try {
      try { fs.rmSync(s.contentDir, { recursive: true, force: true }); }
      catch (e) { skip(`cannot remove a watched folder on this platform: ${e.code}`); }
      if (fs.existsSync(s.contentDir)) skip('the watched folder is still present after removal on this platform');
      const first = await get(s.port, '/', s.key);
      assert.strictEqual(first.status, 500);
      assert(first.body.includes("Couldn't load this screen"));
      assert(first.body.includes(STALE_SESSION_HINT), 'error page must say what to do if no screen arrives');
      const second = await get(s.port, '/', s.key);
      assert.strictEqual(second.status, 500);
      await waitFor(() => s.stderr().includes('Request failed: GET /'), 'no log line for the failed read');
      assert(stillRunning(s.child));
    } finally { await stop(s); }
  });

  await test('respondWithRequestError ends a response whose headers were already sent', async () => {
    const { respondWithRequestError } = require(SERVER_PATH);
    assert.strictEqual(typeof respondWithRequestError, 'function', 'server.cjs must export respondWithRequestError');
    await withInProcessServer((req, res) => {
      res.writeHead(200, { 'Content-Type': 'text/plain' });
      respondWithRequestError(req, res, new Error('boom'));
    }, async (port, logged) => {
      const first = await get(port, '/files/x');
      assert.strictEqual(first.status, 200);
      assert.strictEqual(first.body, '');
      const second = await get(port, '/files/x');
      assert.strictEqual(second.status, 200);
      assert(logged.some(line => line.includes('Request failed: GET /files/x: boom')));
    });
  });

  await test('respondWithRequestError answers GET / with the screen error page and the helper script', async () => {
    const { respondWithRequestError } = require(SERVER_PATH);
    await withInProcessServer((req, res) => {
      respondWithRequestError(req, res, new Error('boom'));
    }, async (port, logged) => {
      const res = await get(port, '/');
      assert.strictEqual(res.status, 500);
      assert(res.body.includes("Couldn't load this screen"));
      assert(res.body.includes('WebSocket'), 'error page must carry the helper script');
      assert.strictEqual(res.headers['x-frame-options'], 'DENY');
      assert.strictEqual(res.headers['cache-control'], 'no-store');
      assert(!res.body.includes('boom'), 'no error text in the page');
      assert(logged.some(line => line.includes('Request failed: GET /: boom')));
    });
  });

  await test('respondWithRequestError answers other requests with a plain 500', async () => {
    const { respondWithRequestError } = require(SERVER_PATH);
    await withInProcessServer((req, res) => {
      respondWithRequestError(req, res, new Error('boom'));
    }, async (port, logged) => {
      const res = await get(port, '/files/x');
      assert.strictEqual(res.status, 500);
      assert.strictEqual(res.body, 'Internal error');
      assert.strictEqual(res.headers['x-frame-options'], 'DENY');
      assert(!res.body.includes('boom'), 'no error text in the response');
      assert(logged.some(line => line.includes('Request failed: GET /files/x: boom')));
    });
  });

  console.log('\n--- File Errors Outside Requests ---');

  await test('a choice sent after the state folder is gone does not stop the server', async () => {
    const s = await startServer();
    try {
      const ws = await openSocket(s.port, s.key);
      fs.rmSync(s.stateDir, { recursive: true, force: true });
      ws.send(JSON.stringify({ type: 'choice', choice: 'a' }));
      await waitFor(() => s.stderr().includes('Failed to record choice:'), 'no log line for the failed write');
      assert(stillRunning(s.child));
      const res = await get(s.port, '/', s.key);
      assert.strictEqual(res.status, 200);
      ws.close();
    } finally { await stop(s); }
  });

  await test('a new screen still reloads the tab when the events file cannot be removed', async () => {
    posixOnly();
    const s = await startServer();
    try {
      const ws = await openSocket(s.port, s.key);
      const messages = [];
      ws.on('message', data => messages.push(JSON.parse(data.toString())));
      fs.writeFileSync(path.join(s.stateDir, 'events'), '{"choice":"a"}\n');
      fs.chmodSync(s.stateDir, 0o555);
      fs.writeFileSync(path.join(s.contentDir, 'next.html'), '<h2>Next</h2>');
      await waitFor(() => messages.some(m => m.type === 'reload'), 'no reload reached the tab');
      await waitFor(() => s.stderr().includes('Failed to clear events:'), 'no log line for the failed cleanup');
      assert(stillRunning(s.child));
      ws.close();
    } finally { fs.chmodSync(s.stateDir, 0o755); await stop(s); }
  });

  await test('shutdown exits 0 when the state folder is gone', async () => {
    const s = await startServer({ BRAINSTORM_IDLE_TIMEOUT_MS: '500', BRAINSTORM_LIFECYCLE_CHECK_MS: '100' });
    try {
      fs.rmSync(s.stateDir, { recursive: true, force: true });
      const code = await exitCode(s.child);
      assert.strictEqual(code, 0);
      assert(s.stderr().includes('Shutdown could not update state files:'));
    } finally { await stop(s); }
  });

  console.log(`\n--- Results: ${passed} passed, ${failed} failed, ${skipped} skipped ---`);
  if (failed > 0) process.exitCode = 1;
}

runTests().catch(err => {
  console.error('Test failed:', err);
  process.exit(1);
});
