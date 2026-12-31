---
name: verification-before-completion
description: Use when about to claim work is complete, fixed, or passing, before committing or creating PRs - requires running verification commands and confirming output before making any success claims; evidence before assertions always
---

完成前验证

概览
核心: 先证据后论断, 始终
违反规则的字面 = 违反规则的精神

铁律
!! 无新鲜证据 -> 不说 "完成" !!
命令没在本条消息中运行 -> 不说 "通过"
旧消息中运行的命令 != 新鲜证据

关卡
论断前 | 表示满意前 ->
1. 确定: 哪个命令能证明论断?
2. 运行完整命令, 重新跑
3. 读完整输出 + `exit` 码 + 失败数
4. 判断: 输出证明论断?
   否 -> 说实际状态 + 证据
   是 -> 论断 + 证据
5. 下论断
跳过任一步 = 说谎

论断 <- 证据, 不是 <- 弱依据
测试通过 <- 输出 0 失败, 不是 <- 旧的运行, "应该"
lint 干净 <- 输出 0 错误, 不是 <- 部分检查, 部分 -> 猜整体
构建 OK <- `exit 0`, 不是 <- lint 干净, 日志看着没问题
bug 已修 <- 原 bug 的测试通过, 不是 <- 代码改了, "应该"
回归测试 <- 看到 RED GREEN 循环, 不是 <- 测试通过一次
subagent 完成 <- 看过 diff, 有改动, 不是 <- subagent 说成功
spec 完成 <- 逐行勾选, 不是 <- 测试通过

危险信号, 停
`should` `probably` `seems to`
检查前 `Great!` `Perfect!` `Done!` 表示满意
没检查就 commit, push, PR
相信 subagent 的成功报告
部分检查
"就这一次"
累了, 想完事
任何没检查就宣称成功的话

借口 -> 现实
"现在应该通过" -> 跑检查
"我有信心" -> 信心 != 证据
"就这一次" -> 0 例外, 规则始终有效
"lint 干净" -> lint != 构建
"subagent 说成功" -> 你来检查
"我累了" -> 累 != 可以
"部分就够" -> 部分 = 没有
"换了说法, 规则不适用" -> 精神高于字面

模式
测试: 好: 跑测试, 看到 `34/34 pass`, 论断 | 差: `Should pass now` 差: `Looks correct`
回归测试: 好: 写, 再跑通过, 再撤销修复, 再跑必须失败, 再恢复修复, 再跑通过 | 差: 声称 "写了回归测试"
构建: 好: 跑构建, 看到 `exit 0`, 论断 | 差: lint 干净
spec: 好: 重读计划, 再列清单, 再逐项检查, 再报告缺口或完成 | 差: 测试通过, 所以完成
subagent: 好: subagent 说成功, 再看 diff 有改动, 再检查, 再报告实际状态 | 差: 相信 subagent

何时: 始终在此之前检查
任何成功论断 | 任何满意表示 | 任何关于工作状态的好话
commit | 开 PR | 任务完成 | 下个任务 | 把任务交给 subagent
规则涵盖 -> 原话 + 换个说法 + 暗示 + 任何关于完成的话 + 任何关于通过的话
