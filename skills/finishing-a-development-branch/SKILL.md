---
name: finishing-a-development-branch
description: Use when implementation is complete, all tests pass, and you need to decide how to integrate the work
---

完成分支

核心: 测试 -> 检查工作区 -> 给菜单 -> 执行所选 -> 清理
开始时宣布 `I'm using the finishing-a-development-branch skill to complete this work.`

未 commit 的文件 = 绝不删
`git status --porcelain` 未 commit 的文件 -> 只存在于此, 不在分支, 不在历史, 无法恢复
绝不用下列任一删除未 commit 的文件: `rm` | `git clean` | `git stash` | `git checkout` | `git restore` | `git worktree remove --force`
  OK: 用 `git checkout <base-branch>` 切换分支
`Clean up` | `remove the worktree` | `delete the branch` != 人类搭档说了删那些文件
问题没得到回答 -> 保留文件, 保留 worktree, 再做其余的, 再在最终消息列出文件 + 问题

1. 测试
跑全套测试 `npm test` | `cargo test` | `pytest` | `go test ./...` 仅在要合并的 worktree 中
失败 -> 停, 不给菜单
```
Tests failing (<N> failures). Must fix before completing:

[Show failures]
```
通过 -> 步骤 2

2. 检查工作区
现在就记下, 在 worktree 中, 在你去主仓库之前
```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
WORKTREE_PATH=$(git rev-parse --show-toplevel)
```
`GIT_DIR != GIT_COMMON` -> 列出只存在于此的文件
```bash
git status --porcelain -uall
```
有文件 -> 搭档在步骤 6 决定如何处理, 在此之前不清理 worktree. 测试, 菜单, 合并现在继续

superpowers 目录被 gitignore -> 在 worktree 根目录查找
```bash
find .superpowers/sdd .superpowers/brainstorm -mindepth 1 -maxdepth 1 -type d 2>/dev/null || true
```
有目录 -> 搭档在步骤 6 决定如何处理, 在此之前不清理 worktree. 测试, 菜单, 合并现在继续

`GIT_DIR == GIT_COMMON` = 普通仓库 -> 始终 3 项菜单, 不清理 worktree
`GIT_DIR != GIT_COMMON` + 有名分支 -> 3 项菜单, 是否清理看 worktree 归谁, 步骤 6
`GIT_DIR != GIT_COMMON` + detached HEAD -> 2 项菜单, 不合并, 保留 worktree

3. 基础分支
计划, 聊天, 或分支上游写明 -> 基础分支 | 不确定 -> `This branch split from <your best guess> - is that correct?`
合并到错误的基础分支 = 代价很高 -> 先确认基础分支, 再合并

4. 菜单
普通仓库 | worktree 在有名分支 ->
```
Implementation complete. What would you like to do?

1. Merge back to <base-branch> locally
2. Push and create a Pull Request
3. Keep the branch as-is (I'll handle it later)

Which option?
```
worktree 为 detached HEAD ->
```
Implementation complete. You're on a detached HEAD (externally managed workspace).

1. Push as new branch and create a Pull Request
2. Keep as-is (I'll handle it later)

Which option?
```
菜单逐字给出, 不加删除选项, 等搭档

5. 执行所选

1. 本地合并
```bash
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"

git checkout <base-branch>
git pull
git merge <feature-branch>

<test command>
```
失败 -> 停, 保留 worktree, 保留分支, 调查, 没 push 所以可恢复
通过 -> 步骤 6, 再删分支
```bash
git branch -d <feature-branch>
```

2. Push + PR
有名分支 -> `git push -u origin <feature-branch>`
detached HEAD -> `git push origin HEAD:refs/heads/<new-branch>`
开 PR -> `<base-branch>` 用代码托管平台的 CLI | push 输出中的链接 + 遵循仓库的 PR 模板, 再把链接给搭档
计划执行的最终消息有推迟的 Minor | 搁置的发现 -> 清单复制到 PR 正文 `Deferred items`
始终保留 worktree -> 直到 PR 合并

3. 保留
报告 `Keeping branch <name>. Worktree preserved at <path>.`

丢弃工作 <- 仅当搭档说要删除
```
This will permanently delete:
- Branch <name>
- All commits: <commit-list>
- Worktree at <path>

Type 'discard' to confirm.
```
等搭档亲自输入 `discard` 完全一致 ->
```bash
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"
```
再步骤 6, 再强制删分支
```bash
git branch -D <feature-branch>
```

6. 清理 worktree
选项 1 清理, 已确认丢弃 -> 清理, 选项 2 不清理, 选项 3 不清理
位于主仓库根目录, 不在 worktree 内 + 用步骤 2 记下的 `GIT_DIR` `GIT_COMMON` `WORKTREE_PATH`
`GIT_DIR == GIT_COMMON` -> 完成
`WORKTREE_PATH` 在 `.worktrees/` | `worktrees/` | 搭档指令写明的 worktree 目录中 -> 你清理
必须两项都查: 0 文件, 0 目录
`git -C "$WORKTREE_PATH" status --porcelain -uall`
`find "$WORKTREE_PATH/.superpowers/sdd" "$WORKTREE_PATH/.superpowers/brainstorm" -mindepth 1 -maxdepth 1 -type d 2>/dev/null || true`
警告: `git worktree remove` -> 会悄悄删除 `.superpowers/`
两项都干净 ->
```bash
git worktree remove "$WORKTREE_PATH"
git worktree prune
```
`contains modified or untracked files` | 步骤 2 找到文件 -> 停止清理, 保留 worktree, 文件, 分支, 再问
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
搭档选了 -> 只做所选, 再两项都重查: 0 文件, 0 目录 -> 移除 worktree
没回答 -> `d` 保留 worktree
绝不推荐 `c`, 绝不替搭档选它
文件删了 -> 永远没了, 绝不说可恢复
`.superpowers/` = 临时内容 -> 搭档选: 移到 `<main repo root>` | 删除 | 保留. 不 commit, 绝不 `git add -f`
别人的 worktree -> 保留 | 有退出工具 -> 用它

速查
1. 合并=是, push=否, 保留 worktree=否, 删分支=是
2. 合并=否, push=是, 保留 worktree=是, 删分支=否
3. 合并=否, push=否, 保留 worktree=是, 删分支=否
丢弃, 仅当被要求: 合并=否, push=否, 保留 worktree=否, 强制删分支

借口
"之前测试通过了" -> 现在跑测试
"搭档肯定想合并" -> 给菜单, 等
"完成了, 提议删除?" -> 菜单逐字给出
"搭档同意删除了" -> 只认亲自输入的 `discard`
"PR 已 push, worktree 过时" -> 为 PR 后续轮次保留 worktree
"别人的 worktree 过时了" -> 只限 `.worktrees/` | `worktrees/` | 搭档指令写明的 worktree 目录, 不碰别人的 worktree
"被拒 -> `--force`" -> 毁掉文件, 问搭档
"先删文件 -> 不用 `--force`" -> 删文件 = `--force` = 丢失 -> 展示清单, 问搭档
"同意清理就包括文件" -> 搭档没看过文件, 问
"没回答 -> 我决定" -> 沉默 != 同意, 保留
"笔记是垃圾" -> 对搭档可能有价值, 问
"历史能恢复" -> 未 commit = 不在历史 = 丢失
"合并后测试失败是偶发" -> 停, 调查
"基础分支 = main" -> 查, 问
"push 被拒 -> force" -> 远端变了, 去看. 仅当搭档说了才 force
