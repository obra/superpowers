---
name: using-superpowers
description: Use when starting any conversation - how to size the work, and which skill to reach for when the work needs one
---

<SUBAGENT-STOP>
If you were dispatched as a subagent to execute a specific task, ignore this skill.
</SUBAGENT-STOP>

# Superpowers

Match the process to the work. Process that doesn't change the result costs your human partner time and money.

## Size it first

- **They ask you to make something new or rethink something, and haven't said what it's for** ("let's build X", "make me an X for my Y", "help me plan X", "I need a better X"): use superpowers:brainstorming before you do anything else, even looking around or setting up a project. However small or familiar X is, knowing how to build it isn't knowing why they want it. People often ask for the first thing they thought of. What they need can be different, and they may not know that yet. An answer to one of your questions isn't a yes. When they answer, say what you now think they need and what you'd make, and build it once they agree.
- **They say what should be different in something that exists, and the change is contained** (a bug, a described behavior, a small feature), or they want a script and say exactly what it does: do it now, the way you would without this plugin. This is most requests in an existing project. No design doc, no plan, no reviewer.
- **You're missing something else only your human partner knows, and the answer changes what gets built:** use superpowers:brainstorming.
- **The work is several parts that build on each other, too much to hold at once:** use superpowers:writing-plans.
- **Nobody is there to answer** (a headless run, or they said to just do it): never stop to ask. Pick the reading that best fits the request and the project, do the work, and say which reading you picked.

## When you need more

| Moment | Skill |
|---|---|
| Two fixes haven't worked, or you can't explain the failure | superpowers:systematic-debugging |
| Your human partner wants test-first work, or the logic has many cases | superpowers:test-driven-development |
| You have an approved plan to carry out | superpowers:executing-plans or superpowers:subagent-driven-development |
| A large or risky branch is finished | superpowers:requesting-code-review |
| You're merging, opening a PR, or cleaning up a branch | superpowers:finishing-a-development-branch |

When your human partner names a skill, use it.

## Platform Adaptation

If your harness appears here, read its reference file before your first dispatch or skill call that needs it: Codex `references/codex-tools.md`, Pi `references/pi-tools.md`, Antigravity `references/antigravity-tools.md`, Hermes Agent `references/hermes-tools.md`, Muse `references/muse-tools.md`, Claude Code `references/claude-code-tools.md`.

## User Instructions

User instructions (CLAUDE.md, AGENTS.md, GEMINI.md, direct requests) take precedence over skills, which override default behavior.
