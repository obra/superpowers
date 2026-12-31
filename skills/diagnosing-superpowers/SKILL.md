---
name: diagnosing-superpowers
description: Use when a superpowers session went wrong and your human partner wants to know why — repeated work, ignored plans, stumbles, poor results, a skill that didn't fire, "it took too long", "why is it so expensive", "what is it doing" — or wants to build a bug report for the superpowers maintainers, for the current session or a past one identified by id or path, on any harness.
---

诊断 superpowers

概览
人类搭档 + 你锁定问题, 再读磁盘上的会话日志, 再带证据报告发现
你只报告, 不诊断 superpowers
核心: 论断 -> 引用 `path:line` | 无引用 -> 不下论断
数字 -> 用命令从日志取, 不凭记忆

步骤: 每步建 todo
步骤 5 6 7 -> 仅当该步条件满足才执行

1. 访谈问题
1 个问题, 等, 1 个问题, 重复, 写下: 会话 ID + 轮次范围 (不确定也 OK) + 预期 + 哪里出错 + 可观察量: 时间, token, 重复, 动作
`It took too long` = 抱怨 != 写明的问题 -> 再问
问目标是否为 bug 报告, 记下

2. 定位
会话 ID -> 完整文件路径, 读 `references/session-discovery.md`
过去的会话 -> 与搭档确认: 引用首条 prompt + 时间
记下 `Rejected candidates: <id — path — why rejected>, or "none".`
列出 subagent 日志
创建 `~/.superpowers/diagnosing-superpowers/<session-id>/` 再告诉搭档路径, 再写 `templates/case.md`
  看到的环境 + 看到的 skill -> 遵守 `templates/case.md` 的标签 + 位置规则

3. 分诊
你先读出错处, 再并行 7 个 subagent
subagent <- case 路径 + `prompts/analyst-common.md` + 下列之一
  skill 时间线 `prompts/skill-timeline.md`
  计划遵守 `prompts/plan-adherence.md`
  重复工作 `prompts/repeated-work.md`
  磕绊 `prompts/stumbles.md`
  质量证据 `prompts/quality-evidence.md`
  请求冲突 `prompts/request-conflicts.md`
  成本 + 时间 `prompts/cost-and-time.md`
日志大 -> 按范围拆分
发现无 `path:line` -> 丢弃

4. 报告
`templates/report.md` 填满所有编号章节, 再保存, 再给搭档看 + 路径
每条发现 -> 读所引位置, 再判断: 证据支持该发现?
有支持的发现 -> 保留, 不丢
判断证据时: `symlink` 别名 != 重复副本

5. GitHub issue
报告 `§7` `possible` | `likely` | 搭档要求 -> 搜 issue, open + closed, 读 `references/github-issues.md`
有匹配 -> 给搭档看, 建议在最接近的 issue 评论. 无匹配 -> 写 `templates/issue.md`
按 `references/redaction-policy.md` 脱敏, 再保存, 再展示确切文本, 再等同意, 再发布
issue | 评论需要 `Human-authored summary` = 只能由搭档亲自写, 绝不由你写 | 空白 | 占位符 -> 不发布
`gh` 不能附件 + 有 bundle -> 给搭档 bundle 路径, 用浏览器上传

6. Bundle
仅当搭档要求才构建
目标是 bug 报告 -> 说一次可以做 bundle, 再等
问级别: `skeleton` 无工具输出 | `evidence` 仅被引用的输出 | `full` 全部
按 `templates/bundle-README.md` 构建 bundle, 再 subagent `prompts/scrub.md` 再 subagent `prompts/scrub-audit.md` 两者重复直到 `CLEAN`
按 `templates/bundle-README.md` 检查证据 + 核对, 再展示脱敏日志 + 文件清单 + 隐私结果 pass/fail + 证据结果 pass/fail, 再等同意, 再打包 `zip -r` | `tar -czf`
告知归档路径 + 内容清单 + 脱敏日志在哪 + 脱敏可能有遗漏 -> 搭档读完所有文件, 再发送

7. 类似会话
仅当被要求 -> 用已确认的发现做特征, 再列出会话及时间 + 大小, 再在每个会话搜特征得行号 + 次数, 再每个会话 1 个 subagent, 并行, `prompts/similar-session.md` 再报告 `§9`

速查
7 个 subagent 始终全跑. 下列: 步骤 3 你先读什么 + 放报告最前
抱怨慢 -> 成本 + 时间, 磕绊
抱怨返工 -> 重复工作, 计划遵守
抱怨成本 -> 成本 + 时间
抱怨 "它在干什么", 仍在运行 -> skill 时间线 + 报告注明 `in-progress`
抱怨无视计划 -> 计划遵守, 先看上下文压缩
抱怨 skill 没触发 -> skill 时间线

硬性规则
保护上下文: 1 行可能极大 -> 始终读 `references/context-safety.md`
只读: 不编辑, 不移动, 不删除日志
给 subagent 完整路径, 绝不说 "当前会话"
搭档说过 = 仅搭档亲自输入的 != hook 输出 != system reminder != 工具输出
subagent 日志中 `user` = 父 agent != 搭档
不诊断 superpowers, 不提修复想法, 不给搭档建议, 报告 `§7` = `not indicated` | `possible` | `likely` 到此为止, 不点名 skill 缺陷
搭档恳求修复 -> 不修, 指向步骤 5 issue + 说可以做 bundle
同意关卡: 归档须先展示日志 + 清单 | issue 须确切文本获同意
先访谈后分析: 搭档回答前不做步骤 2-7. 搭档不在 -> 写下问题, 再停, 绝不扮演搭档
搭档的请求已有界 = 1 个具体动作 | "现在在跑什么?" | 点名的分析 -> = 写明的问题 -> 照做, 先回答, 再问访谈问题
针对整个会话的 `why` 问题 = 抱怨 -> 先问访谈问题

危险信号
"问题很明显" -> 问访谈问题
"搭档不在, 我来扮演" -> 写下问题, 停
"先完整分析, 以后再问" -> 先问, 无目标的分析 = 浪费
"bug 报告需要 bundle" -> 须先有人要求 bundle
"小改一下 skill" -> 只报告证据
"凭记忆说 token 成本" -> 引用 | 删掉
