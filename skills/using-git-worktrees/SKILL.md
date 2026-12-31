---
name: using-git-worktrees
description: Use when starting feature work that needs isolation from current workspace or before executing implementation plans - ensures an isolated workspace exists via native tools or git worktree fallback
---

隔離worktree

概要
隔離して構築: 第1 native tool, 第2 git tool
核心: 隔離確認, 次にnative tool, 次にgit tool, harnessと争わない
開始時に宣言 `I'm using the using-git-worktrees skill to set up an isolated workspace.`

0. 隔離済み?
```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
START_HEAD=$(git rev-parse --verify HEAD 2>/dev/null || echo unborn)
printf 'GIT_DIR=%s\nGIT_COMMON=%s\nBRANCH=%s\nSTART_HEAD=%s\n' "$GIT_DIR" "$GIT_COMMON" "$BRANCH" "$START_HEAD"
```
出力された `START_HEAD` を記録

submodule? path出力 -> submodule = 通常checkout != worktree
```bash
git rev-parse --show-superproject-working-tree 2>/dev/null
```
`GIT_DIR != GIT_COMMON` + submoduleでない -> 既にworktree内, 次に手順2, worktree内にworktreeを作らない
   名前付きbranch -> ``Already in isolated workspace at `<path>` on branch `<name>`.``
   detached HEAD -> ``Already in isolated workspace at `<path>` (detached HEAD, externally managed). Branch creation needed at finish time.``
`GIT_DIR == GIT_COMMON` | submodule -> 通常checkout
   指示に人間の相棒の希望あり -> 従う, 質問しない
   指示なし -> `Would you like me to set up an isolated worktree? It protects your current branch from changes.`
   no -> その場で構築, 次に手順2

1. 隔離作成

1a. 第1 native tool
`EnterWorktree` | `create_worktree` | `/worktree` | `--worktree` | 類似のもの? -> yes, 使う
  toolがcommit IDを取る? yes -> `<START_HEAD>` 付きでtool実行 | no -> tool実行
  yesでもnoでも -> 手順2前に下記のcommit ID確認必須
native tool -> 場所, branch, 片付けを担う | `git worktree add` -> harnessに見えない幽霊状態
新worktree作成後: commit ID確認, 手順2, 手順3, 全作業 -> 元の場所ではなく新worktree内
  `EnterWorktree` -> worktree内へ移動してくれる
  `create_worktree` -> worktree pathを返すのみ -> 自分でworktreeへ移動

手順2前にcommit ID確認, 新worktree内で. `unborn` -> 省略
理由: native tool -> remoteの既定branchから始まるかも -> 未push commitがない, 計画がない
```bash
if [ "$(git rev-parse HEAD)" != "<START_HEAD>" ]; then
    if git merge-base --is-ancestor HEAD "<START_HEAD>"; then
        git merge --ff-only "<START_HEAD>"
    elif ! git merge-base --is-ancestor "<START_HEAD>" HEAD; then
        echo "DIVERGED: worktree=$(git rev-parse --short HEAD) start=<START_HEAD>"
    fi
fi
```
`DIVERGED:` | `git merge --ff-only` 失敗 -> 停止, どのcommitか相棒に質問, resetしない
native toolがない場合のみ -> 1b

1b. 第2 git tool

場所
第1. 相棒の指示にあるdir
第2. 既存dir, `.worktrees` 優先
   ```bash
   ls -d .worktrees 2>/dev/null
   ls -d worktrees 2>/dev/null
   ```
第3. 新dir `.worktrees/` をrepo直下に

安全確認: repo内のdirのみ. repo外のdir -> 確認省略 (`128` で終了する)
gitignore済み?
```bash
git check-ignore -q "<project-local-worktree-dir>/"
```
`0` -> 続行
`1` -> `.gitignore` に追加, 次にcommit, 次に続行
理由: worktreeのfileをcommitしない

worktree作成
```bash
worktree_path="$LOCATION/$BRANCH_NAME"

git worktree add "$worktree_path" -b "$BRANCH_NAME"
cd "$worktree_path"
```
`git worktree add` 権限error = sandboxが拒否 -> sandboxがworktreeを阻止したと相棒に伝える + 元の場所で構築, 次に手順2準備, 次に手順3 test

2. 準備
```bash
if [ -f package.json ]; then npm install; fi

if [ -f Cargo.toml ]; then cargo build; fi

if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
if [ -f poetry.lock ] || grep -q '\[tool\.poetry\]' pyproject.toml 2>/dev/null; then poetry install; fi

if [ -f go.mod ]; then go mod download; fi
```

3. 基準test
全test実行 `npm test` | `cargo test` | `pytest` | `go test ./...`
失敗 -> 報告, 次に質問: 続行 | 調査
合格 -> 準備完了を宣言
```
Worktree ready at <full-path>
Tests passing (<N> tests, 0 failures)
Ready to implement <feature-name>
```

早見
既にworktree内 -> 作成省略
submodule -> 通常checkout
native toolあり -> 使う
native toolなし -> git tool
`.worktrees/` -> gitignore確認
`worktrees/` -> gitignore確認
両dirあり -> `.worktrees/`
dirなし -> 指示?, 次に `.worktrees/`
gitignoreなし -> `.gitignore` に追加 commit
sandboxが拒否 -> その場で構築
test失敗 -> 報告, 質問
`package.json` なし `Cargo.toml` なし -> install省略
計画が多repoにまたがる -> 各repoにworktree, 同じbranch名

言い訳
"明らかにworktree内ではない" -> 手順0を実行, 見た目は嘘をつく
"`git worktree add` が速い" -> native tool優先, 幽霊状態, 先にnative
"たぶんgitignore済み" -> `git check-ignore` しないとworktreeがcommitされ, 壊れる
"dir名は何でも" -> 指示, 次に既存dir, 次に `.worktrees/`
"新品, testは後で" -> 今test. 失敗, 次に相棒が決める
