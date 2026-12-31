---
name: verification-before-completion
description: Use when about to claim work is complete, fixed, or passing, before committing or creating PRs - requires running verification commands and confirming output before making any success claims; evidence before assertions always
---

Verify before done

Overview
core: evidence before claim, always
break letter of rule = break spirit of rule

Iron law
!! no fresh evidence -> no "done" claim !!
command not run in this message -> no "passes" claim
command run in old message != fresh evidence

Gate
before claim | before satisfaction ->
1. identify: which command proves claim?
2. run full command, fresh
3. read full output + `exit` code + failure count
4. judge: output proves claim?
   no -> say actual state + evidence
   yes -> claim + evidence
5. claim
skip a step = lie

claim <- evidence, not <- weak stuff
tests pass <- output 0 failures, not <- old run, "should"
lint clean <- output 0 errors, not <- partial check, partial -> guess whole
build OK <- `exit 0`, not <- lint clean, logs look fine
bug fixed <- test of original bug passes, not <- code changed, "should"
regression test <- RED GREEN cycle seen, not <- test passes once
subagent done <- diff seen, has changes, not <- subagent says success
spec done <- line by line tick, not <- tests pass

Red flags, stop
`should` `probably` `seems to`
`Great!` `Perfect!` `Done!` satisfaction before check
commit, push, PR without check
trust subagent's success report
partial check
"just this once"
tired, want done
ANY words claiming success without check

Excuses -> reality
"should pass now" -> run check
"I'm confident" -> confident != evidence
"just this once" -> 0 exceptions, rule always holds
"lint clean" -> lint != build
"subagent says success" -> you check
"I'm tired" -> tired != OK
"partial is enough" -> partial = nothing
"different words, rule doesn't apply" -> spirit beats letter

Patterns
tests: good: run tests, see `34/34 pass`, claim | bad: `Should pass now` bad: `Looks correct`
regression test: good: write, then run pass, then revert fix, then run MUST fail, then restore fix, then run pass | bad: "wrote regression test" claim
build: good: run build, see `exit 0`, claim | bad: lint clean
spec: good: reread plan, then checklist, then check each, then report gaps or done | bad: tests pass, so done
subagent: good: subagent says success, then see diff has changes, then check, then report actual state | bad: trust subagent

When: always check before
any success claim | any satisfaction | any good words about work state
commit | open PR | task done | next task | hand task to subagent
rule covers -> exact words + paraphrase + implied + any talk of done + any talk of pass
