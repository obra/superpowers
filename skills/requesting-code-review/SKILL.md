---
name: requesting-code-review
description: Use when completing tasks, implementing major features, or before merging to verify work meets requirements
---

Request review

reviewer subagent, then bugs stop before they spread
reviewer <- crafted context, not chat history
core: review early, review often

When
MUST: major feature done -> review
MUST: review before merge -> `main`
optional: stuck -> review for fresh eyes
optional: baseline review before refactor
optional: complex bug fixed, then review
running a plan -> follow that skill's review steps, below
  `superpowers:subagent-driven-development` review each task with its own `task-reviewer-prompt.md`, then end: 1 whole-branch review `code-reviewer.md`
  `superpowers:executing-plans` all tasks, then end: 1 whole-branch review `code-reviewer.md`
  task done -> don't add your own extra review

Steps
1. commit IDs
```bash
BASE_SHA=$(git rev-parse HEAD~1)
HEAD_SHA=$(git rev-parse HEAD)
```
many commits, whole branch -> `BASE_SHA` = `git merge-base origin/main HEAD` not `HEAD~1`

2. subagent `general-purpose` <- `code-reviewer.md` fill blanks
   `[DESCRIPTION]` what was built
   `[PLAN_OR_REQUIREMENTS]` plan, spec
   `[BASE_SHA]` start
   `[HEAD_SHA]` end

3. act on review
   `Critical` -> fix now
   `Important` -> fix before going on
   `Minor` -> note for later
   reviewer wrong -> push back with reasons, evidence

Excuses
"I'll review the diff myself" -> burns your context -> reviewer subagent reads diff, then only findings -> you
"reviewer needs full chat history" -> crafted context, focused, no history, reviewer looks at work, not your thoughts

Red flags
never: small | simple -> skip review
never ignore Critical
never: Important open -> go on
never fight valid finding
reviewer wrong -> push back with technical reasons + show code, tests that prove it works + ask reviewer to clarify

template `code-reviewer.md`
