---
name: writing-skills
description: Use when creating new skills, editing existing skills, or verifying skills work before deployment
---

写 skill

概览
核心: 写 skill = 文档的 RED GREEN REFACTOR
个人 skill 目录 `~/.claude/skills/` <- `Claude Code` | `~/.agents/skills/` <- `Codex` `Copilot CLI` `Gemini CLI`
读 `../using-superpowers/references/gemini-tools.md` <- `Gemini CLI`
对 subagent 压力测试, 再看到它失败, 再写 skill, 再看到它通过, 再 REFACTOR 堵漏洞
没看到 subagent 失败 -> 不知道 skill 教的是否正确
必须先懂 `superpowers:test-driven-development`
官方最佳实践 `references/anthropic-best-practices.md`

什么是 skill?
skill = 参考, 技巧, 模式, 工具, 可复用
skill != 某次经历的故事

TDD <-> skill
测试 <-> subagent 压力测试
代码 <-> skill 文件
RED <-> 无 skill 时 subagent 违规
GREEN <-> 有 skill 时 subagent 遵守规则
REFACTOR <-> 堵漏洞, 仍遵守
测试先行 <-> 基线先行
看到失败 <-> 逐字记录借口
最少代码 <-> 针对那些借口的 skill
看到通过 <-> 验证它遵守
循环 <-> 新借口 -> 堵 -> 验证

何时创建
是: 出人意料的洞见 | 跨项目反复出现 | 通用 | 能帮别人
否: 一次性 | 别处已有好文档 | 仅此仓库 -> 仓库的 agent 指令 | 机器能检查 -> 自动化

类型
技巧: 要做的步骤
模式: 思考方式
参考: 文档, API

目录
```
skills/
  skill-name/
    SKILL.md
    supporting-file.*
```
必须 `SKILL.md` 可选 `supporting-file.*`
名字平铺, 可搜索
拆文件 <- 大文档, 100+ 行 | 可复用工具
留在正文 <- 核心思想 | 代码 < 50 行 | 其余

写 SKILL.md
`description` = `Use when...` 只写何时, 不写步骤, 原因: subagent 读了 description -> 跳过 skill
编辑 `name` | 编辑 `description` | SKILL.md 大, 要拆 -> 先读 `references/discovery.md`
流程图 -> 先读 `references/flowcharts.md`

示例代码
1 个极好的示例胜过多个平庸的
测试 -> `TypeScript` | `JavaScript`, 调试 -> `Shell` | `Python`, 数据 -> `Python`
好: 完整, 能运行, 注释说为什么, 真实案例, 模式清楚, 易改编
差: 5+ 种语言. 差: 填空模板. 差: 生造示例

布局
仅 SKILL.md <- 都装得下, 小
SKILL.md + 工具 <- 可复用代码
SKILL.md + references + 工具 <- 大文档
运行工具 好: `bash scripts/tool.sh` 好: `node scripts/tool.js` 差: `scripts/tool.sh` 原因 `Permission denied`

铁律
!! 无失败的测试 -> 不写 skill !!
新 skill + 编辑 skill
先 skill, 后测试 -> 删除, 重来
不测试就编辑 -> 违规
无例外: 小增补不例外, 新章节不例外, 文档编辑不例外, 不留作参考, 不边测试边改编, 删除 = 删除

按 skill 类型测试
规则 skill -> 考问? 在压力下运行, 时间 + 沉没成本 + 疲劳, 堵借口 -> 成功: 最大压力下仍遵守
技巧 skill -> 会应用? 变体? 缺口? -> 成功: 新情况也管用
模式 skill -> 能识别? 会应用? 反例? -> 成功: 知道何时用 + 何时不用
参考 skill -> 找得到? 会应用? 缺口? -> 成功: 找到 + 用对

借口
"skill 很清楚" -> 你清楚 != subagent 清楚, 测试
"只是参考" -> 参考也有缺口, 测试查找
"测试小题大做" -> 未测试 = 会坏, 15 分钟胜过几小时
"出了问题 -> 再测试" -> 测试先行
"测试无聊" -> 生产 bug 更糟
"我有信心" -> 有信心 = 会坏
"我读过, 够了" -> 读 != 用
"没时间" -> 以后花更多时间
任一 -> 测试, 再部署, 无例外

形式匹配失败
压力下违规 -> 好: 禁令 + 借口 + 危险信号, 读 `references/bulletproofing.md` | 差: 软建议
输出形状不对 -> 好: 配方, 各部分按顺序 | 差: 一串不要做什么
输出缺部分 -> 好: 带 REQUIRED 槽位的模板 | 差: 文字提醒
行为取决于条件 -> 好: 可观察条件 -> 动作 | 差: 始终 + 例外
原因: 不要做什么 -> 会被讨价还价 | 配方 -> 没有可讨价还价的
无含糊例外. 例外 -> 可观察条件 -> 动作
限制 `This limit doesn't apply to code blocks` -> 代码块仍悄悄受影响 -> 重构结构, 让限制绝不触及代码块

加固
基线: subagent 压力下违规 -> 先读 `references/bulletproofing.md`: 堵漏洞, 精神与字面, 借口, 危险信号清单

skill 的 RED GREEN REFACTOR
RED subagent, 压力, 无 skill -> 记下它选了什么? 逐字借口? 哪种压力?
GREEN 写仅针对这些的最小 skill, 再同样场景 + skill -> 遵守
REFACTOR 新借口 -> 堵, 重复直到牢不可破
塑造行为的 skill -> 先微测试措辞 | 仅限纯参考 skill -> 跳过微测试
  1. 第 1 原始 API 调用, 第 2 无 API -> 一次性 subagent = 1 个全新上下文
     system prompt <- 真实环境中的完整 skill, 不是 skill 片段
     user message <- 诱人的任务
  2. 必须有无 skill 对照, 对照无失败 -> 停, 不写
  3. 每种措辞 5+ 次, 1 次会骗人
  4. 人工读每个被标记的命中, 因为自动计数会骗人 <- 模板回显 + 引用的差例
  5. 量离散度: 全部相同 = 好 | 分散 -> 先收紧形式, 再加词
微测试 != 压力测试
读 `references/testing-skills-with-subagents.md`

反模式
差: 1 次会话的故事, 因为只适合那个案例
差: 多种语言, 因为平庸, 难维护
差: 流程图里放代码, 因为不能复制
差: 标签 `step1` `step2`, 因为无含义

下个 skill 前停
skill 写好 -> 停, 必须完成清单 + 部署
不批量写 skill, 过验证关卡前不做下个 skill, 不跳过测试
未测试的 skill = 未测试的代码

清单, 必须, 每个 [ ] = todo
RED
[ ] 压力场景 | 规则 skill -> 每个场景混合 3+ 种压力: 时间, 沉没成本, 疲劳
[ ] 无 skill 运行, 逐字记录全部
[ ] 找出借口模式
GREEN
[ ] `name` 小写字母, 数字, 连字符 OK. 无大写, 不以连字符开头, 不以连字符结尾, 无双连字符, = 目录名, <= 64
[ ] `name` 必须 + `description` 必须, 读 `https://agentskills.io/specification`
[ ] `description` <= 1024
[ ] `Use when...` 具体
[ ] 用第三人称写
[ ] 搜索关键词
[ ] 概览含核心思想
[ ] 解决 RED 中看到的失败
[ ] 形式匹配失败
[ ] 塑造行为的 skill -> 微测试措辞, 对照, 5+ 次运行人工读 | 仅限纯参考 skill -> `N/A`
[ ] 代码在正文或已链接
[ ] 1 个极好的示例
[ ] 带 skill 运行, 遵守
REFACTOR
[ ] 找新借口
[ ] 规则 skill -> 为借口加反驳
[ ] 借口表
[ ] 危险信号清单
[ ] 重新测试直到牢不可破
质量
[ ] 小流程图 <- 仅当决定不明显
[ ] 速查
[ ] 错误清单
[ ] 无故事
[ ] 额外文件 <- 仅限工具 | 大文档
部署
[ ] commit, 再有 fork? -> push 到 fork
[ ] 广泛有用? -> 考虑 PR

找 skill
1. 问题, 再 2. 搜 skill 的 description, 再 3. 找到 skill, 再 4. 概览适合? 再 5. 读速查, 再 6. 加载示例, 实现
关键词要早 + 常出现
