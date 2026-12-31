---
name: systematic-debugging
description: Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes
---

Debug

core: root cause first, then fix. patch = failure
break letter of process = break spirit of debugging

Iron law
!! no root cause search -> no fix !!
phase 1 not done -> no fix ideas

When
test fails, prod bug, surprise, slow, build breaks, integration breaks
any technical issue, most of all when: time pressure | quick fix looks obvious | many fixes tried | fix failed | foggy understanding
don't skip even when: small bug | rushed | boss angry

4 phases, in order, MUST

1. Root cause search, before fix
1. read full error, warnings, stack trace, line numbers, file paths, error codes
2. reproduce: exact steps? every time? can't reproduce -> gather data, don't guess
3. what changed lately? `git diff` `git log` new deps, config changes, env differences
4. many components -> evidence first
   each boundary -> log input + log output + check config + state
   run once, then see where it breaks, then dig into that component
   1 workflow secrets, 2 build script, 3 signing keychain, 4 sign package
   ```bash
   echo "=== Secrets available in workflow: ==="
   echo "IDENTITY: $([ -n "${IDENTITY:-}" ] && echo SET || echo UNSET)"

   echo "=== Env vars in build script: ==="
   printenv IDENTITY >/dev/null 2>&1 && echo "IDENTITY in environment" || echo "IDENTITY not in environment"

   echo "=== Keychain state: ==="
   security list-keychains
   security find-identity -v

   codesign --sign "$IDENTITY" --verbose=4 "$APP"
   ```
   example: 1 secrets -> workflow OK, 2 workflow -> build fails -> dig at 2, build
5. trace data back
   error deep in stack -> read `root-cause-tracing.md`
   where does bad value come from? up? up? root -> fix at root, not patch

2. Pattern
1. find similar working code in codebase
2. read reference fully, every line, don't skim, then understand all, then build
3. working vs broken: list every difference, even small, don't assume "can't matter"
4. what it needs: deps, config, env, assumptions

3. Hypothesis
1. 1 hypothesis, write: root cause = X because Y, specific
2. smallest change, 1 variable
3. worked -> phase 4 | no -> new hypothesis, don't stack fixes
4. unsure -> say `I don't understand X` don't pretend, then ask for help + research

4. Fix root cause, no patch
1. failing test first, smallest repro, MUST `superpowers:test-driven-development`
   automated test preferred | no test framework -> one-off script
2. 1 fix, no extras, no refactor
3. test passes? other tests pass? bug gone? `superpowers:verification-before-completion` before saying fixed
4. fix failed -> stop, count
   < 3 -> phase 1 again + new info
   >= 3 -> stop fixing, then item 5 architecture?, then talk architecture with human partner, only then fix 4
5. 3 fixes failed -> question architecture
   each fix -> new break elsewhere, shared state, coupling | needs big refactor | each fix -> new symptom
   architecture sound? kept by inertia? refactor vs patch?
   talk to human partner first
   not a wrong hypothesis = wrong architecture

Red flags, stop
"quick fix now, investigate later"
"just change it and see"
"many changes, then test"
"skip test, check by eye"
"probably this, fix it"
"don't fully understand, may work"
"pattern says A, I'll do my own B"
"list fixes" without investigation
"fix" before tracing data
"1 more fix" after 2+ fixes
"each fix -> new break elsewhere"
ANY -> stop, back to phase 1
3 fixes failed -> question architecture

Human partner signals
`Is that not happening?` -> you assumed, didn't check
`Will it show us...?` -> you didn't add evidence -> add evidence gathering
`Stop guessing` -> you fix without understanding
`Ultra-think this` -> question architecture, not just symptom
`We're stuck?` frustrated -> your approach fails
ANY -> stop, back to phase 1

Excuses
"small" -> small bugs have root causes, process is fast
"emergency" -> systematic is fast, guessing is slow
"fix first, investigate second" -> first fix sets the pattern
"test later" -> untested fix won't last
"many fixes save time" -> can't tell what worked, new bugs
"reference too long" -> partial understanding = bugs, read all
"I see the problem" -> symptom != root cause
"1 more fix" -> 3 failures = architecture broken

Quick reference
1. root cause: read error, reproduce, what changed, evidence -> know what + why
2. pattern: find working code, compare -> list differences
3. hypothesis: smallest test -> confirmed | new hypothesis
4. fix: test, fix, verify -> bug gone, tests pass

No root cause?
root cause = environment | timing | external -> process done
  write what you checked, then build retry | timeout | error message, then + logs, monitoring for later
warning: 95% of "no root cause" = search incomplete

Files
`root-cause-tracing.md` trace bug backward
`defense-in-depth.md` root cause found, then add checks at every layer
`condition-based-waiting.md` timeout -> wait for condition
