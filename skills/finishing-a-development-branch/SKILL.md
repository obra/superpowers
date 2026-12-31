---
name: finishing-a-development-branch
description: Use when implementation is complete, all tests pass, and you need to decide how to integrate the work
---

🏁🌿

🔑 🧪 -> 🔎🫧 -> 📺🔢 -> 🏃🧑👉 -> 🧹
📣 @ 🛫 `I'm using the finishing-a-development-branch skill to complete this work.`

📄🚫💾(`uncommitted files`) = ⛔🚮
`git status --porcelain` 📄🚫💾 -> `only` @ 📍👈, 🚫 @ 🌿, 🚫 @ 💾⏪, 🚫🔙
⛔🚮📄🚫💾 <- `rm` | `git clean` | `git stash` | `git checkout` | `git restore` | `git worktree remove --force`
  👌: `git checkout <base-branch>` -> 🔄🌿
`Clean up` | `remove the worktree` | `delete the branch` != 🧑📣 "🚮📄👈"
❓🚫❕ -> 🚫🚮📄, 🚫🚮🌳 ⏩ 🚶💯🔜 ⏩ 🔚💬 = 📃📄 + ❓

1. 🧪
🏃🧪💯 `npm test` | `cargo test` | `pytest` | `go test ./...` @ 🌳🔜🤝 🚫➕
❌ -> 🛑, 🚫🔢
```
Tests failing (<N> failures). Must fix before completing:

[Show failures]
```
✅ -> 👣2

2. 🔎🫧
📝⚡ @ 🌳, 🥇📝 ⏩ 🚶🏠🔝
```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
WORKTREE_PATH=$(git rev-parse --show-toplevel)
```
`GIT_DIR != GIT_COMMON` -> 📃📄 `only` @ 📍👈
```bash
git status --porcelain -uall
```
📄 > 0 -> 🧑👉📄 @ 👣6, 🥇🧑👉 ⏩ 🧹🌳. 🧪, 🔢, 🤝 -> 🚶⚡

🦸📁 = `gitignored` -> 🔍 @ 🌳🔝
```bash
find .superpowers/sdd .superpowers/brainstorm -mindepth 1 -maxdepth 1 -type d 2>/dev/null || true
```
📁 > 0 -> 🧑👉📁 @ 👣6, 🥇🧑👉 ⏩ 🧹🌳. 🧪, 🔢, 🤝 -> 🚶⚡

`GIT_DIR == GIT_COMMON` = 🏠 -> ‼️🔢3, 🚫🧹🌳
`GIT_DIR != GIT_COMMON` + 🌿🔖 -> 🔢3, 🧹 <- 🌳👤?, 👣6
`GIT_DIR != GIT_COMMON` + `detached HEAD` -> 🔢2, 🚫🤝, 🚫🚮🌳

3. 🛫🌿(`base`)
📋 | 💬 | 🌿 `upstream` 🔖✅ -> 🛫🌿 | 😕 -> `This branch split from <your best guess> - is that correct?`
🤝 -> ❌🛫🌿 = 💸💸 -> 🥇👍🛫🌿 ⏩ 🤝

4. 🔢
🏠 | 🌳 + 🌿🔖 ->
```
Implementation complete. What would you like to do?

1. Merge back to <base-branch> locally
2. Push and create a Pull Request
3. Keep the branch as-is (I'll handle it later)

Which option?
```
🌳 + `detached HEAD` ->
```
Implementation complete. You're on a detached HEAD (externally managed workspace).

1. Push as new branch and create a Pull Request
2. Keep as-is (I'll handle it later)

Which option?
```
🔢🔡💯, 🚫➕🚮, ⏳🧑

5. 🏃🧑👉

1. 🤝
```bash
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"

git checkout <base-branch>
git pull
git merge <feature-branch>

<test command>
```
❌ -> 🛑, 🚫🚮🌳, 🚫🚮🌿, 🔬, 🚫⏫ = 🔙💪
✅ -> 👣6 ⏩ 🚮🌿
```bash
git branch -d <feature-branch>
```

2. ⏫ + `PR`
🌿🔖 -> `git push -u origin <feature-branch>`
`detached HEAD` -> `git push origin HEAD:refs/heads/<new-branch>`
🆕 `PR` -> `<base-branch>` <- 🐙$ | 🔗 <- ⏫📤, + 🫡🏠 `PR template` ⏩ 🔗 -> 🧑
📋🏃🔚💬 -> `deferred minors` | `parked` 🚩? -> 📃 -> `PR` 📝 `Deferred items`
‼️🚫🚮🌳 -> ⏳ `PR` 🤝🏁

3. 🚫🚮
📰 `Keeping branch <name>. Worktree preserved at <path>.`

🚮🔨 <- `only if` 🧑📣🚮
```
This will permanently delete:
- Branch <name>
- All commits: <commit-list>
- Worktree at <path>

Type 'discard' to confirm.
```
⏳🧑📝 `discard` 🔡💯 ->
```bash
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"
```
⏩ 👣6 ⏩ `force` 🚮🌿
```bash
git branch -D <feature-branch>
```

6. 🧹🌳
1 = ✅, 👍 `discard` = ✅, 2 = ❌, 3 = ❌
🤖 @ 🏠🔝, 🚫 @ 🌳 + 👣2📝 `GIT_DIR` `GIT_COMMON` `WORKTREE_PATH`
`GIT_DIR == GIT_COMMON` -> 🏁
`WORKTREE_PATH` @ `.worktrees/` | `worktrees/` | 🌳📁🔖 <- 🧑📜 -> 🤖🧹
‼️🔎 2👇: 0📄 + 0📁
`git -C "$WORKTREE_PATH" status --porcelain -uall`
`find "$WORKTREE_PATH/.superpowers/sdd" "$WORKTREE_PATH/.superpowers/brainstorm" -mindepth 1 -maxdepth 1 -type d 2>/dev/null || true`
⚠️ `git worktree remove` -> 🤫🚮 `.superpowers/`
2🔎 = 0 + 0 ->
```bash
git worktree remove "$WORKTREE_PATH"
git worktree prune
```
`contains modified or untracked files` | 👣2📄 > 0 -> 🛑🧹, 🚫🚮🌳, 🚫🚮📄, 🚫🚮🌿 ⏩ ❓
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
🧑👉 -> 🎬👉 🚫➕ ⏩ 2🔎🔁: 0📄 + 0📁 -> 🚮🌳
🚫❕ -> `d` 🚫🚮🌳
⛔💡 `c`, ⛔🤖👉 `c`
📄🚮 -> 💀, ⛔📣 "🔙💪"
`.superpowers/` = 📝🤏 -> 🧑👉: 🚚 -> `<main repo root>` | 🚮 | 🚫🚮. 🚫💾, ⛔ `git add -f`
🌳🚫🤖 -> 🚫🚮 | 🚪🔩✅ -> 🏃🚪🔩

⚡📖
1. 🤝✅, ⏫❌, 🚮🌳✅, 🚮🌿✅
2. 🤝❌, ⏫✅, 🚮🌳❌, 🚮🌿❌
3. 🤝❌, ⏫❌, 🚮🌳❌, 🚮🌿❌
🚮🔨, `only if` 🧑📣: 🤝❌, ⏫❌, 🚮🌳✅, 🚮🌿✅ `force`

🙃
"🧪✅⏪" -> 🏃🧪⚡
"🧑🎯🤝☀️" -> 📺🔢, ⏳
"🏁, 🤲🚮?" -> 🔢🔡💯
"🧑👍🚮" -> 🧑📝 `discard` 🚫➕
"`PR` ⏫🏁, 🌳👴" -> 🚫🚮🌳 -> `PR` 🔁
"🌳🚫🤖 = 👴" -> `only` `.worktrees/` | `worktrees/` | 🌳📁🔖 <- 🧑📜, ⛔✋🌳🚫🤖
"🙅 -> `--force`" -> 📄💀, ❓🧑
"🥇🚮📄 -> 🚫 `--force`" -> 🚮📄 = `--force` = 💀 -> 📺📃, ❓🧑
"🧹👍 = 📄👍" -> 🧑🚫👀📄, ❓
"🚫❕ -> 🤖👉" -> 🤐 != 👍, 🚫🚮
"📝 = 💩" -> 🧑💎🤞, ❓
"💾⏪ -> 🔙💪" -> 📄🚫💾 = 🚫 @ 💾⏪ = 💀
"🤝🧪❌ = 🎲" -> 🛑, 🔬
"🛫🌿 = `main`" -> 🔎, ❓
"⏫🙅 -> `force`" -> 🌍🔄, 👀. `force` ⏫ `only if` 🧑📣
