---
name: subagent-driven-development
description: Use when executing implementation plans with independent tasks in the current session
---

Subagent 工厂

任务 -> 全新实现者 subagent, 再审查者 subagent 查 spec + 质量, 重复. 最后: 整分支审查
原因: subagent 上下文隔离, 专注, 不含聊天记录, 保护你的上下文
核心: 每个任务全新 subagent + 任务审查 + 分支审查 = 质量, 快
安静: 工具调用之间 1 行
持续推进, 不为人类搭档停顿, 不问 "继续吗?"
裁定, 不阻塞不等待: 冲突, 不清楚, 计划有错 -> 你裁定. spec 第 1, 计划第 2, 你的判断第 3
ledger `Ruling: <what you decided> — <why> — <what it costs if wrong>`
裁定错 -> 返工, OK | 等搭档回答 -> 浪费一天, 代价高
仅这 4 种情况停 -> 问搭档
  1. 破坏性 | 不可逆, 任一
  2. 任何安全敏感动作
  3. 离开 worktree 影响外界, 先问 `git merge` | `git push` 到共享分支 | 部署, 发布
  4. 计划坏到每条路都是猜

何时
有计划?
  否 -> 手工做 | 先头脑风暴
  是 -> 任务独立?
    否, 有关联 -> 手工做 | 先头脑风暴
    是 -> 搭档选了内联执行 | 无 subagent 工具?
      是 -> `superpowers:executing-plans`
      否 -> `superpowers:subagent-driven-development`
对比 `superpowers:executing-plans`
每个任务全新 subagent, 无上下文污染 | 1 个上下文
每个任务审查 | 最后审查
贵 | 便宜
两者相同: 同一聊天, 同一计划目录, 同一 ledger + 任务接任务, 不停顿

计划循环
worktree skill, 再查 ledger, 再读计划, 再扫描冲突
任务
  实现者 subagent <- `implementer-prompt.md`
  实现者提问? 是 -> 带上下文回答
  实现者实现, 测试, commit, 自审
  审查包, 再审查者 subagent <- `task-reviewer-prompt.md`
  spec OK + 质量 OK?
    否 -> 读 `references/fix-loop.md` 重复 -> OK | 到轮数上限时搁置
    是 -> ledger, 勾选
还有任务? 是 -> 下个任务
还有任务? 否 -> 读 `references/final-review.md`
干净 -> 只删本计划的目录
`superpowers:finishing-a-development-branch`

先设置
`superpowers:using-git-worktrees` -> 隔离工作区, 绝不用 `main` 绝不用 `master` 除非搭档同意
任务 1 前读 `references/branch-guard.md`
上下文压缩 -> 记忆没了 -> 任务重做, 代价很高 -> ledger 优先, todo 其次
`bash scripts/sdd-workspace PLAN_FILE` 用绝对路径, 在你实现用的 worktree 运行, 脚本在此 skill 目录 -> `<repo-root>/.superpowers/sdd/` 仅本计划的目录: ledger, brief, 报告, 审查包. 绝不用别的计划的目录
ledger `<workspace>/progress.md` 存在 -> 先读 `references/resuming.md`
新 ledger 第 1 行 `# SDD ledger — plan: <plan file path>`
上下文压缩 -> ledger + `git log` 胜过过时记忆
`git clean -fdx` -> 计划目录没了 -> 从 `git log` 取任务, 裁定丢失, Minor 丢失
读计划一次 + 记下 `Global Constraints` 再读 spec, 再每个任务建 todo
无 spec -> ledger 注明无 spec + 裁定是暂定的
读 `references/preflight.md` 再扫描冲突, 再 ledger

模型选择
能胜任的最小模型 -> 更便宜
小实现, 1-2 个文件, spec 完整 -> 便宜模型
实现涉及多文件衔接, 调试 -> 中档模型
架构, 设计, 整分支审查 -> 最强模型
审查者 -> 按 diff 大小, 复杂度, 风险选模型. 小的再审查 -> 便宜 | 中档模型
修复第 4-5 轮 -> 全新实现者, 模型比卡住的高 1+ 档
始终指定模型, 不指定 -> 用贵模型
轮次数比 token 单价重要, 因为便宜模型 -> 2-3 倍轮次 -> 更贵
审查者 + 按文字描述工作的实现者 -> 最低用中档模型
实现者任务已有完整代码 -> 便宜模型

任务循环
多个同类小任务 -> 先读 `references/batching.md`
上下文会填满 -> 交文件, 不贴文本
等 subagent 时: 不轮询, 不无声地无限等
  有其他工作 -> 做
  空闲 -> 等 `5-10 minutes` 再报 1 行状态, 再列出 subagent, 再若 subagent 完成但没出声 -> 去取它的报告, 重复

1. 实现者 subagent
起始 commit `BASE` <- `git rev-parse HEAD` 先记下
brief `bash scripts/task-brief PLAN_FILE N` 用绝对路径, 在你实现用的 worktree 运行, 脚本在此 skill 目录 -> 打印文件路径 -> 实现者
prompt 1. 任务处于什么位置, 1 行
prompt 2. brief 路径 `read this first — it is your requirements, with the exact values to use verbatim`
prompt 3. 之前的任务 -> brief 里没有的接口 + 决定
prompt 4. 你对不清楚处的裁定
prompt 5. 报告路径, 报告约定
精确值 + 签名 + 测试 -> 只在 brief 中, subagent 不读整个计划
brief `…/task-N-brief.md` -> 报告 `…/task-N-report.md`
报告文件 <- 实现者写全部内容 | 只返回状态, commit, 1 行测试摘要, 顾虑
prompt 只含 1 个任务, 无过往历史
实现者: 不用 subagent, 不用审查者 subagent
之前的任务在同一处有搁置的发现 -> prompt 指向 ledger 的搁置行
记下实现者 ID -> 修复第 1 2 3 轮恢复它
实现者不并行, 会冲突
prompt 模板 `implementer-prompt.md`

2. 报告
`DONE` -> `bash scripts/review-package PLAN_FILE BASE HEAD` 用绝对路径, 在你实现用的 worktree 运行, 脚本在此 skill 目录, 不用 `HEAD~1` -> 打印文件路径 -> 审查者 subagent
`DONE_WITH_CONCERNS` | `NEEDS_CONTEXT` | `BLOCKED` -> 始终读 `references/handling-reports.md`
实现者提问 -> 清楚 + 完整地回答, 不催实现者

3. 审查
始终审查每个任务, 绝不跳过, 必须 spec OK + 质量 OK, 自审 != 审查, 报告缺任一结论 -> 拒收
审查包文件 -> 审查者, 不进你的上下文. 用记下的 `BASE` 不用 `HEAD~1`. 无审查包 -> 不审查
无 `bash` -> `BASE` 到 `HEAD` `git log` + `git diff --stat` + `git diff -U10` -> 1 个唯一命名的文件
审查者 <- brief + 报告 + 审查包 + 全局约束
全局约束逐字 <- 计划, spec: 值, 格式, 关系
审查者 prompt: 不提开放式要求, 除非任务给出具体理由
不要求重跑实现者跑过的测试 <- 代码相同, 报告 = 证据
绝不让审查者噤声, 绝不预先定级为 Minor. 认为发现有错 -> 审查者照报, 再由你裁定
若你写了 `do not flag` | `don't treat X as a defect` | `at most Minor` | `the plan chose` -> 停
`⚠️ Cannot verify from diff` -> 完成任务前读 `references/cannot-verify.md`
prompt 模板 `task-reviewer-prompt.md`

4. 修复循环
spec 不合格 | `Critical` | `Important` | 已证实的 cannot-verify 项 -> 读 `references/fix-loop.md` 照做
每轮 -> 重读它, 记忆会过时

5. 完成任务
干净 -> ledger `Task <N>: complete (commits <base7>..<head7>, review clean)`
到轮数上限 -> ledger `Task <N>: complete (commits <base7>..<head7>, <K> parked)`
勾选, 再下个任务
Critical | Important 未解决 + 没修 + 没在上限时裁定搁置 -> 不进下个任务

最终审查
所有任务完成 -> 读 `references/final-review.md` 照做, 再必须 `superpowers:finishing-a-development-branch`

借口
"spec 差不多满足, 行了" -> spec 有缺口 = 未完成 -> 修 | 到上限时裁定
"我来修" -> 污染上下文, 跳过审查 -> 恢复实现者
"再来 1 轮" -> 超过上限的轮次 = 结构性失败 -> 裁定
"审查者总能找到新问题" -> 再审查范围 = 仅该修复
  未动代码中的新发现 -> ledger, 不加轮次
  修复中的新发现 -> 再一轮, 读 `references/fix-loop.md`
"发现有错, 丢掉" -> 仅到上限时裁定 + ledger, 绝不悄悄丢掉
"小修复, 跳过审查" -> 每轮 = 审查, 必须
"审查慢" -> 无审查的循环 = 空转, 浪费. 审查 = 刹车 + 方向盘
"ledger 太重" -> ledger 能挺过上下文压缩
"实现者开了审查者, 赚了" -> 重复审查, 浪费, 代价高 = 缺陷 -> 指出来
