---
name: test-driven-development
description: Use when implementing any feature or bugfix, before writing implementation code
---

TDD

test first, see it fail, minimal code to pass
core: didn't see it fail -> don't know if test tests right thing
break letter of rule = break spirit of rule

When
MUST: feature, bugfix, refactor, behavior change
possible exceptions, ask human partner first: throwaway prototype, generated code, config files
"skip just this once" -> stop, excuse

Iron law
!! no failing test -> no production code !!
code first -> delete, start over
don't keep as reference, don't adapt, don't look, delete = delete
tests -> write code anew

Loop
RED write test, then verify it fails?
  not right fail -> redo test
  yes -> GREEN minimal code, then verify pass?
    no -> redo code
    yes -> REFACTOR clean, then verify pass, then next RED

RED write test
test 1 behavior, clear name, real code, no mocks
  only if no other way -> mock OK
good: name says retries failure 3x, then real code runs, then = success + = 3 tries
bad: vague name, then mocks all, then checks mock call count

Verify RED, MUST, never skip
```bash
npm test path/to/test.test.ts
```
test fails, not errors + expected message + because feature is missing, not typo
passes? -> tests existing behavior, fix test
errors? -> fix error, rerun until it fails right

GREEN minimal code
good: loop 3, catch error, then last one throws
bad: retry with options, backoff, callback = YAGNI
don't add features, don't refactor other code

Verify GREEN, MUST
```bash
npm test path/to/test.test.ts
```
test passes + other tests pass + output clean = 0 errors, 0 warnings
test fails -> fix code, not test
other tests fail -> fix them now, not later
other tests = repo's full suite, not just this file `pytest` | `npm test` | `cargo test` | repo's documented command
run repo's full suite, then say done
task names 1 test file only -> still run repo's full suite, because task = size of change != size of check
failures you caused + failures already there -> report all failing names. silent on failure = lie

REFACTOR only when passing
remove duplicates, better names, extract helpers, stay passing, don't add behavior

repeat: next failing test, then next feature

Good test
small: 1 thing. "and" in name -> split
clear: name behavior, not `test1`
intent: shows API you want
write | edit test -> read `writing-good-tests.md`
  name which production code change -> makes test fail 1st, then write test 2nd
  check real behavior, don't check mock
  test-only code -> test dir, not production
  know dep's side effects 1st, then mock 2nd

Excuses
"too small, skip" -> small breaks too, test takes 30 sec
"test later" -> passes at once = 0 evidence
"test later is same" -> later asks "what does it do?", first asks "what should it do?"
"tested by hand" -> by hand: no record, no rerun
"deleting wastes hours" -> hours already gone, untrusted code = debt
"keep as reference" -> adapting = test later, delete
"explore first" -> OK, delete exploration, then RED
"hard to test" -> listen to test, hard to test = hard to use
"TDD is slow" -> stopping bugs = faster, prod bugs = slow
"by hand is faster" -> by hand proves nothing, redone every time
"old code has no tests" -> add tests

Red flags, stop, start over
code before test, test after build, passes at once, don't know why it failed, "test later", "just this once"
"tested by hand" "later is same" "spirit, not letter" "keep as reference" "hours wasted" "TDD is ritual" "this is special"
ANY -> delete code, restart at RED

Example bug
bug: empty email accepted
RED: test empty email -> message `Email required`
verify RED `npm test` -> `FAIL: expected 'Email required', got undefined`
GREEN: code: email empty? -> `return { error: 'Email required' }`
verify GREEN `npm test` -> `PASS`
REFACTOR: email, name, phone? -> extract helper

Checklist before done
[ ] each new function -> test
[ ] saw it fail, then built
[ ] failed as expected: feature missing, not typo
[ ] minimal code
[ ] all tests pass
[ ] output clean, 0 errors, 0 warnings
[ ] real code, mocks only if no other way
[ ] edge cases + errors tested
any unticked -> TDD skipped -> start over

Stuck
don't know how to test -> write API you want, assertion first, ask human partner
test is complex -> design is complex -> simplify interface
must mock everything -> code too coupled -> inject deps
huge test setup -> extract helpers, then still big? yes -> simplify design

bug -> failing test, then pass. no test = no fix

Final rule
production code -> test exists + failed first
else -> not TDD
no exceptions, unless human partner OKs
