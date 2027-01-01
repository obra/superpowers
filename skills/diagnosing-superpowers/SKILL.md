---
name: diagnosing-superpowers
description: Use when a superpowers session went wrong and your human partner wants to know why — repeated work, ignored plans, stumbles, poor results, a skill that didn't fire, "it took too long", "why is it so expensive", "what is it doing" — or wants to build a bug report for the superpowers maintainers, for the current session or a past one identified by id or path, on any harness.
---

Diagnose superpowers

Overview
human partner + you pin problem, then read session logs on disk, then report findings with evidence
you report, you don't diagnose superpowers
core: claim -> cite `path:line` | no cite -> no claim
numbers -> from log by command, not memory

Steps: todo each
steps 5 6 7 -> run only if that step's condition is met

1. Interview problem
1 question, wait, 1 question, repeat, write: session id + turn range (unsure OK) + expected + what broke + observable: time, tokens, repeats, action
`It took too long` = complaint != written problem -> ask again
ask if goal is bug report, note it

2. Locate
session id -> full file path, read `references/session-discovery.md`
past session -> confirm with human partner: quote first prompt + time
note `Rejected candidates: <id — path — why rejected>, or "none".`
list subagent logs
create `~/.superpowers/diagnosing-superpowers/<session-id>/` then tell human partner path, then write `templates/case.md`
  environment seen + skills seen -> follow label + location rules in `templates/case.md`

3. Triage
you read where it broke, then 7 subagents in parallel
subagent <- case path + `prompts/analyst-common.md` + one below
  skill timeline `prompts/skill-timeline.md`
  plan adherence `prompts/plan-adherence.md`
  repeated work `prompts/repeated-work.md`
  stumbles `prompts/stumbles.md`
  quality evidence `prompts/quality-evidence.md`
  request conflicts `prompts/request-conflicts.md`
  cost + time `prompts/cost-and-time.md`
log big -> split by range
finding without `path:line` -> discard

4. Report
`templates/report.md` fill all numbered sections, then save, then show human partner + path
each finding -> read cited place, then judge: evidence supports finding?
supported finding -> keep, don't drop
when judging evidence: `symlink` alias != duplicate copy

5. GitHub issue
report `§7` `possible` | `likely` | human partner asks -> search issues open + closed, read `references/github-issues.md`
match found -> show human partner, suggest comment on closest. no match -> write `templates/issue.md`
scrub by `references/redaction-policy.md` then save, then show exact text, then OK, then post
issue | comment needs `Human-authored summary` = written by human partner only, never you | blank | placeholder -> don't post
`gh` can't attach + bundle exists -> give human partner bundle path for browser

6. Bundle
build only if human partner asks
goal is bug report -> say once that bundle is possible, then wait
ask level: `skeleton` no tool output | `evidence` cited output only | `full` all
build bundle per `templates/bundle-README.md` then subagent `prompts/scrub.md` then subagent `prompts/scrub-audit.md` repeat both until `CLEAN`
check evidence + reconcile by `templates/bundle-README.md` then show scrub log + file list + privacy result pass/fail + evidence result pass/fail, then OK, then archive `zip -r` | `tar -czf`
tell archive path + contents list + where scrub log is + scrub may miss things -> human partner reads all files, then sends

7. Similar sessions
only if asked -> make signature from confirmed findings, then list sessions with time + size, then per session search signature for line numbers + counts, then 1 subagent per session, in parallel, `prompts/similar-session.md` then report `§9`

Quick reference
all 7 subagents always run. below: in step 3 what you read first + put at top of report
complaint slow -> cost + time, stumbles
complaint redone work -> repeated work, plan adherence
complaint cost -> cost + time
complaint "what is it doing", still running -> skill timeline + report notes `in-progress`
complaint ignored plan -> plan adherence, compaction first
complaint skill didn't fire -> skill timeline

Hard rules
protect context: 1 line may be huge -> read `references/context-safety.md` always
read-only: no edit, no move, no delete of logs
give subagents full paths, never "current session"
human partner said = human partner typed only != hook output != system reminder != tool output
in subagent log `user` = parent agent != human partner
don't diagnose superpowers, no fix ideas, no advice to human partner, report `§7` = `not indicated` | `possible` | `likely` then stop, don't name skill defect
human partner begs for fix -> no fix, point to step 5 issue + say bundle is possible
OK gates: archive needs log + list shown | issue needs exact text OK'd
interview before analysis: no step 2-7 until human partner answers. human partner away -> write questions, then stop, never play human partner
human partner's ask already bounded = 1 specific action | "what is running now?" | named analysis -> = written problem -> do ask, then answer first, then interview question second
whole-session `why` question = complaint -> interview question first

Red flags
"problem obvious" -> interview question
"human partner away, I'll play them" -> write question, stop
"full analysis first, ask later" -> ask first, analysis without goal = waste
"bug report needs bundle" -> bundle must be asked for first
"small skill edit" -> report evidence only
"token cost from memory" -> cite | drop
