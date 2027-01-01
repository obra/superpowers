---
name: finishing-a-development-branch
description: Use when implementation is complete, all tests pass, and you need to decide how to integrate the work
---

Finish branch

core: tests -> check workspace -> offer menu -> run pick -> clean up
announce at start `I'm using the finishing-a-development-branch skill to complete this work.`

uncommitted files = never delete
`git status --porcelain` uncommitted files -> exist only here, not in branch, not in history, no recovery
never delete uncommitted files by `rm` | `git clean` | `git stash` | `git checkout` | `git restore` | `git worktree remove --force`
  OK: `git checkout <base-branch>` to switch branch
`Clean up` | `remove the worktree` | `delete the branch` != human partner said delete those files
question unanswered -> keep files, keep worktree, then do the rest, then final message lists files + question

1. Tests
run full tests `npm test` | `cargo test` | `pytest` | `go test ./...` in the worktree to be merged only
no test suite configured -> note it, then step 2
tests fail -> stop, no menu
```
Tests failing (<N> failures). Must fix before completing:

[Show failures]
```
pass -> step 2

2. Check workspace
note now, in worktree, before you move to main repo
```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
WORKTREE_PATH=$(git rev-parse --show-toplevel)
```
`GIT_DIR != GIT_COMMON` -> list files that exist only here
```bash
git status --porcelain -uall
```
files found -> human partner decides on them at step 6, no worktree cleanup before that. tests, menu, merge go on now

superpowers dirs are gitignored -> look for them at worktree root
```bash
find .superpowers/sdd .superpowers/brainstorm -mindepth 1 -maxdepth 1 -type d 2>/dev/null || true
```
dirs found -> human partner decides on them at step 6, no worktree cleanup before that. tests, menu, merge go on now

`GIT_DIR == GIT_COMMON` = normal repo -> menu of 3 always, no worktree cleanup
`GIT_DIR != GIT_COMMON` + named branch -> menu of 3, cleanup depends on who owns worktree, step 6
`GIT_DIR != GIT_COMMON` + detached HEAD -> menu of 2, no merge, keep worktree

3. Base branch
plan, chat, or branch upstream names it -> base | unsure -> `This branch split from <your best guess> - is that correct?`
merge to wrong base = very costly -> confirm base, then merge

4. Menu
normal repo | worktree on named branch ->
```
Implementation complete. What would you like to do?

1. Merge back to <base-branch> locally
2. Push and create a Pull Request
3. Keep the branch as-is (I'll handle it later)

Which option?
```
worktree with detached HEAD ->
```
Implementation complete. You're on a detached HEAD (externally managed workspace).

1. Push as new branch and create a Pull Request
2. Keep as-is (I'll handle it later)

Which option?
```
menu verbatim, no extra options, never offer or mention discarding or deleting unless human partner asks, wait for human partner

5. Run pick

1. Merge locally
```bash
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"

git checkout <base-branch>
git pull
git merge <feature-branch>

<test command>
```
fail -> stop, keep worktree, keep branch, investigate, not pushed so recoverable
pass -> step 6, then delete branch
```bash
git branch -d <feature-branch>
```

2. Push + PR
named branch -> `git push -u origin <feature-branch>`
detached HEAD -> `git push origin HEAD:refs/heads/<new-branch>`
open PR -> `<base-branch>` by forge's CLI | link from push output + follow repo's PR template, then link to human partner
plan run's final message has deferred minors | parked findings -> copy list to PR body `Deferred items`
always keep worktree -> until PR merged

3. Keep
report `Keeping branch <name>. Worktree preserved at <path>.`

Discard work <- only if human partner says to delete it
```
This will permanently delete:
- Branch <name>
- All commits: <commit-list>
- Worktree at <path>

Type 'discard' to confirm.
```
wait for typed `discard` exact ->
```bash
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"
```
then step 6, then force delete branch
```bash
git branch -D <feature-branch>
```

6. Clean up worktree
option 1 yes, confirmed discard yes, option 2 no, option 3 no
stand in main repo root, not in worktree + use step 2 notes `GIT_DIR` `GIT_COMMON` `WORKTREE_PATH`
`GIT_DIR == GIT_COMMON` -> done
`WORKTREE_PATH` in `.worktrees/` | `worktrees/` | worktree dir named by human partner's instructions -> you clean up
MUST check both: 0 files, 0 dirs
`git -C "$WORKTREE_PATH" status --porcelain -uall`
`find "$WORKTREE_PATH/.superpowers/sdd" "$WORKTREE_PATH/.superpowers/brainstorm" -mindepth 1 -maxdepth 1 -type d 2>/dev/null || true`
warning: `git worktree remove` -> deletes `.superpowers/` silently
both checks clean ->
```bash
git worktree remove "$WORKTREE_PATH"
git worktree prune
```
`contains modified or untracked files` | files found in step 2 -> stop cleanup, keep worktree, files, branch, then ask
```
Merged and tested. I stopped before removing the worktree, because these
files in <path> were never committed and exist nowhere else (not in git
history):

<file list>

a. Commit them to <branch>, then I remove the worktree
b. Move them into <main repo root>, then I remove the worktree
c. Delete them permanently
d. Leave the worktree as it is

Which?
```
human partner picks -> do only that pick, then check both again: 0 files, 0 dirs -> remove worktree
no answer -> `d` keep worktree
never recommend `c`, never pick it for them
files deleted -> gone forever, never say recoverable
`.superpowers/` = scratch -> human partner picks: move to `<main repo root>` | delete | keep. don't commit, never `git add -f`
someone else's worktree -> keep | exit tool exists -> use it

Quick reference
1. merge yes, push no, keep worktree no, delete branch yes
2. merge no, push yes, keep worktree yes, delete branch no
3. merge no, push no, keep worktree yes, delete branch no
discard, only if told: merge no, push no, keep worktree no, delete branch by force

Excuses
"tests passed earlier" -> run tests now
"they surely want merge" -> offer menu, wait
"done, offer delete?" -> menu verbatim
"they OK'd delete" -> typed `discard` only
"PR pushed, worktree stale" -> keep worktree for PR rounds
"others' worktree is stale" -> only `.worktrees/` | `worktrees/` | worktree dir named by human partner's instructions, hands off others' worktrees
"refused -> `--force`" -> kills files, ask human partner
"delete files first -> no `--force`" -> deleting files = `--force` = lost -> show list, ask human partner
"cleanup OK covers files" -> they haven't seen files, ask
"no answer -> I decide" -> silence != OK, keep
"notes are junk" -> may be valuable to human partner, ask
"history can recover" -> uncommitted = not in history = lost
"merge test fail is flaky" -> stop, investigate
"base = main" -> check, ask
"push refused -> force" -> remote changed, look. force only if human partner says so
