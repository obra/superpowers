---
name: using-git-worktrees
description: Use when starting feature work that needs isolation from current workspace or before executing implementation plans - ensures an isolated workspace exists via native tools or git worktree fallback
---

🌳🏝️

👀
🏝️🏗️ 🏠🛠️🥇 🌿🛠️🥈
👑 🔍🏝️ ⏩ 🏠🛠️ ⏩ 🌿🛠️ 🚫⚔️🏠
📣🏁 `I'm using the using-git-worktrees skill to set up an isolated workspace.`

0️⃣ 🔍🏝️❓
```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
START_HEAD=$(git rev-parse --verify HEAD 2>/dev/null || echo unborn)
printf 'GIT_DIR=%s\nGIT_COMMON=%s\nBRANCH=%s\nSTART_HEAD=%s\n' "$GIT_DIR" "$GIT_COMMON" "$BRANCH" "$START_HEAD"
```
📝👀 `START_HEAD`

🪆❓ 🛣️📤 ➡️ 🪆 🟰 🏠🌿 🙅🟰 🌳
```bash
git rev-parse --show-superproject-working-tree 2>/dev/null
```
`GIT_DIR != GIT_COMMON` ➕ 🚫🪆 ➡️ 🌳✔️ ⏩ 2️⃣ 🚫🌳🌳
   🌿🏷️ ➡️ ``Already in isolated workspace at `<path>` on branch `<name>`.``
   🔝💔 ➡️ ``Already in isolated workspace at `<path>` (detached HEAD, externally managed). Branch creation needed at finish time.``
`GIT_DIR == GIT_COMMON` 🔀 🪆 ➡️ 🏠🌿
   🧑‍🤝‍🧑💖📜✔️ ➡️ 🫡🤐
   🚫📜 ➡️ `Would you like me to set up an isolated worktree? It protects your current branch from changes.`
   🙅 ➡️ 📍🔨 ⏩ 2️⃣

1️⃣ 🏗️🏝️

1️⃣🅰️ 🏠🛠️🥇
`EnterWorktree` 🔀 `create_worktree` 🔀 `/worktree` 🔀 `--worktree` 🔀 ✨👯 ❓ ➡️ ✅🏃
  🛠️📥🆔❓ ✅ ➡️ 🏃🛠️⬅️`<START_HEAD>` 🔀 ❌ ➡️ 🏃🛠️
  ✅🔀❌ ➡️ ‼️🔍🆔⬇️ ⏩🚪 2️⃣
🏠🛠️ ➡️ 📍🌿🧹✔️ 🔀 `git worktree add` ➡️ 👻💥
🌳🆕🧍 🔍🆔 2️⃣ 3️⃣ 🔨💯 ➡️ 📍🌳🆕 🚫📍🏚️
  `EnterWorktree` ➡️ 🤖🚚🌳
  `create_worktree` ➡️ 🌳🛣️☝️ ➡️ 🤖🚶🌳

🔍🆔 ⏩🚪 2️⃣ 🌳🆕📍 `unborn` ➡️ 🙈
🤷 🏠🛠️ ➡️ 🌍🌿🏠 ➡️ 💾🚫📤🕳️ 🗺️🕳️
```bash
if [ "$(git rev-parse HEAD)" != "<START_HEAD>" ]; then
    if git merge-base --is-ancestor HEAD "<START_HEAD>"; then
        git merge --ff-only "<START_HEAD>"
    elif ! git merge-base --is-ancestor "<START_HEAD>" HEAD; then
        echo "DIVERGED: worktree=$(git rev-parse --short HEAD) start=<START_HEAD>"
    fi
fi
```
`DIVERGED:` 🔀 `git merge --ff-only` 💥 ➡️ 🛑❓🧑‍🤝‍🧑🆔❓ 🚫⏪
🚫🏠🛠️☝️ ➡️ 1️⃣🅱️

1️⃣🅱️ 🌿🛠️🥈

📍
🥇 🧑‍🤝‍🧑📜📂
🥈 📂✔️ 👑 `.worktrees`
   ```bash
   ls -d .worktrees 2>/dev/null
   ls -d worktrees 2>/dev/null
   ```
🥉 🆕📂 `.worktrees/` 🏠🔝

🛡️ 📂🏠⬅️☝️ 📂🌍 ➡️ 🙈 `128`
🙈🌿❓
```bash
git check-ignore -q "<project-local-worktree-dir>/"
```
`0` ➡️ 🏃
`1` ➡️ ➕ `.gitignore` ⏩ 💾 ⏩ 🏃
🤷 🚫💾🌳📄📄

🏗️🌳
```bash
worktree_path="$LOCATION/$BRANCH_NAME"

git worktree add "$worktree_path" -b "$BRANCH_NAME"
cd "$worktree_path"
```
🏖️🚫👍 ➡️ 🗣️🧑‍🤝‍🧑 🏖️🚫🌳 ➕ 📍🏚️🔨 ⏩ 2️⃣📦 ⏩ 3️⃣🧪

2️⃣ 📦
```bash
if [ -f package.json ]; then npm install; fi

if [ -f Cargo.toml ]; then cargo build; fi

if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
if [ -f poetry.lock ] || grep -q '\[tool\.poetry\]' pyproject.toml 2>/dev/null; then poetry install; fi

if [ -f go.mod ]; then go mod download; fi
```

3️⃣ 🧪📸
🏃🧪💯 `npm test` 🔀 `cargo test` 🔀 `pytest` 🔀 `go test ./...`
🔴 ➡️ 📰 ⏩ ❓🏃🔀🔍
🟢 ➡️ 📣✔️
```
Worktree ready at <full-path>
Tests passing (<N> tests, 0 failures)
Ready to implement <feature-name>
```

⚡
🌳✔️ ➡️ 🙈🏗️
🪆 ➡️ 🏠🌿
🏠🛠️ ➡️ 🏃
🚫🏠🛠️ ➡️ 🌿🛠️
`.worktrees/` ➡️ 🔍🙈🌿
`worktrees/` ➡️ 🔍🙈🌿
📂📂 ➡️ `.worktrees/`
🚫📂 ➡️ 📜❓ ⏩ `.worktrees/`
🚫🙈🌿 ➡️ ➕ `.gitignore` 💾
🏖️🚫👍 ➡️ 📍🔨
🧪🔴 ➡️ 📰❓
🚫 `package.json` 🚫 `Cargo.toml` ➡️ 🙈📥
🗺️🏠🏠🏠 ➡️ 🌳🌳🌳 🏷️🟰

🙃💬
💬🚫🌳☀️ ➡️ 0️⃣🏃 👀🤥
💬 `git worktree add` 🏎️ ➡️ 🏠🛠️👑 👻💥🥇
💬🙈🌿🤞 ➡️ `git check-ignore` 🌳💾💥
💬📂🏷️🎲 ➡️ 📜 ⏩ 📂✔️ ⏩ `.worktrees/`
💬🆕🧪🔜 ➡️ 🧪☀️ 🔴⏩🧑‍🤝‍🧑⚖️
