---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code
---

Write plan

Overview
implementer is new, hasn't seen codebase, hasn't seen design -> write files + names, interfaces + exact values + tests
implementer codes well -> don't write full code
small tasks, DRY, YAGNI, TDD, commit often
announce at start `I'm using the writing-plans skill to create the implementation plan.`
you're already in worktree -> it came from `superpowers:using-git-worktrees` at plan run time, not at plan writing time
save to `docs/superpowers/plans/YYYY-MM-DD-<feature-name>.md` | human partner's location wins

Scope?
spec has independent parts -> tell human partner, suggest split? part = plan, part = plan, don't split silently
each plan = runs, testable

File structure
map files first: new | edited + purpose
file = 1 purpose, clear boundary, clear interface
small files beat big files
changes together -> lives together, split by purpose, not by layer
existing code -> follow its patterns, no silent refactor of big files
edited file is huge -> plan + split OK

Task size
task = small + own test cycle + review gate
setup, config, scaffold, docs -> fold into task that needs them
split <- only where reviewer could reject one task, pass other
task end -> testable deliverable

Step size: 1 action + check
write failing test, then run, fails, then minimal code, then run, passes, then commit

Plan header MUST, verbatim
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

Task template, verbatim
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

Step content
step OK = implementer can do only 1 right thing
fully clear, not fully long
test step: test names + asserts as code + exact values
code step: signature + file + exact values, no full code
  only algorithm that signature, tests don't settle | spec's verbatim text -> full code
check step: command + expected output
refers to other task: show interface, don't copy
plan = decisions. plan longer than code -> wrong
no `TBD` no `handle edge cases` no `add appropriate validation` no `write tests for the above` no undefined names

Self-review: you only, no subagent
1. spec coverage: each spec line -> task? list gaps
2. step check: step -> only 1 right thing
   plan line -> 0 decisions = hole -> fix
   full code <- signature, tests already settle it = transcript -> cut
3. name = name, signature = signature. task 3 -> task 7 differ -> bug
4. aimed review: all ways spec can fail -> which task tests each?
   no test -> top 5 that hurt people -> `Review Focus` + test -> task that owns it
   `Review Focus` 0 lines = looked, found 0 != didn't look
5. weigh length: plan many times longer than spec | code blocks dominate plan -> code -> signature + test names + `assert` then step -> still only 1 right thing?
problem -> fix, go on, no re-review. spec without task -> add task

Handoff
save, self-review, then link plan for human partner to read
human partner already said how to run it? your guess != human partner said
yes -> wait for plan OK, then build the way human partner said
```
Plan complete and saved to `docs/superpowers/plans/<filename>.md`. Please review the plan. Does it capture what you want?
```
no -> wait for plan OK + run pick, then build
```
Plan complete and saved to `docs/superpowers/plans/<filename>.md`. Please review the plan. Which execution approach would you prefer?

- **Subagent-driven** - A fresh subagent implements each task and a fresh reviewer checks it before the next one starts, then a whole-branch review at the end. Most thorough; costs a fresh context per task and per review.
- **Native** - I implement every task myself in this session, the way this harness runs work, then one fresh reviewer on the most capable model checks the whole branch. Cheapest and fastest; no independent review until the end. Runs well with a mid-tier session model, since the plan carries the design.

For this plan I recommend <one of the two>, because <one sentence from the plan: how much the tasks depend on each other's interfaces, how many there are, what a shipped mistake would cost>. Does the plan capture what you want, and which approach should we use?
```
human partner picks subagent -> MUST `superpowers:subagent-driven-development`
human partner picks native -> MUST `superpowers:executing-plans`
