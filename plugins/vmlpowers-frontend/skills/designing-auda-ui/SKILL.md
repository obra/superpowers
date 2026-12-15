---
name: designing-auda-ui
description: Use when designing, building, styling or reviewing anything for auda or auda.dev (Agentic Verified Accounting) - pages, sections, components, cards, buttons, CSS, design tokens, colours, spacing, typography, fonts, images, photos, diagrams, rules, logotype, logo, icon, favicon, and app or data views (dashboards, charts, tables, KPI summaries, filters, loading and error states). Only when the request itself is about auda or auda.dev; a folder or file name alone is not enough. Holds the auda brand rules (monochrome ink on white, layer contrast, spacing tokens, greyscale images, corporate ID), a contrast checker and a brand lint. Not for other VML apps.
---

# Designing auda UI

auda (auda.dev) is monochrome: black ink on white paper, colour only as one solid field at a time, square corners, Geist Regular, strict spacing steps and greyscale images. This skill is the auda design manual (v2, 9 December 2026) in text form, with the official logo files in `assets/`, every value in `tokens.css` and a contrast checker, `contrast-check.mjs` (in this skill's base directory, run as `node <skill-dir>/contrast-check.mjs`), that proves each pairing instead of eyeballing it, and a brand lint, `brand-lint.mjs` (run as `node <skill-dir>/brand-lint.mjs <file or dir>`), that scans CSS and HTML for the mechanical rules. The hard rules below are the summary. The topic files hold the detail and the reasons. Values the manual does not give are marked *derived* and listed in `open-points.md`.

## Hard rules

1. Ink on white: `surface` page, `surface-subtle` cards, `ink` headlines and rules, `text-body` running text, `text-muted` meta. One colour field per section, one hue per element, except inside diagrams (`diagrams.md`).
2. Content on its ground (text, icons, focus rings, text over images) sits in the opposite ramp half (steps 0-4 vs 5-9) and passes WCAG: 4.5:1 small text, 3:1 large text (24px or more at 375px: only `display-*` and `heading-*` tokens), 3:1 focus.
3. Lines and decoration (borders, dividers, outlines) need 3:1 against the adjacent colour (`--ui`), no half rule.
4. Surface on surface needs an `ink` border or a 2-step difference. Only exception: a borderless step-8 card (`surface-subtle` or a hue's step 8) on white with at least `space-32` to every neighbouring surface.
5. On light grounds, no text lighter than `text-muted` (grey-4). grey-5 is never text. Never ink on `blue-3` or darker hue steps.
6. Always run `node <skill-dir>/contrast-check.mjs <fg> <bg> [--size <token>] [--ui|--focus]` for any pairing not already in `colour-and-contrast.md`, and pass the type token, not a px size.
7. Only `--space-*` tokens for margin, padding and gap; no raw px or rem (15px becomes `space-16`). Components set no outer margin.
8. Images are greyscale, or greyscale plus one single-hue overlay. Text over an image gets a scrim or panel and a checked ratio.
9. Geist and Geist Mono at 400 only, never bolder. Platypi Light italic only for eyebrows, figure labels and bylines. Fraunces italic only for diagram node labels (`typography.md`). Tracking 0, `--text-*` tokens only. Hierarchy from size, whitespace and rules, never weight. Sentence case.
10. Radius 0. Circles only for point-like diagram nodes, bank-logo nodes and swatches.
11. Never `border-style: dotted`. Dots are radial-gradient circles at the manual's pitch (`corporate-id.md`).
12. Logotype and icon are the official SVGs in `assets/` only, as `<img>`: wordmark 34px high in the header, 26px in the footer; the icon (the A alone) for favicon, app tile and the diagram orchestrating element. Black file on white and steps 6–9; white file only on `grey-1`–`grey-3`, `blue-1`, `blue-2`, `green-1`, `green-2`, `red-1`, `red-2`. Never set "auda" or the A in a typeface, redraw, stretch or recolour a mark.
13. No visible colour gradients; CSS gradient functions only as the dot and solid-fill technique in `corporate-id.md`. Light is the default and there is no dark theme (no dark token set yet); a dark solid section ground is fine. No beige or cream grounds.
14. Derived values are flagged as *derived* where you use them, never presented as brand.
15. Before calling auda CSS or HTML done, run `node <skill-dir>/brand-lint.mjs <file or dir>` and fix every error. It checks weights, tracking, radius, dotted borders, raw spacing and type, raw hex, gradients, disabled opacity, uppercase and Google Fonts links. It does not check contrast (rule 6) or layout.
16. App and data views (dashboards, charts, tables, KPI summaries, filters, loading states) follow `data-ui.md`: at most one grey block per view, monochrome chart fills, count and share in separate columns, no striping, no spinner.

Token names (from `tokens.css`, use them even if you cannot open it): colours `--<ramp>-<0-9>` for grey, blue, green, yellow, red, plus `--ink`, `--text-body`, `--text-muted`, `--surface`, `--surface-subtle`. Space `--space-4`, `-8`, `-12`, `-16`, `-20`, `-24`, `-32`, `-40`, `-52`, `-72`. Type pairs `--text-<name>-size` and `--text-<name>-lh` for `display-96`, `display-88`, `heading-72`, `heading-60`, `heading-48`, `heading-40`, `body-32`, `body-24`, `body-20`, `body-18`, `mono-18`, `accent-32`, `accent-25`, `accent-21`, `diagram-36`. Faces `--font-sans`, `--font-mono`, `--font-accent`, `--font-diagram`. Card padding is `--space-32`, group to group `--space-32`, heading to text `--space-24` (*derived*).

## When to read

- `tokens.css`: every colour, space, type, rule and frame value. Copy it into the project; never retype hex or px.
- `colour-and-contrast.md`: ramps, the three contrast tiers, the step-8 card exception, checker commands, the manual's pairs.
- `typography.md`: faces, how to load them (self-hosted, no Google Fonts link), the type token table, fluid scaling, which tokens count as large text.
- `data-ui.md`: app and data views — chart fills, chart key, number tables, summary figures, loading and progress, the filter sentence, checkbox and radio, density, pinned blocks.
- `spacing-and-layout.md`: the spacing scale, relation mapping (card padding, heading to text, group to group), columns, frame insets.
- `images.md`: greyscale processing, overlay defaults, tone clamping, text over images, texture tiles.
- `corporate-id.md`: the dot-broken rule, dotted borders, the frame, the logo and icon files, which file on which ground, sizes, shape.
- `diagrams.md`: the diagram exception zone, node shapes, fills by role, labels.
- `states.md`: links, focus ring, hover, active, selected, disabled, error and success without colour.
- `open-points.md`: the manual's open points, missing assets, rulings, and every derived value. Read it before calling any value final.

## Relationship to other frontend skills

- `vmlpowers-frontend:writing-frontend-code` still governs code conventions (TypeScript, state, forms, the four view states). Where it conflicts with this skill on a visual matter, this skill wins for auda. The conflicts that come up, and the auda answer:

  | Convention | auda answer |
  |---|---|
  | Spinner inside the button for a 1–2 s action | Three ink dots pulsing inside the disabled button (`data-ui.md`) |
  | Skeleton loader | Plain blocks two ramp steps off their ground, opacity pulse only; no shimmer gradient |
  | Striped table rows | None; rows separate by space or a `grey-5` hairline |
  | Snackbar or alert colours | Text, icon and border, never colour alone (`states.md`) |
- `vmlpowers-frontend:designing-frontend-ui` gate: for auda, Route A's "Do you have a design manual?" is answered by this skill. Skip manual generation and reference-shot capture until the site exists.
- `frontend-design:frontend-design` (or a repo's own frontend-design skill) aesthetic exploration is not used for auda. The aesthetic is fixed by the manual. If the user asks for that skill anyway, take only its users, use cases and principles (for example from a project's design-context file, .impeccable.md) and keep every visual choice from this skill; its fonts, palette and "bold direction" never apply.

## Red flags

Seen in baseline runs or predicted, without this skill. Each one means stop and apply the rule.

| Thought or code | Reality |
|---|---|
| "No repo, so I'll guess the tokens" (`--space-4, 16px`, `--radius-md`) | The tokens exist: `tokens.css`. Use their names |
| `padding: 15px` "because you asked" | Not a step. Use `space-16` and say why |
| Two grey cards with `gap: 16px` and no border | 1-step surfaces need `space-32` between them or an `ink` border |
| `border: 1px solid transparent` as the card edge | Not an edge. Use the `space-32` gap or a real `ink` border |
| A grey caption in "some light grey" on the grey card | `text-muted` on `surface-subtle` is 5.0:1; nothing lighter. Run the checker |
| Colour hero photo with a black `linear-gradient` scrim | Greyscale or single-hue overlay; scrim is a solid panel or flat overlay, no gradient. Check the sampled tone |
| `font-weight: 600`, `letter-spacing: -0.02em` on headlines or buttons | Regular 400, tracking 0, size tokens only |
| `border-radius: 8px` or `.5rem` on a card or button | Radius 0. 8px exists only on diagram nodes |
| `clamp(2.25rem, ...)` or raw rem sizes | Use `--text-*` and `--space-*` tokens; they are already fluid |
| `opacity: 0.5` for disabled | Dashed border plus a readable `text-muted` label (`states.md`) |
| "The design gate route question comes first, so I'll write nothing auda-specific" | The gate's manual step is answered by this skill. Apply these rules in whatever you write |
| Inventing `--text-body-16`, `--text-heading-32`, `--text-display-1` | Not tokens. Use the names in the token list above |
| A placeholder box or `<span>AUDA</span>` in Geist where the logo goes | The official files are in `assets/`. Copy them and use `<img>` |
| A white Fraunces "A" on the diagram orchestrator square | Use `assets/auda-icon-white.svg`. Never set the A in a face |
| Black wordmark on a `blue-3` banner or a `blue-1` tile | Black only on white and steps 6–9. On `blue-1` use the white file; on `blue-3` no logo |
| Inlining both SVGs, or `fill: currentColor` on the mark | The files share ids and classes, and recolouring is banned. Pick the black or white file as `<img>` |
| "The folder is called auda, so this portal task is auda" | Fire only when the request is about auda. Other apps never get auda rules |
| "It passes 3:1 at 24px" for `body-24` | `body-24` renders 18px on phones: small text. Pass `--size body-24` |
| KPI summary as three grey `surface-subtle` cards, filters in a grey side panel | Reads heavy. One grey block per view at most; figures hang from an `ink` rule, filters become a sentence (`data-ui.md`) |
| Red / green / amber bar segments, or the `chart-*` tokens for a new chart | Monochrome: `ink`, `grey-5`, ink dots on white (`data-ui.md`) |
| `<td>4,583 <span>96.2%</span></td>` right-aligned as one unit | The pair drifts row to row. Count and share in separate right-aligned columns, tabular digits, one fixed decimal |
| `tr:nth-child(odd) { background: var(--grey-8) }` | One-step fill between rows breaks tier 3. No striping |
| `border-radius: 50%` spinner or a shimmer `linear-gradient` skeleton | Circles and gradients are reserved. Ink progress dots; two-step skeleton blocks |
| `text-muted` meta line on the lime `green-7` band | 4.48:1, fails. Use `text-body` there (`colour-and-contrast.md`, checked pairs) |
| `<link href="https://fonts.googleapis.com/…">` | Sends visitor IPs outside the EU. Self-host the faces (`typography.md`) |
| A sticky chart key that wraps to three lines on phones | Hides focused rows. Unpin it below the breakpoint (`states.md`) |
| The key repeats each series' date and count from the summary above | Every value once per view. The key maps marks to names only |
