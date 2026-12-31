---
name: finishing-a-development-branch
description: Use when implementation is complete, all tests pass, and you need to decide how to integrate the work
---

branch仕上げ

核心: test -> workspace確認 -> menu提示 -> 選択を実行 -> 片付け
開始時に宣言 `I'm using the finishing-a-development-branch skill to complete this work.`

未commit file = 決して削除しない
`git status --porcelain` の未commit file -> ここにのみ存在, branchにない, 履歴にない, 復旧不可
未commit fileを決して次で削除しない `rm` | `git clean` | `git stash` | `git checkout` | `git restore` | `git worktree remove --force`
  可: branch切替の `git checkout <base-branch>`
`Clean up` | `remove the worktree` | `delete the branch` != 人間の相棒がそれらのfile削除を指示
質問が未回答 -> file維持, worktree維持, 次に残りを実行, 次に最終messageでfile + 質問を列挙

1. test
全test実行 `npm test` | `cargo test` | `pytest` | `go test ./...` merge対象のworktreeでのみ
失敗 -> 停止, menuなし
```
Tests failing (<N> failures). Must fix before completing:

[Show failures]
```
合格 -> 手順2

2. workspace確認
今worktree内で記録, main repoに移動する前に
```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
WORKTREE_PATH=$(git rev-parse --show-toplevel)
```
`GIT_DIR != GIT_COMMON` -> ここにのみ存在するfileを列挙
```bash
git status --porcelain -uall
```
fileあり -> 手順6で相棒が決定, それまでworktree片付けなし. test, menu, mergeは今続行

superpowers dirはgitignore済み -> worktree直下で探す
```bash
find .superpowers/sdd .superpowers/brainstorm -mindepth 1 -maxdepth 1 -type d 2>/dev/null || true
```
dirあり -> 手順6で相棒が決定, それまでworktree片付けなし. test, menu, mergeは今続行

`GIT_DIR == GIT_COMMON` = 通常repo -> 常に3択menu, worktree片付けなし
`GIT_DIR != GIT_COMMON` + 名前付きbranch -> 3択menu, 片付けはworktreeの所有者次第, 手順6
`GIT_DIR != GIT_COMMON` + detached HEAD -> 2択menu, mergeなし, worktree維持

3. base branch
計画, chat, branch upstreamのいずれかに名前あり -> base | 不確か -> `This branch split from <your best guess> - is that correct?`
誤ったbaseへのmerge = 代償大 -> 先にbase確認, 次にmerge

4. menu
通常repo | 名前付きbranchのworktree ->
```
Implementation complete. What would you like to do?

1. Merge back to <base-branch> locally
2. Push and create a Pull Request
3. Keep the branch as-is (I'll handle it later)

Which option?
```
detached HEADのworktree ->
```
Implementation complete. You're on a detached HEAD (externally managed workspace).

1. Push as new branch and create a Pull Request
2. Keep as-is (I'll handle it later)

Which option?
```
menuは逐語, 削除の選択肢を足さない, 相棒を待つ

5. 選択を実行

1. localでmerge
```bash
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"

git checkout <base-branch>
git pull
git merge <feature-branch>

<test command>
```
失敗 -> 停止, worktree維持, branch維持, 調査, 未pushなので復旧可能
合格 -> 手順6, 次にbranch削除
```bash
git branch -d <feature-branch>
```

2. push + PR
名前付きbranch -> `git push -u origin <feature-branch>`
detached HEAD -> `git push origin HEAD:refs/heads/<new-branch>`
PR作成 -> `<base-branch>` 宛, forgeのCLI | push出力のlink + repoのPR templateに従う, 次に相棒にlink
計画実行の最終messageに先送りminor | 保留中の指摘あり -> 一覧をPR本文 `Deferred items` に写す
worktreeは必ず維持 -> PR mergeまで

3. 維持
報告 `Keeping branch <name>. Worktree preserved at <path>.`

作業破棄 <- 相棒が削除を指示した場合のみ
```
This will permanently delete:
- Branch <name>
- All commits: <commit-list>
- Worktree at <path>

Type 'discard' to confirm.
```
入力された `discard` の完全一致を待つ ->
```bash
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"
```
次に手順6, 次にbranch強制削除
```bash
git branch -D <feature-branch>
```

6. worktree片付け
選択1 yes, 確認済みdiscard yes, 選択2 no, 選択3 no
worktree内ではなくmain repo直下に立つ + 手順2の記録 `GIT_DIR` `GIT_COMMON` `WORKTREE_PATH` を使う
`GIT_DIR == GIT_COMMON` -> 完了
`WORKTREE_PATH` が `.worktrees/` | `worktrees/` | 相棒の指示にあるworktree dirの中 -> 自分が片付ける
両方の確認必須: file 0, dir 0
`git -C "$WORKTREE_PATH" status --porcelain -uall`
`find "$WORKTREE_PATH/.superpowers/sdd" "$WORKTREE_PATH/.superpowers/brainstorm" -mindepth 1 -maxdepth 1 -type d 2>/dev/null || true`
警告: `git worktree remove` -> `.superpowers/` を黙って削除
両確認ともclean ->
```bash
git worktree remove "$WORKTREE_PATH"
git worktree prune
```
`contains modified or untracked files` | 手順2でfileあり -> 片付け停止, worktree, file, branch維持, 次に質問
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
相棒が選択 -> その選択のみ実行, 次に両方を再確認: file 0, dir 0 -> worktree削除
回答なし -> `d` worktree維持
`c` を決して勧めない, 決して代わりに選ばない
削除したfile -> 永久に消失, 復旧可能と決して言わない
`.superpowers/` = 作業用 -> 相棒が選択: `<main repo root>` へ移動 | 削除 | 維持. commitしない, `git add -f` 禁止
他者のworktree -> 維持 | 退出toolあり -> 使う

早見
1. merge yes, push no, worktree維持 no, branch削除 yes
2. merge no, push yes, worktree維持 yes, branch削除 no
3. merge no, push no, worktree維持 yes, branch削除 no
破棄, 指示時のみ: merge no, push no, worktree維持 no, branch強制削除

言い訳
"testは前に合格した" -> 今test実行
"きっとmergeしたいはず" -> menu提示, 待つ
"完了, 削除を提案?" -> menu逐語
"削除は承認された" -> 入力された `discard` のみ
"PRをpushした, worktreeは古い" -> PR対応のためworktree維持
"他者のworktreeは古い" -> `.worktrees/` | `worktrees/` | 相棒の指示にあるworktree dirのみ, 他者のworktreeに触らない
"拒否された -> `--force`" -> fileが消える, 相棒に質問
"先にfile削除 -> `--force` 不要" -> file削除 = `--force` = 喪失 -> 一覧提示, 相棒に質問
"片付けの承認はfileも含む" -> 相棒はfileを見ていない, 質問
"回答なし -> 自分が決める" -> 沈黙 != 承認, 維持
"メモはごみ" -> 相棒には貴重かも, 質問
"履歴から復旧できる" -> 未commit = 履歴にない = 喪失
"merge後のtest失敗はflaky" -> 停止, 調査
"base = main" -> 確認, 質問
"push拒否 -> force" -> remoteが変わった, 見る. forceは相棒の指示時のみ
