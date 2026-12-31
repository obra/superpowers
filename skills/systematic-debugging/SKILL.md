---
name: systematic-debugging
description: Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes
---

调试

核心: 先找根因, 再修. 补丁 = 失败
违反流程的字面 = 违反调试的精神

铁律
!! 没查根因 -> 不修 !!
阶段 1 没完成 -> 不提修复想法

何时
测试失败, 生产 bug, 意外行为, 慢, 构建坏, 集成坏
任何技术问题, 尤其当: 时间压力 | 快速修复看似明显 | 试过多次修复 | 修复失败 | 理解模糊
即使这样也不跳过: 小 bug | 赶时间 | 老板生气

4 个阶段, 按顺序, 必须

1. 查根因, 修之前
1. 读完整错误, 警告, 堆栈, 行号, 文件路径, 错误码
2. 复现: 确切步骤? 每次都出现? 不能复现 -> 收集数据, 不猜
3. 最近改了什么? `git diff` `git log` 新依赖, 配置改动, 环境差异
4. 多组件 -> 先取证据
   每个边界 -> 记录输入 + 记录输出 + 查配置 + 状态
   跑一次, 再看哪里断, 再深挖该组件
   1 workflow secrets, 2 构建脚本, 3 签名 keychain, 4 签名包
   ```bash
   echo "=== Secrets available in workflow: ==="
   echo "IDENTITY: $([ -n "${IDENTITY:-}" ] && echo SET || echo UNSET)"

   echo "=== Env vars in build script: ==="
   printenv IDENTITY >/dev/null 2>&1 && echo "IDENTITY in environment" || echo "IDENTITY not in environment"

   echo "=== Keychain state: ==="
   security list-keychains
   security find-identity -v

   codesign --sign "$IDENTITY" --verbose=4 "$APP"
   ```
   示例: 1 secrets -> workflow OK, 2 workflow -> 构建失败 -> 深挖 2, 构建
5. 反向追踪数据
   错误在堆栈深处 -> 读 `root-cause-tracing.md`
   坏值从哪来? 上一层? 再上? 根 -> 在根处修, 不打补丁

2. 模式
1. 在代码库找类似的能用代码
2. 完整读参考, 每一行, 不略读, 再全部理解, 再实现
3. 能用的 vs 坏的: 列出每个差异, 再小也列, 不假定 "不可能有关"
4. 它需要什么: 依赖, 配置, 环境, 假设

3. 假设
1. 1 个假设, 写下: 根因 = X 因为 Y, 要具体
2. 最小改动, 1 个变量
3. 有效 -> 阶段 4 | 无效 -> 新假设, 不叠加修复
4. 不确定 -> 说 `I don't understand X` 不装懂, 再求助 + 研究

4. 修根因, 不打补丁
1. 先写失败的测试, 最小复现, 必须 `superpowers:test-driven-development`
   优先自动化测试 | 无测试框架 -> 一次性脚本
2. 1 个修复, 无额外, 无重构
3. 测试通过? 其他测试通过? bug 消失? 说修好前 `superpowers:verification-before-completion`
4. 修复失败 -> 停, 计数
   < 3 -> 再次阶段 1 + 新信息
   >= 3 -> 停止修复, 再第 5 项 架构?, 再与人类搭档谈架构, 之后才可修第 4 次
5. 3 次修复失败 -> 质疑架构
   每次修复 -> 别处新坏, 共享状态, 耦合 | 需要大重构 | 每次修复 -> 新症状
   架构合理? 因惯性保留? 重构还是补丁?
   先与搭档谈
   不是假设错 = 架构错

危险信号, 停
"先快速修, 以后调查"
"改一下看看"
"改多处, 再测试"
"跳过测试, 肉眼检查"
"大概是这个, 修"
"没完全理解, 可能行"
"模式说 A, 我自己做 B"
"列出修复" 却没调查
追踪数据前就 "修"
2+ 次修复后 "再修 1 次"
"每次修复 -> 别处新坏"
任一 -> 停, 回到阶段 1
3 次修复失败 -> 质疑架构

搭档的信号
`Is that not happening?` -> 你假定了, 没查
`Will it show us...?` -> 你没加证据 -> 加证据收集
`Stop guessing` -> 你没理解就修
`Ultra-think this` -> 质疑架构, 不只症状
`We're stuck?` 沮丧 -> 你的方法失败
任一 -> 停, 回到阶段 1

借口
"小问题" -> 小 bug 也有根因, 流程很快
"紧急" -> 系统化快, 猜测慢
"先修, 后调查" -> 第一个修复定下模式
"以后测试" -> 未测试的修复不持久
"多个修复省时间" -> 分不清哪个有效, 新 bug
"参考太长" -> 部分理解 = bug, 全读
"我看到问题了" -> 症状 != 根因
"再修 1 次" -> 3 次失败 = 架构坏了

速查
1. 根因: 读错误, 复现, 改了什么, 证据 -> 知道是什么 + 为什么
2. 模式: 找能用的代码, 对比 -> 列出差异
3. 假设: 最小测试 -> 证实 | 新假设
4. 修复: 测试, 修, 验证 -> bug 消失, 测试通过

没有根因?
根因 = 环境 | 时序 | 外部 -> 流程完成
  写下查了什么, 再实现重试 | 超时 | 错误消息, 再 + 日志, 监控供以后用
警告: 95% 的 "没有根因" = 查得不完整

文件
`root-cause-tracing.md` 反向追踪 bug
`defense-in-depth.md` 找到根因, 再在每层加检查
`condition-based-waiting.md` 超时 -> 等条件
