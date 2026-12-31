---
name: using-git-worktrees
description: Use when starting feature work that needs isolation from current workspace or before executing implementation plans - ensures an isolated workspace exists via native tools or git worktree fallback
---

🫧🌳(`worktree`)

👀
🔨 @ 🫧: 🥇🎮🔩(`native tool`), 🥈`git` 🔩
🔑 🔎🫧 ⏩ 🎮🔩 ⏩ `git` 🔩, 🚫🥊🎮(`harness`)
📣 @ 🛫 `I'm using the using-git-worktrees skill to set up an isolated workspace.`

0. 🫧✅?
```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
START_HEAD=$(git rev-parse --verify HEAD 2>/dev/null || echo unborn)
printf 'GIT_DIR=%s\nGIT_COMMON=%s\nBRANCH=%s\nSTART_HEAD=%s\n' "$GIT_DIR" "$GIT_COMMON" "$BRANCH" "$START_HEAD"
```
📝📤 `START_HEAD`

`submodule`? 📤📍 -> `submodule` = 🏠 != 🌳
```bash
git rev-parse --show-superproject-working-tree 2>/dev/null
```
`GIT_DIR != GIT_COMMON` + 🚫 `submodule` -> 🌳✅ ⏩ 👣2, 🚫🌳 @ 🌳
   🌿🔖 -> ``Already in isolated workspace at `<path>` on branch `<name>`.``
   `detached HEAD` -> ``Already in isolated workspace at `<path>` (detached HEAD, externally managed). Branch creation needed at finish time.``
`GIT_DIR == GIT_COMMON` | `submodule` -> 🏠
   🧑📜 = 🧑❤️✅ -> 🫡, 🚫❓
   🚫🧑📜 -> `Would you like me to set up an isolated worktree? It protects your current branch from changes.`
   ❌ -> 🔨 @ 📍👈 ⏩ 👣2

1. 🆕🫧

1.1. 🥇🎮🔩
`EnterWorktree` | `create_worktree` | `/worktree` | `--worktree` | 👬? -> ✅, 🏃
  🔩📥💾🆔? ✅ -> 🏃🔩 <- `<START_HEAD>` | ❌ -> 🏃🔩
  ✅ | ❌ -> ‼️🔎💾🆔👇 ⏩ 👣2
🎮🔩 -> ✅📍, ✅🌿, ✅🧹 | `git worktree add` -> 👻, 🎮🚫👀
🆕🌳🏁: 🔎💾🆔, 👣2, 👣3, 💯🔨 -> @ 🆕🌳, 🚫 @ 👴📍
  `EnterWorktree` -> 🔩🚚🤖 -> 🌳
  `create_worktree` -> 🌳📍 🚫➕ -> 🤖🚶 -> 🌳

🥇🔎💾🆔 ⏩ 👣2, @ 🆕🌳. `unborn` -> 🙈
💭(`why`): 🎮🔩 -> 🛫 = `remote` 🌿🔘🤞 -> 🚫(💾🚫⏫), 🚫📋
```bash
if [ "$(git rev-parse HEAD)" != "<START_HEAD>" ]; then
    if git merge-base --is-ancestor HEAD "<START_HEAD>"; then
        git merge --ff-only "<START_HEAD>"
    elif ! git merge-base --is-ancestor "<START_HEAD>" HEAD; then
        echo "DIVERGED: worktree=$(git rev-parse --short HEAD) start=<START_HEAD>"
    fi
fi
```
`DIVERGED:` | `git merge --ff-only` ❌ -> 🛑, ❓🧑 "💾?", ⛔ `reset`
`only if` 🚫🎮🔩 -> 1.2

1.2. 🥈`git` 🔩

📍
🥇 📁 <- 🧑📜
🥈 📁✅, `.worktrees` 🏆
   ```bash
   ls -d .worktrees 2>/dev/null
   ls -d worktrees 2>/dev/null
   ```
🥉 🆕📁 `.worktrees/` @ 🏠🔝

⚠️ 📁 @ 🏠 🚫➕. 📁🚫 @ 🏠 -> 🙈🔎 (`exit` `128`)
`gitignored`?
```bash
git check-ignore -q "<project-local-worktree-dir>/"
```
`0` -> 🚶
`1` -> ➕ `.gitignore` ⏩ 💾 ⏩ 🚶
💭: 🚫💾🌳📄

🔨🌳
```bash
worktree_path="$LOCATION/$BRANCH_NAME"

git worktree add "$worktree_path" -b "$BRANCH_NAME"
cd "$worktree_path"
```
`git worktree add` 🙅 = `sandbox` ⛔ -> 📣🧑 "`sandbox` ⛔🌳" + 🔨 @ 👴📍 ⏩ 👣2🔰 ⏩ 👣3🧪

2. 🔰
```bash
if [ -f package.json ]; then npm install; fi

if [ -f Cargo.toml ]; then cargo build; fi

if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
if [ -f poetry.lock ] || grep -q '\[tool\.poetry\]' pyproject.toml 2>/dev/null; then poetry install; fi

if [ -f go.mod ]; then go mod download; fi
```

3. 🛫🧪
🏃🧪💯 `npm test` | `cargo test` | `pytest` | `go test ./...`
❌ -> 📰 ⏩ ❓: 🚶 | 🔬
✅ -> 📣✅
```
Worktree ready at <full-path>
Tests passing (<N> tests, 0 failures)
Ready to implement <feature-name>
```

⚡📖
🌳✅ -> 🙈🆕
`submodule` -> 🏠
🎮🔩 -> 🏃
🚫🎮🔩 -> `git` 🔩
`.worktrees/` -> 🔎 `gitignored`
`worktrees/` -> 🔎 `gitignored`
2📁 -> `.worktrees/`
0📁 -> 🧑📜? ⏩ `.worktrees/`
🚫 `gitignored` -> ➕ `.gitignore` 💾
`sandbox` ⛔ -> 🔨 @ 📍👈
🧪❌ -> 📰, ❓
🚫 `package.json` 🚫 `Cargo.toml` -> 🙈📥
1📋 = 🏠🏠🏠 -> 1🏠 = 1🌳, 🌿🔖 = 🌿🔖

🙃
"☀️🚫 @ 🌳" -> 🏃👣0, 👀🤥
"`git worktree add` ⚡" -> 🎮🔩🏆, 👻, 🥇🎮🔩
"🤞 `gitignored`" -> `git check-ignore` | 🌳💾 -> 💥
"📁🔖🎲" -> 🧑📜 ⏩ 📁✅ ⏩ `.worktrees/`
"🆕, 🧪🔜" -> 🧪⚡. ❌ ⏩ 🧑👉
