---
name: subagent-driven-development
description: Use when executing implementation plans with independent tasks in the current session
---

Subagent factory

task -> fresh implementer subagent, then reviewer subagent on spec + quality, repeat. end: whole-branch review
why: subagent has isolated, focused context, not chat history, protects your context
core: fresh subagent per task + task review + branch review = quality, fast
quiet: 1 line between tool calls
keep going, don't pause for human partner, don't ask "continue?"
rule, don't block or wait: conflict, unclear, plan wrong -> you rule. spec 1st, plan 2nd, your judgment 3rd
ledger `Ruling: <what you decided> — <why> — <what it costs if wrong>`
ruling wrong -> redo work, OK | waiting on human partner's answer -> day wasted, costly
stop for these 4 only -> ask human partner
  1. destructive | irreversible, either one
  2. any security-sensitive action
  3. leaves worktree for outside world, ask first `git merge` | `git push` to shared branch | deploy, publish
  4. plan so broken every path is a guess

When
plan exists?
  no -> do by hand | brainstorm first
  yes -> tasks independent?
    no, linked -> do by hand | brainstorm first
    yes -> human partner picked inline run | no subagent tool?
      yes -> `superpowers:executing-plans`
      no -> `superpowers:subagent-driven-development`
vs `superpowers:executing-plans`
fresh subagent per task, no context pollution | 1 context
review each task | review at end
costly | cheap
both: same chat, same plan dir, same ledger + task after task, no pause

Plan loop
isolate workspace, then check ledger, then read plan, then scan conflicts
task
  implementer subagent <- `implementer-prompt.md`
  implementer asks? yes -> answer with context
  implementer builds, tests, commits, self-reviews
  review package, then reviewer subagent <- `task-reviewer-prompt.md`
  spec OK + quality OK?
    no -> read `references/fix-loop.md` repeat -> OK | parked at round cap
    yes -> ledger, tick
more tasks? yes -> next task
more tasks? no -> read `references/final-review.md`
clean -> delete this plan's dir only
`superpowers:finishing-a-development-branch`

Setup first
`superpowers:using-git-worktrees` -> isolated workspace (if human partner says work `in this checkout`, stay in place and branch off `main`/`master` per `references/branch-guard.md` instead of creating a separate worktree), never commit on `main` or `master` unless human partner OKs
read `references/branch-guard.md` before task 1
compaction -> memory gone -> tasks redone, very costly -> ledger wins, todos second
`bash scripts/sdd-workspace PLAN_FILE` absolute path, from worktree you build in, script is in this skill's dir -> `<repo-root>/.superpowers/sdd/` this plan's dir only: ledger, briefs, reports, packages. never other plans' dirs
ledger `<workspace>/progress.md` exists -> read `references/resuming.md` first
new ledger line 1 `# SDD ledger — plan: <plan file path>`
compaction -> ledger + `git log` beat stale memory
`git clean -fdx` -> plan dir gone -> get tasks from `git log`, rulings lost, minors lost
read plan once + note `Global Constraints` then read spec, then todo per task
no spec -> ledger notes no spec + rulings are provisional
read `references/preflight.md` then scan conflicts, then ledger

Model choice
smallest model that can do it -> cheaper
small build, 1-2 files, full spec -> cheap model
build joins many files, debug -> mid model
architecture, design, whole-branch review -> best model
reviewer -> model by diff size, complexity, risk. small re-review -> cheap | mid model
fix rounds 4-5 -> fresh implementer, model 1+ tier above the stuck one
always name model, unnamed -> costly model
turn count beats token price, because cheap model -> 2-3x turns -> costs more
reviewer + implementer working from prose -> mid model is floor
implementer task has full code -> cheap model

Task loop
many small same-kind tasks -> read `references/batching.md` first
context fills up -> hand over files, don't paste text
waiting on subagent: no poll loop, no silent endless wait
  other work -> do it
  idle -> wait `5-10 minutes` then 1-line status, then list subagents, then subagent done but silent -> go get its report, repeat

1. Implementer subagent
start commit `BASE` <- `git rev-parse HEAD` note first
brief `bash scripts/task-brief PLAN_FILE N` absolute path, from worktree you build in, script is in this skill's dir -> prints file path -> implementer
prompt 1. where task fits, 1 line
prompt 2. brief path `read this first — it is your requirements, with the exact values to use verbatim`
prompt 3. earlier tasks -> interfaces + decisions not in brief
prompt 4. your rulings on unclear points
prompt 5. report path, report contract
exact values + signatures + tests -> in brief only, subagent doesn't read whole plan
brief `…/task-N-brief.md` -> report `…/task-N-report.md`
report file <- implementer writes all | returns only status, commits, 1-line test summary, concerns
prompt covers 1 task, no past history
implementer: no subagents, no reviewer subagents
earlier task has parked finding in same place -> prompt points to ledger's parked line
note implementer ID -> resume for fix rounds 1 2 3
no parallel implementers, they conflict
prompt template `implementer-prompt.md`

2. Report
`DONE` -> `bash scripts/review-package PLAN_FILE BASE HEAD` absolute path, from worktree you build in, script is in this skill's dir, not `HEAD~1` -> prints file path -> reviewer subagent
`DONE_WITH_CONCERNS` | `NEEDS_CONTEXT` | `BLOCKED` -> always read `references/handling-reports.md`
implementer asks -> answer clear + full, don't rush implementer

3. Review
always review every task, never skip, MUST have spec OK + quality OK, self-review != review, report missing either verdict -> reject
package file -> reviewer, not your context. noted `BASE` not `HEAD~1`. no package -> no review
no `bash` -> `BASE` to `HEAD` `git log` + `git diff --stat` + `git diff -U10` -> 1 uniquely named file
reviewer <- brief + report + package + global constraints
global constraints verbatim <- plan, spec: values, formats, relations
reviewer prompt: no open-ended asks unless task gives specific reason
don't ask to rerun tests implementer ran <- same code, report = evidence
never hush reviewer, never pre-grade as Minor. think finding is wrong -> reviewer reports it, then you rule
stop if you write `do not flag` | `don't treat X as a defect` | `at most Minor` | `the plan chose`
`⚠️ Cannot verify from diff` -> read `references/cannot-verify.md` before finishing task
prompt template `task-reviewer-prompt.md`

4. Fix loop
spec fail | `Critical` | `Important` | confirmed cannot-verify item -> read `references/fix-loop.md` follow it
every round -> reread it, memory stale

5. Finish task
clean -> ledger `Task <N>: complete (commits <base7>..<head7>, review clean)`
round cap hit -> ledger `Task <N>: complete (commits <base7>..<head7>, <K> parked)`
tick, then next task
Critical | Important open + not fixed + not parked with ruling at cap -> no next task

Final review
all tasks done -> read `references/final-review.md` follow it, then MUST `superpowers:finishing-a-development-branch`

Excuses
"spec almost met, fine" -> spec gap = not done -> fix | rule at cap
"I'll fix it" -> pollutes context, skips review -> resume implementer
"just 1 more round" -> rounds past cap = structural failure -> rule
"reviewer always finds new things" -> re-review scope = the fix only
  new finding in untouched code -> ledger, no round
  new finding in the fix -> another round, read `references/fix-loop.md`
"finding wrong, drop it" -> rule only at cap + ledger, never drop silently
"small fix, skip review" -> each round = review, MUST
"review is slow" -> loop without review = spinning, waste. review = brakes + steering
"ledger is heavy" -> ledger survives compaction
"implementer spawned reviewer, bonus" -> duplicate review, waste, costly = defect -> flag it
