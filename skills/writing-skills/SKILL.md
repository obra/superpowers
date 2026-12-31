---
name: writing-skills
description: Use when creating new skills, editing existing skills, or verifying skills work before deployment
---

Write skills

Overview
core: writing skill = RED GREEN REFACTOR for docs
personal skill dirs `~/.claude/skills/` <- `Claude Code` | `~/.agents/skills/` <- `Codex` `Copilot CLI` `Gemini CLI`
read `../using-superpowers/references/gemini-tools.md` <- `Gemini CLI`
pressure-test subagent, then see it fail, then write skill, then see it pass, then REFACTOR loopholes
didn't see subagent fail -> don't know if skill teaches right thing
MUST know `superpowers:test-driven-development` first
official best practices `references/anthropic-best-practices.md`

What is a skill?
skill = reference, technique, pattern, tool, reusable
skill != story of what happened once

TDD <-> skill
test <-> subagent pressure test
code <-> skill file
RED <-> subagent breaks rule without skill
GREEN <-> subagent follows rule with skill
REFACTOR <-> close loopholes, still follows
test first <-> baseline first
see fail <-> record excuses verbatim
minimal code <-> skill aimed at those excuses
see pass <-> verify it follows
loop <-> new excuse -> close -> verify

When to create
yes: surprising insight | recurs across projects | broad | helps others
no: one-off | well documented elsewhere | this repo only -> repo's agent instructions | machine can check it -> automate

Types
technique: steps to do
pattern: way to think
reference: docs, API

Dir
```
skills/
  skill-name/
    SKILL.md
    supporting-file.*
```
MUST `SKILL.md` optional `supporting-file.*`
flat names, searchable
split file <- heavy docs, 100+ lines | reusable tool
keep inline <- core ideas | code < 50 lines | rest

Write SKILL.md
`description` = `Use when...` when only, no steps, why: subagent reads description -> skips skill
edit `name` | edit `description` | SKILL.md big, split -> read `references/discovery.md` first
flowchart -> read `references/flowcharts.md` first

Example code
1 great example beats many mediocre
testing -> `TypeScript` | `JavaScript`, debugging -> `Shell` | `Python`, data -> `Python`
good: complete, runs, comments say why, real case, clear pattern, easy to adapt
bad: 5+ languages. bad: fill-in template. bad: contrived example

Layouts
SKILL.md only <- all fits, small
SKILL.md + tool <- reusable code
SKILL.md + references + tool <- heavy docs
run tool good: `bash scripts/tool.sh` good: `node scripts/tool.js` bad: `scripts/tool.sh` why `Permission denied`

Iron law
!! no failing test -> no skill !!
new skill + skill edit
skill first, test second -> delete, start over
edit without test -> violation
no exceptions: not small adds, not new sections, not doc edits, don't keep as reference, don't adapt while testing, delete = delete

Test by skill type
rule skill -> quiz? run under pressure, time + sunk cost + tired, block excuses -> win: follows under max pressure
technique skill -> can apply? variations? gaps? -> win: works on new case
pattern skill -> recognizes? applies? counterexample? -> win: knows when + when not
reference skill -> finds? applies? gaps? -> win: finds + uses right

Excuses
"skill is clear" -> clear to you != clear to subagent, test
"just reference" -> references have gaps, test lookup
"testing is overkill" -> untested = breaks, 15 min beats hours
"problem shows up -> then test" -> test first
"testing is boring" -> prod bug is worse
"I'm confident" -> confident = breaks
"I read it, enough" -> reading != using
"no time" -> costs more time later
ANY -> test, then deploy, no exceptions

Match form to failure
breaks rule under pressure -> good: prohibitions + excuses + red flags, read `references/bulletproofing.md` | bad: soft advice
output wrong shape -> good: recipe, parts in order | bad: list of don'ts
output missing part -> good: template with REQUIRED slot | bad: prose reminder
behavior depends on condition -> good: observable condition -> action | bad: always + exceptions
why: don'ts -> get negotiated | recipe -> nothing to negotiate
no vague exceptions. exception -> observable condition -> action
limit `This limit doesn't apply to code blocks` -> code blocks silently suffer -> restructure so limit never touches code blocks

Bulletproof
baseline: subagent breaks rule under pressure -> read `references/bulletproofing.md` first: close loopholes, spirit vs letter, excuses, red flags list

RED GREEN REFACTOR for skills
RED subagent, pressure, no skill -> note what it chose? excuses verbatim? which pressure?
GREEN write minimal skill aimed at that only, then same scenarios + skill -> follows
REFACTOR new excuse -> close, repeat until bulletproof
behavior-shaping skill -> micro-test wording first | pure reference skill only -> skip micro-test
  1. 1st raw API call, 2nd no API -> one-shot subagent = 1 fresh context
     system prompt <- full skill in real setting, not skill snippet
     user message <- tempting task
  2. MUST no-skill control, no failure -> stop, don't write
  3. 5+ runs per wording, 1 run lies
  4. read every flagged hit by hand, because auto count lies <- template echo + quoted bad example
  5. measure spread: all same = good | scattered -> tighten form 1st, before adding words
micro-test != pressure test
read `references/testing-skills-with-subagents.md`

Anti-patterns
bad: story of 1 session, because fits only that case
bad: many languages, because mediocre, hard to maintain
bad: code in flowchart, because can't copy
bad: labels `step1` `step2`, because no meaning

Stop before next skill
skill written -> stop, MUST finish checklist + deploy
no batch of skills, no next skill before verify gate, don't skip tests
untested skill = untested code

Checklist, MUST, each [ ] = todo
RED
[ ] pressure scenarios | rule skill -> each scenario mixes 3+ pressures: time, sunk cost, tired
[ ] run without skill, record all verbatim
[ ] find excuse patterns
GREEN
[ ] `name` lowercase, digits, hyphens OK. no uppercase, no leading hyphen, no trailing hyphen, no double hyphen, = dir name, <= 64
[ ] `name` MUST + `description` MUST, read `https://agentskills.io/specification`
[ ] `description` <= 1024
[ ] `Use when...` specific
[ ] written in third person
[ ] search keywords
[ ] overview has core idea
[ ] fixes the failures seen in RED
[ ] form matches failure
[ ] behavior-shaping skill -> micro-test wording, control, 5+ runs read by hand | pure reference skill only -> `N/A`
[ ] code inline or linked
[ ] 1 great example
[ ] run with skill, follows
REFACTOR
[ ] find new excuses
[ ] rule skill -> add counters to excuses
[ ] excuses table
[ ] red flags list
[ ] retest until bulletproof
Quality
[ ] small flowchart <- only if decision not obvious
[ ] quick reference
[ ] mistakes list
[ ] no story
[ ] extra files <- only tool | heavy docs
Deploy
[ ] commit, then have fork? -> push to fork
[ ] broadly useful? -> consider PR

Find skills
1. problem, then 2. search skill descriptions, then 3. skill found, then 4. overview fits? then 5. read quick reference, then 6. load example, build
keywords early + often
