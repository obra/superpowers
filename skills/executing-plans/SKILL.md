---
name: executing-plans
description: Use when executing an implementation plan in the current session as the implementer yourself — your human partner chose inline execution, or no subagent tool is available
---

Execute plan

you build plan task by task, no implementer subagents, no per-task reviewer subagents. end: 1 subagent reviews whole branch
why: 1 context + 1 review = cheaper
spec <- brief | memory <- ledger | gate <- RED GREEN | fresh eyes <- final review
core: plan did the thinking -> follow all + test RED then GREEN + ledger
never build on `main` | `master` -> new branch first
quiet: 1 line between tool calls
keep going, don't pause for human partner
rule, don't block or wait: conflict, unclear, plan wrong -> you rule. spec 1st, plan 2nd, your judgment 3rd
ledger `Ruling: <what you decided> — <why> — <what it costs if wrong>`
stop for these 4 only -> ask human partner
  1. destructive | irreversible, either one
  2. any security-sensitive action
  3. leaves worktree for outside world, ask first = `git merge` | `git push` to shared branch | deploy, publish
  4. plan so broken every path is a guess

When
`superpowers:writing-plans` done + human partner picked this
no subagent tool, see `../using-superpowers/references/` -> run as below, don't fake subagents
yes: tasks mostly independent. no: tasks tightly coupled
human partner picks inline + plan fully specified -> tell human partner: mid model OK for tasks, best model for final review
human partner wants review per task | plan too big, compaction -> prefer `superpowers:subagent-driven-development` | long plan here still works, ledger recovers it, last tasks weaker

Plan loop
worktree skill, then ledger, then read plan + spec, then scan conflicts
task
  start task -> brief + commit ID, read brief
  steps RED GREEN, run checks, read output
  output = expected?
    no, plan wrong -> rule + ledger, repeat
    no, code wrong -> debug, repeat
    yes, steps done -> commit
  requirements met?
    no -> back to steps
    yes -> run tests into ledger, tick
more tasks? yes -> next task
more tasks? no -> whole-branch review
rule on each finding, then Critical | Important -> 1 fix wave, RED then GREEN, full tests pass | Minor -> ledger
clean -> delete this plan's dir only
`superpowers:finishing-a-development-branch`

Setup first
`superpowers:using-git-worktrees` -> isolated workspace
`git branch --show-current` -> `main` | `master`? -> `git switch -c <plan-file-basename>` before edit, don't pause
"execute plan" != OK to use main
only if human partner clearly says build on `main` OK -> may commit on `main`
final message -> name branch
compaction -> memory gone -> ledger wins, todos second
plan dir + ledger shared with `superpowers:subagent-driven-development` -> switching executor OK
plan dir <- `bash ../subagent-driven-development/scripts/sdd-workspace PLAN_FILE` absolute path, from worktree you build in
  -> `<repo-root>/.superpowers/sdd/<plan-basename>/` never another plan's dir
ledger `<workspace>/progress.md` exists + names this plan -> skip tasks `Task <N>: complete` then run first task without it
ledger names other plan -> don't touch, new ledger
new ledger line 1 `# SDD ledger — plan: <plan file path>`
compaction -> ledger + `git log` beat stale memory
`git clean -fdx` -> plan dir gone -> get tasks from `git log`, rulings lost, minors lost
read plan once + note `Global Constraints` then read spec, then todo per task
no spec -> ledger notes no spec + rulings are provisional
MUST read `superpowers:test-driven-development` before task 1
check `Interfaces` between tasks -> ledger 1 line each: produces vs consumes, finding, then conflict -> rule by spec
none shared -> ledger `Pre-flight: no shared interfaces`

Task loop
context fills up: big output -> file in plan dir, then read end | read brief, not whole plan

1. Start task
`bash scripts/task-start PLAN_FILE N` absolute path, from worktree you build in -> brief + start commit `BASE`
always read brief, memory != brief
todo `in_progress`
1 tool call = commit + ledger, never a call for ledger only

2. Steps
RED then GREEN, follow order
write test first, run test first, see it fail
first test run passes + code not written yet -> test suspect, note finding
run command, then read output, then compare `Expected:`
  yes -> next step
  no, code wrong -> `superpowers:systematic-debugging` fix root cause, no patch
  no, plan wrong -> smallest ruling by spec -> ledger `Task <N>: Ruling: <finding> — <what you decided and why>` -> go on
  upcoming task uses same interface -> read ledger `Ruling:`
commit as plan says, start is `BASE` not `HEAD~1`

3. Check requirements
tests named in brief: exist, ran, output read
last test run passes, ledger <- command, exit code, last line, log file
compare `Expected:` with real output
built != brief, anywhere -> 1 ledger `Ruling:` per difference
MUST `superpowers:verification-before-completion`
gap -> not done

4. Finish task
`bash scripts/task-done PLAN_FILE N BASE -- <test command>` absolute path, from worktree you build in. `<test command>` = all of brief's task tests
pass -> script writes ledger
```
Task <N>: complete (commits <base7>..<head7>, tests: <command> → exit 0 — <last line> (log: task-<N>-tests.log))
```
fail -> no ledger line
ledger line there -> tick, then next task

Final review
all tasks done, then plan's closing sections = all from heading that `task-brief` prints after last task, not in any brief
  read, then run checks, then compare `Expected:` then fail -> fix, then package
  plan author's notes, self-review, handoff != steps
branch start e.g. `git merge-base main HEAD`
package `bash ../subagent-driven-development/scripts/review-package PLAN_FILE MERGE_BASE HEAD` absolute path, from worktree you build in -> file
subagent tool exists -> `superpowers:requesting-code-review` reviewer subagent, name best model explicitly, `../requesting-code-review/code-reviewer.md` <- package + plan + spec + `Review Focus` if present, verbatim + ledger `Ruling:`
never skip review, never play reviewer yourself
no subagent tool -> you read `../requesting-code-review/code-reviewer.md` + package, then ledger `Final review: self-review (no subagent tool)` then final message says self-review only, weaker
reviewer's severity = advice -> you re-grade by harm to people, not by spec silence
reviewer `Declined to judge` -> rule, ledger per line `Final: Ruling: <behavior the reviewer set aside> — <what a reasonable person using this software gets, and why that stands or why it is now a finding> — <cost if wrong>`
`Critical` `Important` -> you fix in one wave, no fix subagent
`Minor` -> ledger `Final: minor (deferred): <one-liner>` + final message `Deferred minors` no fix, no ruling
1 fix wave only: test RED, then GREEN, then full tests pass, then ledger `Final: fixed <finding> — <test name> RED→GREEN, suite <N>/<N>`
full tests fail -> fix wave not done
no re-review
won't fix -> ledger `Final: Ruling: <finding> — <why the code stands> — <cost if wrong>` -> human partner

Finish
1st. ledger `Ruling:` all, in order + cost if wrong -> final message `Rulings I made`
   ledger `minor (deferred)` all -> final message `Deferred minors`
2nd. clean + committed -> delete this plan's dir only, not others' dirs
3rd. `superpowers:finishing-a-development-branch`

Excuses
"told to execute plan, so main OK" -> branch first
"I remember task" -> read brief
"code fine, skip RED" -> seeing it fail = evidence
"test only at end" -> test every step
"plan wrong, fix quietly" -> rule, ledger, announce
"ledger later" -> compaction won't wait, ledger each task
"pause?" -> only the 4 stops
"I already looked" -> blind to own misses, reviewer subagent
"tests probably pass" -> run, output = evidence
"subagent costly, skip at end" -> 1 branch review = minimum gate, MUST, != extra gate
"reviewer says Minor" -> grade by harm to people
"obvious fix, skip test" -> failing test = evidence
"fix minors too" -> ledger, then human partner decides
