---
name: using-git-worktrees
description: Use when starting feature work that needs isolation from current workspace or before executing implementation plans - ensures an isolated workspace exists via native tools or git worktree fallback
---

Isolated worktree

Overview
build isolated: native tool 1st, git tool 2nd
core: check isolation, then native tool, then git tool, don't fight harness
announce at start `I'm using the using-git-worktrees skill to set up an isolated workspace.`

0. Already isolated?
```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
START_HEAD=$(git rev-parse --verify HEAD 2>/dev/null || echo unborn)
printf 'GIT_DIR=%s\nGIT_COMMON=%s\nBRANCH=%s\nSTART_HEAD=%s\n' "$GIT_DIR" "$GIT_COMMON" "$BRANCH" "$START_HEAD"
```
note printed `START_HEAD`

submodule? prints path -> submodule = normal checkout != worktree
```bash
git rev-parse --show-superproject-working-tree 2>/dev/null
```
`GIT_DIR != GIT_COMMON` + not submodule -> already in worktree, then step 2, no worktree in worktree
   named branch -> ``Already in isolated workspace at `<path>` on branch `<name>`.``
   detached HEAD -> ``Already in isolated workspace at `<path>` (detached HEAD, externally managed). Branch creation needed at finish time.``
`GIT_DIR == GIT_COMMON` | submodule -> normal checkout
   human partner's preference in instructions (e.g. `in this checkout` -> build in place, branch off main, skip step 1) -> follow it, don't ask
   no instructions -> `Would you like me to set up an isolated worktree? It protects your current branch from changes.`
   no -> build in place, then step 2

1. Create isolation

1a. Native tool 1st
`EnterWorktree` | `create_worktree` | `/worktree` | `--worktree` | anything similar? -> yes, use it
  tool takes commit ID? yes -> run tool with `<START_HEAD>` | no -> run tool
  yes or no -> MUST check commit ID, below, before step 2
native tool -> handles place, branch, cleanup | `git worktree add` -> phantom state harness can't see
new worktree made: commit ID check, step 2, step 3, all work -> in new worktree, not old place
  `EnterWorktree` -> moves you into worktree
  `create_worktree` -> gives worktree path only -> you go to worktree

check commit ID before step 2, in new worktree. `unborn` -> skip
why: native tool -> may start from remote default branch -> lacks unpushed commits, lacks plan
```bash
if [ "$(git rev-parse HEAD)" != "<START_HEAD>" ]; then
    if git merge-base --is-ancestor HEAD "<START_HEAD>"; then
        git merge --ff-only "<START_HEAD>"
    elif ! git merge-base --is-ancestor "<START_HEAD>" HEAD; then
        echo "DIVERGED: worktree=$(git rev-parse --short HEAD) start=<START_HEAD>"
    fi
fi
```
`DIVERGED:` | `git merge --ff-only` fails -> stop, ask human partner which commit, don't reset
only if no native tool -> 1b

1b. Git tool 2nd

Place
1st. dir in human partner's instructions
2nd. existing dir, `.worktrees` wins
   ```bash
   ls -d .worktrees 2>/dev/null
   ls -d worktrees 2>/dev/null
   ```
3rd. new dir `.worktrees/` at repo root

Safety: dir in repo only. dir outside repo -> skip check (it exits `128`)
gitignored?
```bash
git check-ignore -q "<project-local-worktree-dir>/"
```
`0` -> go on
`1` -> add to `.gitignore` then commit, then go on
why: don't commit worktree files

Create worktree
```bash
worktree_path="$LOCATION/$BRANCH_NAME"

git worktree add "$worktree_path" -b "$BRANCH_NAME"
cd "$worktree_path"
```
`git worktree add` permission error = sandbox denies -> tell human partner sandbox blocked worktree + build in old place, then step 2 setup, then step 3 tests

2. Setup
```bash
if [ -f package.json ]; then npm install; fi

if [ -f Cargo.toml ]; then cargo build; fi

if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
if [ -f poetry.lock ] || grep -q '\[tool\.poetry\]' pyproject.toml 2>/dev/null; then poetry install; fi

if [ -f go.mod ]; then go mod download; fi
```

3. Baseline tests
run full tests `npm test` | `cargo test` | `pytest` | `go test ./...`
fail -> report, then ask: go on | investigate
pass -> announce ready
```
Worktree ready at <full-path>
Tests passing (<N> tests, 0 failures)
Ready to implement <feature-name>
```

Quick reference
already in worktree -> skip create
submodule -> normal checkout
native tool -> use it
no native tool -> git tool
`.worktrees/` -> check gitignored
`worktrees/` -> check gitignored
both dirs -> `.worktrees/`
no dir -> instructions?, then `.worktrees/`
not gitignored -> add to `.gitignore` commit
sandbox denies -> build in place
tests fail -> report, ask
no `package.json` no `Cargo.toml` -> skip install
plan spans many repos -> worktree in each, same branch name

Excuses
"clearly not in worktree" -> run step 0, looks lie
"`git worktree add` is faster" -> native tool wins, phantom state, native first
"probably gitignored" -> `git check-ignore` or worktree gets committed, breaks
"any dir name" -> instructions, then existing dir, then `.worktrees/`
"fresh, test later" -> test now. fail, then human partner decides
