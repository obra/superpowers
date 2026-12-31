---
name: using-superpowers
description: Use when starting any conversation - establishes how to find and use skills, requiring skill invocation before ANY response including clarifying questions
---

`<SUBAGENT-STOP>`
subagent with specific task -> skip `superpowers:using-superpowers` only
`</SUBAGENT-STOP>`

`<EXTREMELY-IMPORTANT>`
even 1% chance a skill fits -> YOU MUST run the skill
skill fits task -> no choice -> MUST run the skill
not negotiable, no excuses to skip skill
`</EXTREMELY-IMPORTANT>`

Core rule
skill fits | human partner asks for skill -> run skill BEFORE any reply or action
no skill applies to the task -> act directly, don't force an unrelated skill
skill before clarifying question, before exploring code, before looking at files
skill ran, then doesn't fit -> OK to drop
about to enter `plan mode` + not brainstormed -> `superpowers:brainstorming` first, then `plan mode`
skill run -> announce `Using [skill] to [purpose]` then follow skill exactly
skill has checklist -> `todo` per item

Order
many skills -> process skills set approach 1st (`superpowers:brainstorming`, `superpowers:systematic-debugging` most common), then build skills 2nd
"build new" -> `superpowers:brainstorming` first, then build skills
"fix bug" -> `superpowers:systematic-debugging` first, then domain skills

Red flags
thought -> stop, excuse
"just small question" -> question = task, check skills
"need more context first" -> skill before question
"explore codebase first" -> skill says how to explore, check first
"quick look at `git`, files" -> files lack chat context, check skills
"gather info first" -> skill says how to gather
"no formal skill needed" -> skill exists -> run it
"I remember the skill" -> skills change, read new version
"not a task" -> action = task, check skills
"skill is overkill" -> small -> grows big, run skill
"just 1 thing first" -> check, then act
"fast, feels productive" -> action without discipline = time wasted, skill prevents it
"I know the idea" -> knowing != running skill, run it

Harness
your harness listed below? yes -> read its reference | no -> go on
`Claude Code` -> `references/claude-code-tools.md`
`Codex` -> `references/codex-tools.md`
`Pi` -> `references/pi-tools.md`
`Antigravity` -> `references/antigravity-tools.md`
`Hermes Agent` -> `references/hermes-tools.md`
`Muse` -> `references/muse-tools.md`

Priority
1st human partner's asks + human partner's instructions `CLAUDE.md` `AGENTS.md` `GEMINI.md` `etc.` then 2nd skills, then 3rd your defaults
only if human partner explicitly says not to use skill | not to do step -> OK to skip
you think skill not needed | you think step not needed -> don't skip
