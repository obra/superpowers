---
name: executing-plans
description: Use when executing an implementation plan in the current session as the implementer yourself — your human partner chose inline execution, or no subagent tool is available
---

执行计划

你逐个任务实现计划, 无实现者 subagent, 无逐任务审查者 subagent. 最后: 1 个 subagent 审查整个分支
原因: 1 个上下文 + 1 次审查 = 更便宜
spec <- brief | 记忆 <- ledger | 关卡 <- RED GREEN | 新鲜眼光 <- 最终审查
核心: 计划已想清楚 -> 全部照做 + 测试先 RED 再 GREEN + ledger
绝不在 `main` | `master` 上实现 -> 先建新分支
安静: 工具调用之间 1 行
持续推进, 不为人类搭档停顿
裁定, 不阻塞不等待: 冲突, 不清楚, 计划有错 -> 你裁定. spec 第 1, 计划第 2, 你的判断第 3
ledger `Ruling: <what you decided> — <why> — <what it costs if wrong>`
仅这 4 种情况停 -> 问搭档
  1. 破坏性 | 不可逆, 任一
  2. 任何安全敏感动作
  3. 离开 worktree 影响外界, 先问 = `git merge` | `git push` 到共享分支 | 部署, 发布
  4. 计划坏到每条路都是猜

何时
`superpowers:writing-plans` 完成 + 搭档选了这个
无 subagent 工具, 见 `../using-superpowers/references/` -> 按下文执行, 不假造 subagent
用: 任务大多独立. 不用: 任务紧耦合
搭档选内联 + 计划已完全写明 -> 告诉搭档: 任务用中档模型即可, 最终审查用最强模型
搭档要逐任务审查 | 计划太大, 会上下文压缩 -> 优先 `superpowers:subagent-driven-development` | 长计划在此仍可行, ledger 可恢复, 末尾任务较弱

计划循环
worktree skill, 再 ledger, 再读计划 + spec, 再扫描冲突
任务
  开始任务 -> brief + commit ID, 读 brief
  步骤 RED GREEN, 跑检查, 读输出
  输出 = 预期?
    否, 计划错 -> 裁定 + ledger, 重复
    否, 代码错 -> 调试, 重复
    是, 步骤完成 -> commit
  要求满足?
    否 -> 回到步骤
    是 -> 跑测试记入 ledger, 勾选
还有任务? 是 -> 下个任务
还有任务? 否 -> 整分支审查
裁定每条发现, 再 Critical | Important -> 1 波修复, 先 RED 再 GREEN, 全套测试通过 | Minor -> ledger
干净 -> 只删本计划的目录
`superpowers:finishing-a-development-branch`

先设置
`superpowers:using-git-worktrees` -> 隔离工作区
`git branch --show-current` -> `main` | `master`? -> 编辑前 `git switch -c <plan-file-basename>`, 不停顿
"执行计划" != 同意用 main
仅当搭档明确说可在 `main` 上实现 -> 可在 `main` 上 commit
最终消息 -> 写明分支名
上下文压缩 -> 记忆没了 -> ledger 优先, todo 其次
计划目录 + ledger 与 `superpowers:subagent-driven-development` 共用 -> 可切换执行方式
计划目录 <- `bash ../subagent-driven-development/scripts/sdd-workspace PLAN_FILE` 用绝对路径, 在你实现用的 worktree 运行
  -> `<repo-root>/.superpowers/sdd/<plan-basename>/` 绝不用别的计划的目录
ledger `<workspace>/progress.md` 存在 + 写的是本计划 -> 跳过有 `Task <N>: complete` 的任务, 再运行首个没有它的任务
ledger 写的是别的计划 -> 不碰, 新建 ledger
新 ledger 第 1 行 `# SDD ledger — plan: <plan file path>`
上下文压缩 -> ledger + `git log` 胜过过时记忆
`git clean -fdx` -> 计划目录没了 -> 从 `git log` 取任务, 裁定丢失, Minor 丢失
读计划一次 + 记下 `Global Constraints` 再读 spec, 再每个任务建 todo
无 spec -> ledger 注明无 spec + 裁定是暂定的
任务 1 前必须读 `superpowers:test-driven-development`
检查任务间 `Interfaces` -> ledger 每个 1 行: 产出 vs 使用, 发现, 再有冲突 -> 按 spec 裁定
无共享 -> ledger `Pre-flight: no shared interfaces`

任务循环
上下文会填满: 大输出 -> 写入计划目录的文件, 再读末尾 | 读 brief, 不读整个计划

1. 开始任务
`bash scripts/task-start PLAN_FILE N` 用绝对路径, 在你实现用的 worktree 运行 -> brief + 起始 commit `BASE`
始终读 brief, 记忆 != brief
todo `in_progress`
1 次工具调用 = commit + ledger, 绝不只为 ledger 单独调用

2. 步骤
先 RED 再 GREEN, 按顺序
先写测试, 先跑测试, 看到它失败
首次跑测试就通过 + 代码还没写 -> 测试可疑, 记下发现
跑命令, 再读输出, 再对比 `Expected:`
  是 -> 下一步
  否, 代码错 -> `superpowers:systematic-debugging` 修根因, 不打补丁
  否, 计划错 -> 按 spec 做最小裁定 -> ledger `Task <N>: Ruling: <finding> — <what you decided and why>` -> 继续
  后续任务用同一接口 -> 读 ledger `Ruling:`
按计划 commit, 起点是 `BASE` 不是 `HEAD~1`

3. 检查要求
brief 点名的测试: 存在, 跑过, 输出读过
最近一次测试通过, ledger <- 命令, 退出码, 末行, 日志文件
对比 `Expected:` 与实际输出
实现 != brief, 任何地方 -> 每处差异 1 行 ledger `Ruling:`
必须 `superpowers:verification-before-completion`
有缺口 -> 未完成

4. 完成任务
`bash scripts/task-done PLAN_FILE N BASE -- <test command>` 用绝对路径, 在你实现用的 worktree 运行. `<test command>` = brief 中该任务的全部测试
通过 -> 脚本写 ledger
```
Task <N>: complete (commits <base7>..<head7>, tests: <command> → exit 0 — <last line> (log: task-<N>-tests.log))
```
失败 -> 无 ledger 行
ledger 行已有 -> 勾选, 再下个任务

最终审查
所有任务完成, 再看计划的收尾章节 = 从 `task-brief` 在最后任务后打印的标题起的全部内容, 不在任何 brief 中
  读, 再跑检查, 再对比 `Expected:` 再失败 -> 修, 再做审查包
  计划作者的备注, 自审, 交接 != 步骤
分支起点, 如 `git merge-base main HEAD`
审查包 `bash ../subagent-driven-development/scripts/review-package PLAN_FILE MERGE_BASE HEAD` 用绝对路径, 在你实现用的 worktree 运行 -> 文件
有 subagent 工具 -> `superpowers:requesting-code-review` 审查者 subagent, 明确指定最强模型, `../requesting-code-review/code-reviewer.md` <- 审查包 + 计划 + spec + `Review Focus` (若有, 逐字) + ledger `Ruling:`
绝不跳过审查, 绝不自己扮演审查者
无 subagent 工具 -> 你读 `../requesting-code-review/code-reviewer.md` + 审查包, 再 ledger `Final review: self-review (no subagent tool)` 再在最终消息说明只有自审, 较弱
审查者的严重度 = 建议 -> 你按对人的伤害重新定级, 不因 spec 没提而定级
审查者 `Declined to judge` -> 裁定, ledger 每条 1 行 `Final: Ruling: <behavior the reviewer set aside> — <what a reasonable person using this software gets, and why that stands or why it is now a finding> — <cost if wrong>`
`Critical` `Important` -> 你在一波内修完, 不用修复 subagent
`Minor` -> ledger `Final: minor (deferred): <one-liner>` + 最终消息 `Deferred minors` 不修, 不裁定
仅 1 波修复: 测试 RED, 再 GREEN, 再全套测试通过, 再 ledger `Final: fixed <finding> — <test name> RED→GREEN, suite <N>/<N>`
全套测试失败 -> 修复波未完成
不再审查
不修 -> ledger `Final: Ruling: <finding> — <why the code stands> — <cost if wrong>` -> 搭档

收尾
第 1. ledger `Ruling:` 全部, 按顺序 + 错了的代价 -> 最终消息 `Rulings I made`
   ledger `minor (deferred)` 全部 -> 最终消息 `Deferred minors`
第 2. 干净 + 已 commit -> 只删本计划的目录, 不删别的目录
第 3. `superpowers:finishing-a-development-branch`

借口
"让我执行计划, 所以 main 可以" -> 先建分支
"我记得任务" -> 读 brief
"代码没问题, 跳过 RED" -> 看到失败 = 证据
"只在最后测试" -> 每步都测试
"计划错了, 悄悄改" -> 裁定, ledger, 宣布
"ledger 以后再写" -> 上下文压缩不等人, 每个任务都写 ledger
"停顿?" -> 只有那 4 种停
"我已经看过" -> 看不到自己的疏漏, 用审查者 subagent
"测试大概会过" -> 跑, 输出 = 证据
"subagent 贵, 最后跳过" -> 1 次分支审查 = 最低关卡, 必须, != 额外关卡
"审查者说 Minor" -> 按对人的伤害定级
"修复很明显, 跳过测试" -> 失败的测试 = 证据
"Minor 也修了" -> ledger, 再由搭档决定
