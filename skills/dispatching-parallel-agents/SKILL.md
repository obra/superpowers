---
name: dispatching-parallel-agents
description: Use when facing 2+ independent tasks that can be worked on without shared state or sequential dependencies
---

Parallel subagents

Overview
task -> subagent, isolated context <- precise context you craft
you -> subagent: write goal + context, never chat history !!
subagent works -> your context stays free
independent failures -> parallel subagents, not one by one = wasted time
core: 1 subagent = 1 problem area

When?
multiple failures?
  yes -> independent?
    no, linked -> 1 subagent investigates all
    yes -> can run in parallel?
      yes -> parallel subagents
      no, shared state -> subagents one by one

yes: 3+ test files fail, different root causes
yes: several subsystems broken, independent
yes: each area understandable without seeing others
yes: no shared state
no: linked failures, fix 1 -> may fix others. no: need whole-system view. no: subagents collide

Steps
1. areas <- group failures
2. subagent task: scope, 1 test file | 1 subsystem only + goal + constraint `Don't change other code` + output
3. 1 message: 1 `general-purpose` subagent per area, all in parallel
   1 message per subagent, then next = serial
4. collect: read all reports, then check same file edited twice, conflicts, then full tests, then integrate

Good subagent prompt
scope: 1 area
context: all needed
output: say what to return

Example
subagent <- fix 3 failing tests, file path
  1. test name + expected + failure
  2. test name + expected + failure
  3. test name + expected + failure
  likely timing, race
  steps: read tests, then find root cause (timing? bug?), then fix
    arbitrary timeout -> wait for event
    real bug -> fix bug
    code behavior changed on purpose -> fix test expectation
  don't raise timeout, find real bug
  return: report root cause + fix

Mistakes
bad: "fix all tests" -> subagent lost | good: scope fix to 1 file
bad: no context -> subagent asks where? | good: error text + test names
bad: no constraints -> subagent refactors everything | good: no production code, tests only
bad: vague output -> what changed? | good: report root cause + changes

When not
linked failures, fix 1 may fix others -> investigate together first
need whole-system view
unsure what broke -> explore first, no parallel subagents
subagents share file | subagents share resource -> collide

Real example
big refactor, then 6 failures in 3 files
file with 3: timing. file with 2: tools not running. file with 1: count is 0
decide: areas independent
subagent 1 -> timeouts replaced by events
subagent 2 -> thread ID placement fixed
subagent 3 -> wait for tool finish
merge: no conflicts, full tests pass

Verify after
1. read reports, what changed?
2. same file edited twice, conflicts?
3. full tests
4. spot check work, because subagents repeat same mistake
