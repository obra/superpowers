---
name: implementing-a-fixed-spec
description: Use when the request is already complete and not open to negotiation - a ticket, issue, written spec or acceptance criteria to implement in an existing codebase - or when nobody is available to answer questions - autonomous or unattended runs, batch jobs, "make any choices yourself"
---

# Implementing a Fixed Spec

## Overview

Two things existed before you started and you cannot rewrite them: the spec as written, and the repository as it stood. Everything you produce, including your reading of the spec and your tests, is checked against those two. Never the reverse.

**Core principle:** Deliver everything the spec asks for, in the place the repository already handles it. Leave everything else behaving exactly as it did.

Narrowing the spec, or changing behavior that already works, is a decision. It belongs to the spec or to your human partner. It is never yours.

## When nobody can answer

Brainstorming, writing-plans, using-git-worktrees, requesting-code-review, subagent-driven-development and finishing-a-development-branch exist to get decisions and approvals from your human partner. When your human partner cannot be reached during the work, this skill replaces them. Work in the checkout you were given and write no design or plan documents.

When your human partner can be reached, those skills apply as usual and this skill governs them: a design or plan narrows nothing the spec states.

Either way, use superpowers:systematic-debugging when the spec reports a bug, superpowers:test-driven-development for every change, and superpowers:verification-before-completion before you finish.

## The process

1. **List the spec.** Read it to the end. In your working notes, outside the repository, list each behavior it asks for and each check it names: commands, scans, suites that must pass, files that must exist. This list is the scope.
2. **Take the broad reading.** When the spec names a feature, it covers every existing entry point, caller and data representation in the repository that the feature can reach. Search for them and add each one to the list.
3. **Record the starting point.** Save the output of `git rev-parse HEAD` as the base. Run the existing tests and note the result.
4. **Read what governs the code you will touch.** Its comments and documentation state how it is meant to behave. Find how this codebase already reports errors and warnings, names things, and ships tests and examples alongside a feature of this kind. Do the same.
5. **Implement with TDD**, fixing each behavior where it lives.
6. **Run the closing checks**, then report.

## Fix each behavior where it lives

Some existing function already owns the behavior the spec changes. Repair that function, keeping its name and signature. A new wrapper, event or parallel path that produces the right result while the old function still produces the old one leaves every other caller of that function without the fix.

For a limit or a rejection, test the first value outside the valid range beside the last value inside it.

## Existing behavior is a requirement

Every assertion in a test that existed at the base is a requirement, equal to the spec. So is every function, helper, signature, default value, configuration setting and error shape those tests or the documentation name.

When your change makes an existing test fail or stop compiling, change your implementation until the test passes unmodified. Add the new behavior alongside the old interface: keep the old helper, keep the old return shape, keep the old default.

A goal the spec states in general terms covers what it must and nothing more. It does not name the existing assertion, default or setting you are about to change. Two things can authorize changing one: the spec naming that exact function, value or setting, or your human partner's answer when you ask. With neither, it stays, and you edit only the lines the authorization covers.

## Closing checks

Run all five. Each one produces output you can read.

1. **Existing tests intact.** `git diff <base> --diff-filter=MDR --stat` lists every pre-existing file you changed, deleted or renamed. Open the diff of each test file in that list. For each removed or changed line, quote the words of the spec, or of your human partner, that name that exact behavior. With no such words, put the original line back, keep the tests you added, and fix the implementation.
2. **Named checks pass literally.** Run every check from your list exactly as the spec wrote it. A scan for a string fails when the string is present, whatever the string is doing there. Change the code until the literal check passes.
3. **Every listed behavior has a test** you watched fail and then pass, including each entry point from step 2.
4. **The owning function shows the fix.** Call each function you identified as owning a changed behavior directly, with the input from the spec. It returns the new result. When only a new path does, move the fix into the function.
5. **Nothing extra changed.** Read `git diff <base> --stat`. Each changed default, configuration value, public name and dependency is named in the spec, or returns to its base value.

Report what you ran and what it printed. List anything the spec asks for that you could not deliver without breaking existing behavior.
