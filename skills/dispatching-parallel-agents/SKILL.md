---
name: dispatching-parallel-agents
description: Use when facing 2+ independent tasks that can be worked on without shared state or sequential dependencies
---

并行 subagent

概览
任务 -> subagent, 隔离上下文 <- 你精心准备的准确上下文
你 -> subagent: 写目标 + 上下文, 绝不给聊天记录 !!
subagent 干活 -> 你的上下文保持空闲
独立故障 -> 并行 subagent, 不逐个来 = 浪费时间
核心: 1 个 subagent = 1 个问题域

何时?
多个故障?
  是 -> 独立?
    否, 有关联 -> 1 个 subagent 调查全部
    是 -> 能并行?
      是 -> 并行 subagent
      否, 共享状态 -> subagent 逐个来

用: 3+ 个测试文件失败, 根因不同
用: 多个子系统坏了, 互相独立
用: 每个域不看其他域也能理解
用: 无共享状态
不用: 故障有关联, 修 1 个 -> 可能修好其他. 不用: 需要全系统视角. 不用: subagent 会冲突

步骤
1. 域 <- 故障分组
2. subagent 任务: 范围, 仅 1 个测试文件 | 1 个子系统 + 目标 + 约束 `Don't change other code` + 输出
3. 1 条消息: 每个域 1 个 `general-purpose` subagent, 全部并行
   每条消息 1 个 subagent, 再下一个 = 串行
4. 收集: 读全部报告, 再查同一文件是否被改两次, 冲突, 再跑全套测试, 再整合

好的 subagent prompt
范围: 1 个域
上下文: 所需的全部
输出: 说明返回什么

示例
subagent <- 修 3 个失败测试, 文件路径
  1. 测试名 + 预期 + 失败
  2. 测试名 + 预期 + 失败
  3. 测试名 + 预期 + 失败
  可能是时序, 竞态
  步骤: 读测试, 再找根因 (时序? bug?), 再修
    随意设的超时 -> 等事件
    真 bug -> 修 bug
    代码行为是有意改的 -> 改测试预期
  不加大超时, 找真 bug
  返回: 报告根因 + 修复

错误
差: "修好全部测试" -> subagent 迷失 | 好: 范围限于修 1 个文件
差: 无上下文 -> subagent 问在哪? | 好: 错误文本 + 测试名
差: 无约束 -> subagent 重构一切 | 好: 不动生产代码, 只动测试
差: 输出含糊 -> 改了什么? | 好: 报告根因 + 改动

何时不用
故障有关联, 修 1 个可能修好其他 -> 先一起调查
需要全系统视角
不确定坏了什么 -> 先探索, 不用并行 subagent
subagent 共享文件 | subagent 共享资源 -> 冲突

真实示例
大重构后, 3 个文件 6 个失败
3 个失败的文件: 时序. 2 个失败的文件: 工具没运行. 1 个失败的文件: 计数为 0
判断: 各域独立
subagent 1 -> 超时换成事件
subagent 2 -> 修正 thread ID 位置
subagent 3 -> 等工具完成
合并: 无冲突, 全套测试通过

事后验证
1. 读报告, 改了什么?
2. 同一文件被改两次, 冲突?
3. 全套测试
4. 抽查工作, 因为 subagent 会重复同样的错误
