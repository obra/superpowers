# Visual Companion: Fix Issue #2725 (Dropped Choice Events, Restart Directory Drift)

## Intent

Issue #2725 reports two silent data-loss bugs in the brainstorming visual
companion, both manually reproduced (real browser, real clicks) and documented
in [the issue comment](https://github.com/obra/superpowers/issues/2725#issuecomment-7305834336):

1. **`brainstorm.choice()` events are dropped.** The helper API sends
   `{type:'choice', value}`, but the server's persistence gate in
   `handleMessage` (`server.cjs:513`) requires `event.choice`. The event
   reaches the server log and never the `state/events` file the agent reads.
   The page told the user the choice was registered; the agent sees nothing.
2. **A restart moves the screen/state directories.** `start-server.sh` creates
   a unique session dir per invocation (`SESSION_ID="$$-$(date +%s)"`,
   `start-server.sh:114`) while `.last-port`/`.last-token` are project-shared.
   After a same-`--project-dir` restart the URL is byte-identical (the open
   tab reconnects, as `visual-companion.md` promises) but `screen_dir` and
   `state_dir` point at a fresh empty dir. Screens pushed to the noted old dir
   are never served; the user's new clicks land in a dir the agent doesn't
   read; the old dir's events file holds plausible-looking stale records.

The fix direction was confirmed with the issue reporter's suggested option 2
(reuse the previous session directory) plus server-side event normalization.
A manual reproduction session walked both bugs end to end; the evidence and
code anchors cited here were verified on `dev` (`start-server.sh:114`,
`helper.js:163`, `server.cjs:513`, `stop-server.sh:113`).

## Goals

- A choice made through `brainstorm.choice()` (or `brainstorm.send()` with the
  old shape, or a stale cached helper) lands in `state/events` with the same
  event shape agents already parse (`choice` field present).
- With `--project-dir`, restarting the companion — after crash, idle timeout,
  owner exit, or `stop-server.sh` — serves and records into the **same**
  session directory, making the documented "same port, tab reconnects, no new
  URL" promise true in every case.
- A starting server cleans up a still-live previous server for the same
  project, and that cleanup is **ownership-proven**: it must not signal a PID
  it cannot prove is the previous companion (PID reuse after reboot).
- Deterministic tests cover all of the above, RED first, in
  `tests/brainstorm-server/`.

## Non-goals

- No changes to any behavior-shaping prose (`SKILL.md`,
  `visual-companion.md`): the fix makes the existing documented behavior true,
  so no wording changes and no skill-eval machinery are needed.
- No changes to `/tmp` mode (no `--project-dir`): it keeps per-invocation
  session dirs and has no continuity promise. Its kill-existing block stays
  inert; that is pre-existing behavior, unchanged by this fix.
- No migration or deletion of previously accumulated orphan session
  **directories**; they stay inert files users can delete. Live pre-fix
  **processes** are a different matter and are handled at startup — see the
  orphan sweep below.
- The `stop-server.sh` `/tmp/*` deletion heuristic (mockups of projects
  checked out under `/tmp` are deleted on cleanup) is a separate bug: file an
  issue, do not fix here.
- No WebSocket protocol, auth, or template changes.

## Design

### Bug 1: normalize choice events at the server

In `handleMessage` (`server.cjs:503-517`), the persistence gate becomes:

- If `event.choice` is truthy → persist as today (the plain-click path is
  untouched).
- Else if `event.type === 'choice'` and `event.value` is present → persist
  `{...event, choice: event.value}`.

The persisted line keeps a uniform shape (always carries `choice`), so agents
parsing `state/events` need no change. This fixes the documented
`window.brainstorm.choice()` API, custom pages calling
`brainstorm.send({type:'choice', value})` directly, and tabs running a cached
pre-fix helper. `helper.js` stays unchanged.

### Bug 2: stable session directory per project

When `--project-dir` is given, the session directory becomes
`<project>/.superpowers/brainstorm/server` (fixed name, replacing
`<project>/.superpowers/brainstorm/<pid>-<epoch>`). Consequences:

- Restart reuses the same `screen_dir`/`state_dir` by construction; the
  startup JSON's `url` matches the previous round and the directories match
  too, so both the reconnect promise and the agent's noted paths stay valid.
- The dormant "Kill any existing server" block (`start-server.sh:144-149`)
  becomes live for this mode. Hardened before signaling:
  1. read `state/server-instance-id` and verify the PID's command line
     contains `--brainstorm-server-id=<id>` (the ownership-proof approach
     already merged in `stop-server.sh` via `6bc49f0`; reimplemented inline —
     calling `stop-server.sh` is rejected because it may `rm -rf` the session
     dir for `/tmp`-resident projects);
  2. unprovable or dead PID → leave the process alone, clear the stale
     pid/instance files, continue starting.
- **Orphan liveness sweep (upgrade transition).** A server started by pre-fix
  code keeps its pid/instance files under an orphan `<pid>-<epoch>/state/`
  dir the stable-dir kill block never looks at; the first post-upgrade
  restart would otherwise hit its preferred port and silently fall back —
  reproducing issue #2725's symptom once. At startup (project mode), after
  the stable-dir check, the script globs
  `<project>/.superpowers/brainstorm/*/state/server.pid` (skipping the
  stable `server/` dir) and for each candidate: reads that dir's
  `server-instance-id`, verifies the PID is alive and its command line
  contains `--brainstorm-server-id=<id>`, and only then stops it (SIGTERM,
  brief wait, SIGKILL — the `stop-server.sh` sequence). Unprovable or dead
  PIDs are left alone. Stopped orphans get their `server.pid` and
  `server-instance-id` files cleared; the directory itself (screens, events)
  stays.
- After a successful start, delete any previous run's
  `state/server-stopped` marker. With a stable dir, that marker would
  otherwise survive and make the documented aliveness check
  (`server-info` exists and `server-stopped` does not) permanently ambiguous.
- `state/events` intentionally persists across restarts: choice history
  survives a crash. The existing watcher behavior (events cleared when a new
  screen file appears) is unchanged.

`/tmp` mode keeps its current per-invocation layout; the kill block remains a
no-op there, as it is today.

### Decisions made (builder may refine mechanics, not intent)

- Server-side normalization over client-side fix: one site repairs every
  sender path; `helper.js` stays byte-identical.
- Stable dir name: literal `server`. No per-project hashing needed — the dir
  already lives inside the project's own `.superpowers/`.
- Inline ownership proof rather than invoking `stop-server.sh` (avoids its
  `/tmp` deletion side effect).
- Orphan sweep stops live pre-fix processes but never deletes their
  directories (the non-goal above is narrowed to directories only).
- Concurrent same-project starts: last writer wins; not locked. Matches the
  existing shared-`.last-port` assumption of one companion per project.

## Testing (RED first)

`tests/brainstorm-server/` conventions (Node `assert`-style JS suites plus
bash suites, run via `npm test`):

1. `server.test.js`: open the WS endpoint, send
   `{"type":"choice","value":"blue"}` → `state/events` gains a line whose
   `choice` is `"blue"`; a follow-up plain-click event persists unchanged;
   non-choice events (e.g. `{"type":"ping"}`-like noise) still do not persist.
2. `start-server.test.sh`:
   - start with `--project-dir` twice (kill between rounds): both report the
     **same** `screen_dir`/`state_dir`; second start succeeds; the previous
     run's `server-stopped` marker is gone after the second start.
   - with a live server running, start again: the old process is gone after
     the new `server-started` line (ownership-proven kill), and the new
     server binds the preferred port (no fallback).
   - plant `server.pid` pointing at a long-lived non-server process (with a
     matching stale `server-instance-id` file): starting does **not** kill
     that process, startup succeeds, stale files are cleared.
   - orphan sweep: an orphan dir whose `server-instance-id` matches a live
     decoy process carrying that `--brainstorm-server-id` on its command
     line is stopped, its pid/instance files cleared, its directory kept; a
     planted pid pointing at an unrelated live process is not signaled.
3. Full `npm test` in `tests/brainstorm-server/` stays green.

## Verification

- RED→GREEN numbers reported in the PR (baseline pass count → with new tests
  failing count → after fix all green), per the repo's accepted pattern.
- One live harness session (Claude Code, macOS) walks the manual repro from
  the #2725 comment end to end against the patched scripts; recorded in the
  PR's environment table. No model-behavior eval sessions: no
  behavior-shaping content changes.

## Contribution logistics

- Branch from upstream `dev`; PR targets `dev`; `Fixes #2725`.
- One PR, one problem (both bugs belong to the single issue #2725).
- PR template filled completely: identity table, human-partner review of the
  complete diff before submission, alternatives, existing-PR search (none
  found as of the posted comment), environment table, RED→GREEN evaluation.
- Zero new dependencies; shell changes pass the repo's shell lint.
