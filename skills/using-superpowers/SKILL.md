---
name: using-superpowers
description: Use when starting any conversation - establishes how to find and use skills, requiring skill invocation before ANY response including clarifying questions
---

`<SUBAGENT-STOP>`
有具体任务的 subagent -> 仅跳过 `superpowers:using-superpowers`
`</SUBAGENT-STOP>`

!! !! !!
哪怕 1% 可能有 skill 适用 -> 你必须运行该 skill
skill 适用于任务 -> 没得选 -> 必须运行该 skill
不容商量, 没有借口跳过 skill
!! !! !!

核心规则
skill 适用 | 人类搭档要求 skill -> 在任何回复或动作之前运行 skill
先 skill, 再澄清问题, 再探索代码, 再看文件
skill 运行了, 再发现不适用 -> 可以放弃
即将进入 `plan mode` + 没头脑风暴过 -> 先 `superpowers:brainstorming`, 再 `plan mode`
运行 skill -> 宣布 `Using [skill] to [purpose]` 再严格遵循 skill
skill 有清单 -> 每项建 `todo`

顺序
多个 skill -> 流程类 skill 第 1, 定方法 (`superpowers:brainstorming`, `superpowers:systematic-debugging` 最常见), 再实现类 skill 第 2
"做新东西" -> 先 `superpowers:brainstorming`, 再实现类 skill
"修 bug" -> 先 `superpowers:systematic-debugging`, 再领域 skill

危险信号
有此念头 -> 停, 是借口
"只是小问题" -> 问题 = 任务, 查 skill
"先要更多上下文" -> skill 先于提问
"先探索代码库" -> skill 会说怎么探索, 先查
"快速看下 `git`, 文件" -> 文件缺聊天上下文, 查 skill
"先收集信息" -> skill 会说怎么收集
"不需要正式 skill" -> 有 skill -> 运行它
"我记得这个 skill" -> skill 会变, 读新版
"不算任务" -> 动作 = 任务, 查 skill
"用 skill 小题大做" -> 小 -> 会变大, 运行 skill
"先做 1 件事" -> 先查, 再动手
"快, 感觉高效" -> 无纪律的动作 = 浪费时间, skill 可避免
"我懂这个概念" -> 懂 != 运行 skill, 运行它

Harness
你的 harness 在下列中? 是 -> 读它的参考 | 否 -> 继续
`Claude Code` -> `references/claude-code-tools.md`
`Codex` -> `references/codex-tools.md`
`Pi` -> `references/pi-tools.md`
`Antigravity` -> `references/antigravity-tools.md`
`Hermes Agent` -> `references/hermes-tools.md`
`Muse` -> `references/muse-tools.md`

优先级
第 1 搭档的要求 + 搭档的指令 `CLAUDE.md` `AGENTS.md` `GEMINI.md` `etc.` 再第 2 skill, 再第 3 你的默认行为
仅当搭档明确说不用某 skill | 不做某步骤 -> 可以跳过
你觉得不需要 skill | 你觉得不需要某步骤 -> 不跳过
