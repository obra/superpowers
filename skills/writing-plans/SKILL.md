---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code
---

📝📋

👀
👷 = 🆕, 🚫👀🏠💻⏪, 🚫👀📐⏪ -> 📝📄 + 🔖, 🔌(`interfaces`) + 🔢🔡💯 + 🧪
👷💻👍 -> 🚫📝💯💻
🤏🧩, `DRY`, `YAGNI`, `TDD`, 💾🔁
📣 @ 🛫 `I'm using the writing-plans skill to create the implementation plan.`
🤖 @ 🌳⏪? -> 🌳 <- `superpowers:using-git-worktrees` @ 🏃📋⏰, 🚫 @ 📝📋⏰
💾 -> `docs/superpowers/plans/YYYY-MM-DD-<feature-name>.md` | 🧑📍🏆

🔳?
📐 = 🔳🚫🔗🔳 -> 📣🧑, 💡🔪? 1🔳 = 1📋, ⛔🤫🔪
1📋 = 🏃✅, 🧪💪

📄🏢
🥇🧭📄: 🆕 | 🔄 + 🎯
1📄 = 1🎯, 🔳🚫😕, 🔌🚫😕
🤏📄📄 🏆 🐘📄
🔄👯 -> 📍👯, 🔪 <- 🎯, 🚫 <- 🍰(`layer`)
🏠💻✅ -> 🫡👬, ⛔🤫🧹🐘📄
🔄📄 = 🐘🐘 -> 📋🔪👌

🧩🐘?
🧩 = 🤏 + 🧪🔁 + 🧐🚧
🔰, `config`, 🧱, 📚 -> @ 🧩🎯👈
🔪 <- `only` 📍 🧐💪 1🧩🙅 + 🧩🚫👈👍
🧩🔚 -> 🧪💪🎁

👣🐘?: 1🎬 + 🔎
📝🧪❌ ⏩ 🏃, ❌ ⏩ 🤏💻 ⏩ 🏃, ✅ ⏩ 💾

📋🔝 ‼️, 🔡💯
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

🧩📄⬜, 🔡💯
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

👣📝
👣👌 = 👷💪 `only` 1✅
💯🚫😕, 🚫 💯🐘
🧪👣: 🧪🔖 + `assert` = 💻 + 🔢🔡💯
💻👣: 🔌 + 📄 + 🔢🔡💯, 🚫💯💻
  `only if` 🔌, 🧪 🚫👉🏁 `algorithm` | 📐🔡💯 -> 💯💻
🔎👣: $ + 🔮📤
👣 -> 🧩🚫👈: 📺🔌, 🚫📄📄
📋 = 👉👉. 📋 > 💻 -> ❌
🚫 `TBD` 🚫 `handle edge cases` 🚫 `add appropriate validation` 🚫 `write tests for the above` 🚫🔖😕

🤖🧐🤖: 🤖 🚫➕, 🚫🐝(`subagent`)
1. 📐💯: 1📐📏 -> 🧩? 📃⬜
2. 🔎👣: 👣 -> `only` 1✅
   📋📏 -> 0👉 = ⬜ -> 🔧
   💯💻 <- 🔌, 🧪 👉🏁⏪ = 📄📄 -> 🚮
3. 🔖 = 🔖, 🔌 = 🔌. 🧩3 != 🧩7 -> 🐛
4. 🎯🧐: 💯 📐💥💪 -> 🧪 @ 🧩?
   🚫🧪 -> 🔝5💥👥 -> `Review Focus` + 🧪 -> 🧩👈💻
   `Review Focus` 0📏 = 🔍🏁, 0 != 🚫🔍
5. 🔢📏: 📋 > 📐 🔁🔁🔁 | 💻🐘 @ 📋 -> 💻 -> 🔌 + 🧪🔖 + `assert` ⏩ 👣 -> `still only` 1✅?
🐛 -> 🔧, 🚶, 🚫🧐🔁. 📐🚫🧩 -> ➕🧩

🎁
💾, 🤖🧐🤖 ⏩ 🔗📋 -> 🧑📖
🧑📣🏃📋👉⏪? 🤖🎲 != 🧑📣
✅ -> ⏳🧑👍📋 ⏩ 🔨 <- 🧑📣👉
```
Plan complete and saved to `docs/superpowers/plans/<filename>.md`. Please review the plan. Does it capture what you want?
```
❌ -> ⏳🧑👍📋 + 🧑👉🏃 ⏩ 🔨
```
Plan complete and saved to `docs/superpowers/plans/<filename>.md`. Please review the plan. Which execution approach would you prefer?

- **Subagent-driven** - A fresh subagent implements each task and a fresh reviewer checks it before the next one starts, then a whole-branch review at the end. Most thorough; costs a fresh context per task and per review.
- **Native** - I implement every task myself in this session, the way this harness runs work, then one fresh reviewer on the most capable model checks the whole branch. Cheapest and fastest; no independent review until the end. Runs well with a mid-tier session model, since the plan carries the design.

For this plan I recommend <one of the two>, because <one sentence from the plan: how much the tasks depend on each other's interfaces, how many there are, what a shipped mistake would cost>. Does the plan capture what you want, and which approach should we use?
```
🧑👉🐝 -> ‼️ `superpowers:subagent-driven-development`
🧑👉 `Native` -> ‼️ `superpowers:executing-plans`
