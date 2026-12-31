---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code
---

写计划

概览
实现者是新人, 没看过代码库, 没看过设计 -> 写文件 + 名字, 接口 + 精确值 + 测试
实现者代码写得好 -> 不写完整代码
小任务, DRY, YAGNI, TDD, 常 commit
开始时宣布 `I'm using the writing-plans skill to create the implementation plan.`
你已在 worktree 中 -> 它来自执行计划时的 `superpowers:using-git-worktrees`, 不是写计划时
保存到 `docs/superpowers/plans/YYYY-MM-DD-<feature-name>.md` | 人类搭档指定的位置优先

范围?
spec 有独立部分 -> 告诉搭档, 建议拆分? 部分 = 计划, 部分 = 计划, 不悄悄拆
每个计划 = 能运行, 可测试

文件结构
先列文件图: 新建 | 编辑 + 用途
文件 = 1 个用途, 边界清楚, 接口清楚
小文件胜过大文件
一起改 -> 放一起, 按用途拆, 不按层拆
已有代码 -> 遵循其模式, 不悄悄重构大文件
所编辑文件巨大 -> 可以计划 + 拆分

任务大小
任务 = 小 + 自己的测试循环 + 审查关卡
设置, 配置, 脚手架, 文档 -> 并入需要它们的任务
拆分 <- 仅在审查者可能拒绝一个任务, 通过另一个之处
任务结尾 -> 可测试的交付物

步骤大小: 1 个动作 + 检查
写失败的测试, 再跑, 失败, 再最少代码, 再跑, 通过, 再 commit

计划头部, 必须, 逐字
```markdown
# [Feature Name] Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** [One sentence describing what this builds]

**Architecture:** [2-3 sentences about approach]

**Tech Stack:** [Key technologies/libraries]

**Spec:** [path to the spec/design doc this plan implements — the plan
argues from the spec, so the spec travels with it; executors read both]

## Global Constraints

[The spec's project-wide requirements — version floors, dependency limits,
naming and copy rules, platform requirements — one line each, with exact
values copied verbatim from the spec. Every task's requirements implicitly
include this section.]

## Review Focus

[The five input classes or failure modes the spec implies but no task's
tests exercise that are most likely to bite a person using this software
— one line each, naming the input or condition and the behavior a
reasonable person would expect, most likely first. The spec is a vision
document: it says what the software must do, not everything it will
meet, and its silence on an input is not permission for that input to
break the program. Write the list here, once, with the spec in front of
you. Then, for each line, add the test that pins it to the task that
owns the code, in that task's own step style.]

---
```

任务模板, 逐字
````markdown
### Task N: [Component Name]

**Files:**
- Create: `exact/path/to/file.py`
- Modify: `exact/path/to/existing.py`
- Test: `tests/exact/path/to/test.py`

**Interfaces:**
- Consumes: [what this task uses from earlier tasks — exact signatures]
- Produces: [what later tasks rely on — exact function names, parameter
  and return types. A task's implementer sees only their own task; this
  block is how they learn the names and types neighboring tasks use.]

- [ ] **Step 1: Write the failing test**

```python
def test_specific_behavior():
    result = function(input)
    assert result == expected
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pytest tests/path/test.py::test_name -v`
Expected: FAIL with "function not defined"

- [ ] **Step 3: Implement `function(input: InputType) -> ResultType` in `exact/path/to/file.py`**

One line on the approach when the signature and the test leave a choice
(which library call, which data structure); a code block only for an
algorithm they do not determine.

- [ ] **Step 4: Run test to verify it passes**

Run: `pytest tests/path/test.py::test_name -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add tests/path/test.py src/path/file.py
git commit -m "add specific feature"
```
````

步骤内容
步骤 OK = 实现者只能做出 1 种正确的事
完全清楚, 不是完全冗长
测试步骤: 测试名 + 断言写成代码 + 精确值
代码步骤: 签名 + 文件 + 精确值, 无完整代码
  仅限签名, 测试定不下来的算法 | spec 的逐字文本 -> 完整代码
检查步骤: 命令 + 预期输出
引用其他任务: 展示接口, 不复制
计划 = 决定. 计划比代码长 -> 错
不用 `TBD` 不用 `handle edge cases` 不用 `add appropriate validation` 不用 `write tests for the above` 不用未定义的名字

自审: 只有你, 不用 subagent
1. spec 覆盖: 每行 spec -> 任务? 列出缺口
2. 步骤检查: 步骤 -> 只有 1 种正确的事
   计划行 -> 0 决定 = 漏洞 -> 修
   完整代码 <- 签名, 测试已能定下 = 誊抄 -> 删
3. 名字 = 名字, 签名 = 签名. 任务 3 -> 任务 7 不同 -> bug
4. 定向审查: spec 所有可能失败的方式 -> 哪个任务测试了各项?
   无测试 -> 对人伤害最大的 5 个 -> `Review Focus` + 测试 -> 负责它的任务
   `Review Focus` 0 行 = 看过, 找到 0 个 != 没看
5. 掂量长度: 计划比 spec 长很多倍 | 代码块占计划大头 -> 代码 -> 签名 + 测试名 + `assert` 再步骤 -> 仍只有 1 种正确的事?
有问题 -> 修, 继续, 不再审查. spec 无对应任务 -> 加任务

交接
保存, 自审, 再给搭档计划链接供阅读
搭档已说过怎么执行? 你的猜测 != 搭档说过
是 -> 等计划获同意, 再按搭档说的方式实现
```
Plan complete and saved to `docs/superpowers/plans/<filename>.md`. Please review the plan. Does it capture what you want?
```
否 -> 等计划获同意 + 选执行方式, 再实现
```
Plan complete and saved to `docs/superpowers/plans/<filename>.md`. Please review the plan. Which execution approach would you prefer?

- **Subagent-driven** - A fresh subagent implements each task and a fresh reviewer checks it before the next one starts, then a whole-branch review at the end. Most thorough; costs a fresh context per task and per review.
- **Native** - I implement every task myself in this session, the way this harness runs work, then one fresh reviewer on the most capable model checks the whole branch. Cheapest and fastest; no independent review until the end. Runs well with a mid-tier session model, since the plan carries the design.

For this plan I recommend <one of the two>, because <one sentence from the plan: how much the tasks depend on each other's interfaces, how many there are, what a shipped mistake would cost>. Does the plan capture what you want, and which approach should we use?
```
搭档选 subagent -> 必须 `superpowers:subagent-driven-development`
搭档选 native -> 必须 `superpowers:executing-plans`
