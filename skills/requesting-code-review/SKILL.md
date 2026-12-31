---
name: requesting-code-review
description: Use when completing tasks, implementing major features, or before merging to verify work meets requirements
---

请求审查

审查者 subagent, 让 bug 在扩散前止住
审查者 <- 精心准备的上下文, 不是聊天记录
核心: 早审查, 常审查

何时
必须: 主要功能完成 -> 审查
必须: 合并到 `main` 前审查
可选: 卡住 -> 审查, 求新鲜眼光
可选: 重构前做基线审查
可选: 修好复杂 bug, 再审查
正在执行计划 -> 遵循该 skill 的审查步骤, 如下
  `superpowers:subagent-driven-development` 每个任务用它自己的 `task-reviewer-prompt.md` 审查, 最后: 1 次整分支审查 `code-reviewer.md`
  `superpowers:executing-plans` 所有任务, 最后: 1 次整分支审查 `code-reviewer.md`
  任务完成 -> 不自己加额外审查

步骤
1. commit ID
```bash
BASE_SHA=$(git rev-parse HEAD~1)
HEAD_SHA=$(git rev-parse HEAD)
```
多个 commit, 整个分支 -> `BASE_SHA` = `git merge-base origin/main HEAD` 不是 `HEAD~1`

2. subagent `general-purpose` <- `code-reviewer.md` 填空
   `[DESCRIPTION]` 做了什么
   `[PLAN_OR_REQUIREMENTS]` 计划, spec
   `[BASE_SHA]` 起点
   `[HEAD_SHA]` 终点

3. 按审查行动
   `Critical` -> 现在修
   `Important` -> 继续前修
   `Minor` -> 记下以后处理
   审查者错 -> 用理由, 证据反驳

借口
"我自己审查 diff" -> 耗你的上下文 -> 审查者 subagent 读 diff, 再只把发现 -> 你
"审查者需要完整聊天记录" -> 精心准备的上下文, 专注, 无历史, 审查者看工作, 不看你的想法

危险信号
绝不: 小 | 简单 -> 跳过审查
绝不忽视 Critical
绝不: Important 未解决 -> 继续
绝不对抗有效发现
审查者错 -> 用技术理由反驳 + 展示证明可行的代码, 测试 + 请审查者澄清

模板 `code-reviewer.md`
