import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import test from 'node:test';

const __dirname = dirname(fileURLToPath(import.meta.url));
const repoRoot = resolve(__dirname, '../..');
const packageJsonPath = resolve(repoRoot, 'package.json');
const extensionPath = resolve(repoRoot, '.pi/extensions/superpowers.ts');
const piToolsPath = resolve(repoRoot, 'skills/using-superpowers/references/pi-tools.md');
const leadingSystem = { role: 'system', content: '', sections: { instructions: 'Initial instructions' }, timestamp: 0 };

async function readPackageJson() {
  return JSON.parse(await readFile(packageJsonPath, 'utf8'));
}

async function loadExtension() {
  const handlers = new Map();
  const pi = {
    on(event, handler) {
      if (!handlers.has(event)) handlers.set(event, []);
      handlers.get(event).push(handler);
    },
  };
  const mod = await import(pathToFileURL(extensionPath).href + `?cachebust=${Date.now()}-${Math.random()}`);
  mod.default(pi);
  return { handlers };
}

function firstHandler(handlers, event) {
  const eventHandlers = handlers.get(event) ?? [];
  assert.equal(eventHandlers.length, 1, `expected one ${event} handler`);
  return eventHandlers[0];
}

// Fire an event the way pi does: every registered handler runs, and an event
// the extension does not subscribe to is a no-op.
async function emit(handlers, event, payload) {
  for (const handler of handlers.get(event) ?? []) {
    await handler({ type: event, ...payload }, {});
  }
}

function textOf(message) {
  if (typeof message.content === 'string') return message.content;
  return message.content
    .filter((part) => part.type === 'text')
    .map((part) => part.text)
    .join('\n');
}

test('package.json declares a pi package with skills and extension resources', async () => {
  const pkg = await readPackageJson();

  assert.equal(pkg.name, 'superpowers');
  assert.ok(pkg.keywords.includes('pi-package'));
  assert.deepEqual(pkg.pi.skills, ['./skills']);
  assert.deepEqual(pkg.pi.extensions, ['./.pi/extensions/superpowers.ts']);
});

test('extension leaves package skill discovery to Pi and registers lifecycle hooks', async () => {
  const { handlers } = await loadExtension();

  assert.equal((handlers.get('resources_discover') ?? []).length, 0, 'extension must not bypass package skill filters');
  for (const event of ['session_start', 'session_compact', 'context_with_system']) {
    assert.equal((handlers.get(event) ?? []).length, 1, `missing ${event} handler`);
  }
  assert.equal((handlers.get('context') ?? []).length, 0, 'context would fold system updates into the leading message');
  assert.equal((handlers.get('session_before_compact') ?? []).length, 0);
});

test('bootstrap preserves the leading system message and later updates in place', async () => {
  const { handlers } = await loadExtension();
  const context = firstHandler(handlers, 'context_with_system');

  await emit(handlers, 'session_start', { reason: 'startup' });

  const history = [
    { role: 'user', content: [{ type: 'text', text: 'First prompt' }], timestamp: 1 },
    { role: 'assistant', content: [{ type: 'text', text: 'First reply' }], timestamp: 2 },
    { role: 'system', content: '', sections: { instructions: 'Updated instructions' }, timestamp: 3 },
    { role: 'user', content: [{ type: 'text', text: 'Second prompt' }], timestamp: 4 },
  ];
  const result = await context({ type: 'context_with_system', messages: [leadingSystem, ...history] }, {});
  const [system, bootstrap, ...retainedHistory] = result.messages;

  assert.equal(system, leadingSystem);
  assert.equal(bootstrap.role, 'user');
  assert.match(textOf(bootstrap), /You have superpowers/);
  assert.match(textOf(bootstrap), /Pi tool mapping/);
  assert.deepEqual(retainedHistory, history);

  const alreadyInjected = await context({ type: 'context_with_system', messages: result.messages }, {});
  assert.equal(alreadyInjected, undefined, 'bootstrap should not duplicate when already present');
});

// Pi sends the injected message to the provider but does not store it in
// session history, so every request still needs the bootstrap (#2083).
test('every provider request of every prompt in a session carries the bootstrap', async () => {
  const { handlers } = await loadExtension();
  const context = firstHandler(handlers, 'context_with_system');

  await emit(handlers, 'session_start', { reason: 'startup' });

  const history = [leadingSystem];
  const prompts = [
    { text: 'first prompt', providerRequests: 1 },
    { text: 'second prompt with a tool call', providerRequests: 2 },
    { text: 'third prompt', providerRequests: 1 },
  ];
  for (const [promptIndex, prompt] of prompts.entries()) {
    history.push({ role: 'user', content: [{ type: 'text', text: prompt.text }], timestamp: promptIndex });
    await emit(handlers, 'agent_start', {});
    for (let request = 1; request <= prompt.providerRequests; request += 1) {
      await emit(handlers, 'turn_start', {});
      const result = await context({ type: 'context_with_system', messages: structuredClone(history) }, {});
      const label = `prompt ${promptIndex + 1}, provider request ${request}`;
      assert.ok(result, `${label}: bootstrap missing`);
      assert.equal(result.messages.length, history.length + 1, `${label}: expected exactly one bootstrap message`);
      assert.match(textOf(result.messages[1]), /You have superpowers/, `${label}: expected bootstrap after the system message`);
      history.push({ role: 'assistant', content: [{ type: 'text', text: 'ok' }], timestamp: promptIndex });
      await emit(handlers, 'turn_end', {});
    }
    await emit(handlers, 'agent_end', { messages: [] });
    await emit(handlers, 'agent_settled', {});
  }
});

test('session_compact injects bootstrap after compaction summaries, not before compaction', async () => {
  const { handlers } = await loadExtension();
  const sessionCompact = firstHandler(handlers, 'session_compact');
  const context = firstHandler(handlers, 'context_with_system');

  await sessionCompact({ type: 'session_compact', compactionEntry: {}, fromExtension: false }, {});

  const summary = { role: 'compactionSummary', summary: 'Prior work summary', tokensBefore: 123, timestamp: 1 };
  const user = { role: 'user', content: [{ type: 'text', text: 'Continue' }], timestamp: 2 };
  const result = await context({ type: 'context_with_system', messages: [leadingSystem, summary, user] }, {});
  const [system, retainedSummary, bootstrap, retainedUser] = result.messages;

  assert.equal(result.messages.length, 4);
  assert.equal(system, leadingSystem);
  assert.equal(retainedSummary, summary);
  assert.equal(bootstrap.role, 'user');
  assert.match(textOf(bootstrap), /You have superpowers/);
  assert.equal(retainedUser, user);
});

test('pi tools reference documents pi-specific mappings', async () => {
  assert.equal(existsSync(piToolsPath), true, 'pi-tools.md should exist');
  const text = await readFile(piToolsPath, 'utf8');

  // Assert against the mapping-table rows only. The surrounding prose mentions
  // these same tokens, so matching the whole file would still pass if the table
  // were deleted — the exact regression this test exists to catch.
  const rows = text.split('\n').filter((line) => line.startsWith('|'));
  assert.ok(
    rows.some((row) => /subagent/i.test(row)),
    'mapping table documents subagent dispatch',
  );
  assert.ok(
    rows.some((row) => /todo|task/i.test(row)),
    'mapping table documents task tracking',
  );
});

test('bootstrap message keeps one timestamp per session and refreshes on session_compact and session_start', async () => {
  const { handlers } = await loadExtension();
  const sessionStart = firstHandler(handlers, 'session_start');
  const sessionCompact = firstHandler(handlers, 'session_compact');
  const context = firstHandler(handlers, 'context');

  await sessionStart({ type: 'session_start', reason: 'startup' }, {});

  const messages = [
    { role: 'user', content: [{ type: 'text', text: 'First prompt' }], timestamp: 1 },
  ];
  const res1 = await context({ type: 'context', messages }, {});
  assert.equal(typeof res1.messages[0].timestamp, 'number');

  await new Promise((r) => setTimeout(r, 15));

  const res2 = await context({ type: 'context', messages }, {});
  assert.equal(
    res2.messages[0].timestamp,
    res1.messages[0].timestamp,
    'timestamp must stay stable across requests in one session',
  );

  await new Promise((r) => setTimeout(r, 15));
  await sessionCompact({ type: 'session_compact', compactionEntry: {}, fromExtension: false }, {});

  const resAfterCompact = await context({ type: 'context', messages }, {});
  assert.ok(
    resAfterCompact.messages[0].timestamp > res1.messages[0].timestamp,
    'timestamp must refresh on session_compact',
  );

  await new Promise((r) => setTimeout(r, 15));
  const resAfterCompact2 = await context({ type: 'context', messages }, {});
  assert.equal(
    resAfterCompact2.messages[0].timestamp,
    resAfterCompact.messages[0].timestamp,
    'post-compact timestamp must stay stable within the compacted session segment',
  );

  await new Promise((r) => setTimeout(r, 15));
  await sessionStart({ type: 'session_start', reason: 'new' }, {});

  const resAfterRestart = await context({ type: 'context', messages }, {});
  assert.ok(
    resAfterRestart.messages[0].timestamp > resAfterCompact.messages[0].timestamp,
    'timestamp must refresh on session_start',
  );

  await new Promise((r) => setTimeout(r, 15));
  const { handlers: secondHandlers } = await loadExtension();
  await emit(secondHandlers, 'session_start', { reason: 'startup' });
  const secondContext = firstHandler(secondHandlers, 'context');

  const resSecondInstance = await secondContext({ type: 'context', messages }, {});
  const resFirstInstanceCheck = await context({ type: 'context', messages }, {});
  assert.equal(
    resFirstInstanceCheck.messages[0].timestamp,
    resAfterRestart.messages[0].timestamp,
    'first extension instance timestamp must remain independent of second instance',
  );
  assert.ok(
    resSecondInstance.messages[0].timestamp > resFirstInstanceCheck.messages[0].timestamp,
    'independent loadExtension() instances must maintain independent timestamps',
  );

  // Verify two instances created from the same imported module also have independent state.
  const mod = await import(pathToFileURL(extensionPath).href + `?cachebust=${Date.now()}-${Math.random()}`);
  const handlersA = new Map();
  const handlersB = new Map();
  const makePi = (map) => ({
    on(event, handler) {
      if (!map.has(event)) map.set(event, []);
      map.get(event).push(handler);
    },
  });
  mod.default(makePi(handlersA));
  await new Promise((r) => setTimeout(r, 15));
  mod.default(makePi(handlersB));
  await emit(handlersA, 'session_start', { reason: 'startup' });
  await new Promise((r) => setTimeout(r, 15));
  await emit(handlersB, 'session_start', { reason: 'startup' });

  const resModA = await firstHandler(handlersA, 'context')({ type: 'context', messages }, {});
  const resModB = await firstHandler(handlersB, 'context')({ type: 'context', messages }, {});
  assert.ok(
    resModB.messages[0].timestamp > resModA.messages[0].timestamp,
    'same-module extension instances must not share bootstrapTimestamp state',
  );
});

test('context before session_start still emits a stable finite numeric timestamp', async () => {
  const { handlers } = await loadExtension();
  const context = firstHandler(handlers, 'context');

  const messages = [
    { role: 'user', content: [{ type: 'text', text: 'Hot-loaded extension prompt' }], timestamp: 1 },
  ];
  const res1 = await context({ type: 'context', messages }, {});
  assert.ok(res1, 'bootstrap should inject even before session_start fires');
  assert.equal(typeof res1.messages[0].timestamp, 'number');
  assert.ok(Number.isFinite(res1.messages[0].timestamp));

  await new Promise((r) => setTimeout(r, 15));

  const res2 = await context({ type: 'context', messages }, {});
  assert.equal(
    res2.messages[0].timestamp,
    res1.messages[0].timestamp,
    'pre-session_start timestamp must stay stable across context calls',
  );
});
