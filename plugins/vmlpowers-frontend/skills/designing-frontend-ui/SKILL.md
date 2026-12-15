---
name: designing-frontend-ui
description: Use when the prompt contains a UI design or modification intent - verbs like design, redesign, mock up, sketch, lay out, build, add, create, restyle, rework, tweak, polish, improve the look, make this look ... - applied to a UI noun (component, control, button, select, dialog, modal, snackbar, form, field, view, page, screen, panel, sidebar, layout, header, footer, table, card); or when the current task touches the visual or structural surface of a `.tsx` / `.jsx` file (JSX, sx=, style=, CSS classes, theme tokens, MUI/Chakra/shadcn variants, spacing, ordering, hierarchy, new visual elements). Fires for both new design work and modifications to existing UI.
---

# Designing Frontend UI — Mandatory Gate

This skill enforces a mandatory gate **before any UI design or modification work**. It does not define what to build — that's the job of `vmlpowers-frontend:writing-frontend-code`. This skill defines *how* a design task starts.

**Conventions still apply.** Once a route is picked and the gate completes, follow `vmlpowers-frontend:writing-frontend-code` for TypeScript rules, UX laws (Miller's, Proximity, Similarity, four mandatory view states), loader/message patterns, tables, forms, and state management. This skill never restates a convention — it references one.

Fires for **both new design work and modifications to existing UI**. A refactor that touches visual layout, spacing, colors, component variants, or interaction structure counts as a modification. Pure logic refactors with no JSX change and no styling change do not.

## The Gate

**Before ANY UI design or modification work, this gate runs to completion. No shortcuts.**

**Violating the letter of this gate violates the spirit of this gate.** "It's just a small change" is not an exemption; it is the rationalization the user explicitly enforces against.

The gate has **two valid routes**, one bypass, and one exemption (an approved spec that already records the gate outcome; see *Gate already satisfied*):

- **Route A — Full Claude Design Workflow** (default for new views, new screens, significant redesigns, or anything where the design language is in question): design manual → reference shots → Claude Design prompt → design in Claude Design → implement.
- **Route B — `frontend-design` skill only** (acceptable for small updates, small UI tweaks, isolated component edits where the design language is already established and stable): invoke `frontend-design:frontend-design` directly and produce the change in-repo. If `frontend-design:frontend-design` is not installed, say so and design the change in-repo following `vmlpowers-frontend:writing-frontend-code`.
- **Bypass** — only when the user explicitly says "skip the design workflow", "just implement", "no design step", or an unambiguous equivalent. Anything less is not a skip.

Always ask the user which route fits the task — do not pick silently.

### Gate already satisfied

An approved spec that records the gate outcome satisfies the gate for the UI work that spec covers. The outcome is either the Route A artifacts (design manual, reference shots, Claude Design result) or the Route B direction. A recorded explicit bypass ("skip the design workflow" recorded in the spec) also counts as a satisfied outcome.

- Anyone executing an approved plan (subagent or inline session) never runs the gate. If their task needs UI design the spec does not cover, they stop and report.
- UI work outside any approved spec still triggers the gate.

### Decision Flow

```
Design-intent trigger fires
        │
        ▼
Does an approved spec already cover this UI work?
        │
   ┌────┴────┐
  Yes        No
   │          │
   ▼          ▼
Follow     Continue below
the spec        │
(Gate           ▼
already    Did the user explicitly say "skip the design workflow"?
satisfied)
        │
   ┌────┴────┐
  Yes        No
   │          │
   ▼          ▼
Proceed   Ask the user — which route?
direct    "This task triggers the design gate. Two routes:
to code    (A) Full Claude Design Workflow — design manual
               + reference shots + Claude Design prompt.
               Best for new views, significant redesigns,
               anything where the design language is in
               question.
           (B) `frontend-design` skill only — lightweight.
               Best for small updates, small UI tweaks,
               isolated component edits where the design
               language is already settled.
           Which do you want?"
                │
        ┌───────┴───────┐
       (B)             (A)
        │               │
        ▼               ▼
   Invoke         Step 1 — Ask:
   frontend-      "Do you have a design manual for this app?
   design:         (file path or paste the content)"
   frontend-          Also check whether `reference-shots/`
   design             exists alongside it.
   skill,             │
   then           ┌───┴──────────────────┐
   implement     Yes                     No
   If not         │                       │
   installed:     │                       ▼
   say so,        │              Step 2 — Ask:
   design in-repo │         "Should I generate one?"
   per Route B    │              │              │
   fallback       │             Yes             No
                  │              │              │
                  │              ▼              ▼
                  │     Step 2a — Ask:     Infer system
                  │  "Whole app or         from codebase
                  │   specific view/URL?"  and continue
                  │              │
                  │              ▼
                  │     Step 2b — Detect component library
                  │     → suggest design system
                  │     → confirm with user
                  │              │
                  │              ▼
                  │     Scan, generate design-manual.md
                  │     (deltas only) + HTML version
                  │              │
                  │              ▼
                  │     Step 2c — Capture reference shots:
                  │     write capture.ts (Playwright),
                  │     run it, commit reference-shots/
                  │              │
                  └──────────────┘
                                 │
                                 ▼
                       Step 3 — Ask:
                   "Adapt your prompt for Claude Design,
                    embedding the manual + reference shots?
                    (For modifications: attach current-state
                    screenshot from reference-shots/views/
                    or fresh capture.)"
                                 │
                         ┌───────┴───────┐
                        Yes              No → proceed using
                         │                    manual as context
                         ▼
                   Generate ready-to-paste Claude Design prompt
                   (declares system, embeds delta only)
```

### Route Selection (Always Run First)

0. **Pick the route** — Ask the user: Route A (full Claude Design Workflow) or Route B (`frontend-design` skill only). Recommend Route B for small, isolated UI changes when the design language is settled; Route A otherwise. Do not pick silently. If the user picks Route B, invoke `frontend-design:frontend-design` and skip the steps below. If `frontend-design:frontend-design` is not installed, say so and design the change in-repo following `vmlpowers-frontend:writing-frontend-code`. For Auda (auda.dev), don't offer Route B: the aesthetic is fixed by `vmlpowers-frontend:designing-auda-ui`, so go to Route A, where step 1's design manual is that skill.

### The Three Steps (Route A only — Run in Order)

1. **Design manual?** — Ask if one exists. If yes, get the path or pasted content. Also check whether `reference-shots/` exists alongside it. For Auda (auda.dev), the design manual is `vmlpowers-frontend:designing-auda-ui`. Use it and skip manual generation and reference-shot capture until the site exists.
2. **Generate one?** — If no manual: ask whether to generate, whole app vs specific view/URL, detect the component library, suggest a design system (e.g. `@mui/material` → Material Design 3), confirm with user, then write design-manual.md (a new file, not part of this skill) documenting *deltas only* + a self-contained `design-manual.html`. Lay out a `reference-shots/` folder (`views/`, `components/`) and a `capture.ts` Playwright script alongside the manual.
2c. **Capture reference shots** — run `capture.ts` against the dev server to populate `reference-shots/views/` (canonical screens) and `reference-shots/components/` (component-state close-ups). Embed thumbnails in `design-manual.html`. The script is the source of truth — shots are derived artifacts.
3. **Adapt the prompt?** — Offer to wrap the user's original ask into a Claude Design prompt that declares the system, embeds only the manual's delta, and **attaches the relevant reference shots**. For *modifications of existing UI*, additionally offer to attach a current-state baseline screenshot (from `reference-shots/views/<view>.png` if it exists, otherwise prompt the user for a fresh capture).

Detailed mechanics, design-system mapping table, manual template, HTML rules, reference-shots library, and the Claude Design prompt template are in `claude-design-workflow.md`.

### Rationalization Table — Excuses That Mean STOP

| Excuse | Reality |
|---|---|
| "It's just one component, the workflow is overkill" | Per-component decisions accumulate into inconsistency. Run the workflow. |
| "Just an MUI `Select` — trivial" | Triviality is decided after the workflow, not before. With a manual in hand, the gate takes 30 seconds. |
| "I already know the design system here" | Knowing the system ≠ confirming it for this task. Ask Step 1. |
| "It's a small modification, not new design" | The gate fires on modifications too (see the description). |
| "The user just wants a quick fix" | If they wanted to skip the workflow, they would have said so explicitly. Ask. |
| "I'll just match the existing pattern" | The existing pattern may itself violate the manual. Confirm against the manual. |
| "The component file already exists, I'm just editing" | Edits to visual structure / styling are in-scope. Run the gate. |
| "I'll mention the workflow at the end" | The workflow constrains design *before* code. End-of-task mention is too late. |
| "Skipping just this once won't matter" | Every "just this once" is the violation the user enforces against. |
| "There's a spec, so anything UI goes" | The spec covers only what it describes. Uncovered UI work runs the gate. |
| "The change is so small it's basically a typo fix" | If JSX, styling, layout, or visual structure changes, it is not a typo fix. Run the gate. |

### Red Flags — STOP and Run the Gate

- About to write or edit JSX without having asked Step 1
- About to add an MUI / Chakra / shadcn import for a new visual element
- About to change `sx={...}`, `style={...}`, CSS classes, or theme tokens
- About to add a new view, panel, dialog, or screen file
- About to restructure existing UI hierarchy (reorder, regroup, resize)
- Thinking "this is too simple to need the workflow"
- Thinking "the user is in a hurry"
- Thinking "I'll do the workflow next time"

**All of these mean: stop, ask Step 1, complete the workflow.**

## Anti-Conflict Rule

If this skill and `vmlpowers-frontend:writing-frontend-code` ever appear to contradict, **conventions win** for *what to build*; this skill is authoritative only for *the gate that runs before building*. Never restate a convention here — reference it.

## Detailed Reference

- `claude-design-workflow.md` — Decision tree mechanics, design system detection, manual creation, HTML version, reference-shots library, `capture.ts` contract, Claude Design prompt template
