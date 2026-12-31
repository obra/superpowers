---
name: using-git-worktrees
description: Use when starting feature work that needs isolation from current workspace or before executing implementation plans - ensures an isolated workspace exists via native tools or git worktree fallback
---

隔离 worktree

概览
隔离实现: 原生工具第 1, git 工具第 2
核心: 查隔离, 再原生工具, 再 git 工具, 不与 harness 对抗
开始时宣布 `I'm using the using-git-worktrees skill to set up an isolated workspace.`

0. 已隔离?
```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
START_HEAD=$(git rev-parse --verify HEAD 2>/dev/null || echo unborn)
printf 'GIT_DIR=%s\nGIT_COMMON=%s\nBRANCH=%s\nSTART_HEAD=%s\n' "$GIT_DIR" "$GIT_COMMON" "$BRANCH" "$START_HEAD"
```
记下打印的 `START_HEAD`

submodule? 打印路径 -> submodule = 普通 checkout != worktree
```bash
git rev-parse --show-superproject-working-tree 2>/dev/null
```
`GIT_DIR != GIT_COMMON` + 不是 submodule -> 已在 worktree 中, 再步骤 2, 不在 worktree 里建 worktree
   有名分支 -> ``Already in isolated workspace at `<path>` on branch `<name>`.``
   detached HEAD -> ``Already in isolated workspace at `<path>` (detached HEAD, externally managed). Branch creation needed at finish time.``
`GIT_DIR == GIT_COMMON` | submodule -> 普通 checkout
   指令中有人类搭档的偏好 -> 遵循, 不问
   无指令 -> `Would you like me to set up an isolated worktree? It protects your current branch from changes.`
   拒绝 -> 原地实现, 再步骤 2

1. 建立隔离

1a. 原生工具第 1
`EnterWorktree` | `create_worktree` | `/worktree` | `--worktree` | 任何类似的? -> 有, 用它
  工具接受 commit ID? 是 -> 带 `<START_HEAD>` 运行工具 | 否 -> 运行工具
  是或否 -> 步骤 2 前都必须查 commit ID, 见下
原生工具 -> 处理位置, 分支, 清理 | `git worktree add` -> harness 看不到的幽灵状态
新 worktree 已建: 查 commit ID, 步骤 2, 步骤 3, 全部工作 -> 在新 worktree, 不在旧处
  `EnterWorktree` -> 把你移入 worktree
  `create_worktree` -> 只给 worktree 路径 -> 你自己进入 worktree

步骤 2 前查 commit ID, 在新 worktree 中. `unborn` -> 跳过
原因: 原生工具 -> 可能从远端默认分支开始 -> 缺未 push 的 commit, 缺计划
```bash
if [ "$(git rev-parse HEAD)" != "<START_HEAD>" ]; then
    if git merge-base --is-ancestor HEAD "<START_HEAD>"; then
        git merge --ff-only "<START_HEAD>"
    elif ! git merge-base --is-ancestor "<START_HEAD>" HEAD; then
        echo "DIVERGED: worktree=$(git rev-parse --short HEAD) start=<START_HEAD>"
    fi
fi
```
`DIVERGED:` | `git merge --ff-only` 失败 -> 停, 问搭档用哪个 commit, 不 reset
仅当无原生工具 -> 1b

1b. Git 工具第 2

位置
第 1. 搭档指令中的目录
第 2. 已有目录, `.worktrees` 优先
   ```bash
   ls -d .worktrees 2>/dev/null
   ls -d worktrees 2>/dev/null
   ```
第 3. 仓库根目录新建目录 `.worktrees/`

安全: 仅限仓库内的目录. 仓库外的目录 -> 跳过检查 (它退出 `128`)
已 gitignore?
```bash
git check-ignore -q "<project-local-worktree-dir>/"
```
`0` -> 继续
`1` -> 加入 `.gitignore` 再 commit, 再继续
原因: 不把 worktree 文件 commit 进去

创建 worktree
```bash
worktree_path="$LOCATION/$BRANCH_NAME"

git worktree add "$worktree_path" -b "$BRANCH_NAME"
cd "$worktree_path"
```
`git worktree add` 权限错误 = 沙箱拒绝 -> 告诉搭档沙箱挡住了 worktree + 在旧处实现, 再步骤 2 设置, 再步骤 3 测试

2. 设置
```bash
if [ -f package.json ]; then npm install; fi

if [ -f Cargo.toml ]; then cargo build; fi

if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
if [ -f poetry.lock ] || grep -q '\[tool\.poetry\]' pyproject.toml 2>/dev/null; then poetry install; fi

if [ -f go.mod ]; then go mod download; fi
```

3. 基线测试
跑全套测试 `npm test` | `cargo test` | `pytest` | `go test ./...`
失败 -> 报告, 再问: 继续 | 调查
通过 -> 宣布就绪
```
Worktree ready at <full-path>
Tests passing (<N> tests, 0 failures)
Ready to implement <feature-name>
```

速查
已在 worktree -> 跳过创建
submodule -> 普通 checkout
有原生工具 -> 用它
无原生工具 -> git 工具
`.worktrees/` -> 查是否 gitignore
`worktrees/` -> 查是否 gitignore
两个目录都有 -> `.worktrees/`
无目录 -> 有指令?, 再 `.worktrees/`
未 gitignore -> 加入 `.gitignore` commit
沙箱拒绝 -> 原地实现
测试失败 -> 报告, 问
无 `package.json` 无 `Cargo.toml` -> 跳过安装
计划跨多个仓库 -> 每个仓库建 worktree, 分支同名

借口
"显然不在 worktree" -> 跑步骤 0, 表象会骗人
"`git worktree add` 更快" -> 原生工具优先, 幽灵状态, 先原生
"大概已 gitignore" -> `git check-ignore` 否则 worktree 被 commit, 出问题
"目录名随便" -> 指令, 再已有目录, 再 `.worktrees/`
"全新的, 以后测试" -> 现在测试. 失败, 再由搭档决定
