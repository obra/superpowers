# Open points

Everything here is unconfirmed. Use the value given, but never present it as brand. When the designer settles an item, update the value in `tokens.css` or the topic file, and delete the row here.

## The manual's own open points (v2, page 19)

| Item | Manual status | What the skill does now |
|---|---|---|
| Fraunces Italic weight | Unconfirmed, about 420 | Uses 400 (`typography.md`) |
| Chart colours | Four values outside the ramps | `chart-ochre #BA7A00`, `chart-near-black #0C0C0C`, `chart-teal-fill #7DD1DC`, `chart-teal-line #1A748B`. No ramp step, so the checker cannot apply the half rule. Chart marks only, never text. The palette sheet of 8 December 2026 does not contain them, and the manual says to pull them into the ramps before building more charts: new charts use ramp steps (`colour-and-contrast.md`) |
| Texture tile colours | Matched by eye; slides 35 and 37 are raster | Tiles stay raster images, not CSS (`images.md`) |
| Palette sheet | The red-1 swatch carries a dashed grey outline that no other swatch has; meaning not documented | Ignored. red-1 is used as a plain ramp step |
| Dark version | White wordmark and icon exist; no dark token set; approved dark grounds inferred from contrast | Light stays the default, no dark theme. White files only on the manual's listed dark grounds (`corporate-id.md`) |
| Banner contrast | blue-7 on blue-3 is 4.2:1 | Corrected: large text (24px or more) only, else grey-8 (see Rulings below) |
| Diagram rules | Section 08 is a working decision, not from the deck | Encoded as a working decision (`diagrams.md`) |

## Missing assets

The official logotype and icon SVGs arrived on 8 December 2026 and are in `assets/`.

| Asset | Status | What the skill does now |
|---|---|---|
| Original dot-broken rule CSS | Does not exist yet (the manual's page 9 has only the HTML) | CSS written from the geometry table, marked *derived* (`corporate-id.md`) |

## Rulings and corrections to the manual

| Item | Manual says | Skill says | Why |
|---|---|---|---|
| grey-5 text | "grey-5 on white 3.9:1, large text only" | grey-5 is never text, at any size. Non-text only (borders, gridlines; 3.9:1 passes `--ui`) | grey-5 and white sit in the same (light) half, so the half rule forbids it (`colour-and-contrast.md`) |
| Fluid large text | Large text is 24px or more | A fluid type token is large text only if its 375px minimum is 24px or more: `display-96`, `display-88`, `heading-72`, `heading-60`, `heading-48`, `heading-40`. `body-24` and `accent-32` are small text | They render at 18px and 20px on phones (`typography.md`) |
| blue-7 on blue-3 | "keep that text 18px or larger, or use grey-8" | 24px or more, or grey-8 | 4.17:1 is below 4.5:1, so it is large text only (`colour-and-contrast.md`) |
| ink on blue-3 | Contrast table: 3.2:1 "large text only"; prose: "never put ink text on blue-3" | Never | Same half, and the prose rule (`colour-and-contrast.md`) |
| Nav link colour | p. 7: nav links in `#1A1A1A` | `--ink` (`#1D1D1B`) | Off-ramp and visually identical; p. 4 and p. 15 name ink for nav |

## Derived values

Not read from the manual. Each is marked *derived* in place.

| Value | File |
|---|---|
| Spacing scale 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 · 52 · 72 (only 20, 52 and 72 are in the manual) and fixed below 24 | `spacing-and-layout.md`, `tokens.css` |
| Fluid spacing minimums at 375px: 24→16, 32→20, 40→24, 52→32, 72→40 | `spacing-and-layout.md`, `tokens.css` |
| Type minimums at 375px (every token, for example `heading-72` 32, `body-18` 16) and body text never below 16px | `typography.md`, `tokens.css` |
| Fluid `clamp()` scaling of type and space between 375 and 1920 | `typography.md`, `spacing-and-layout.md` |
| Relation mapping (eyebrow→heading 12, heading→text 24, text→text 8, group→group 32, text→rule 24, card padding 32, section→section 72) | `spacing-and-layout.md` |
| Column widths 1172 and 602 as centred max-widths | `spacing-and-layout.md` |
| "A view = one page section" (a full-width band), so each section may carry its own colour field | `colour-and-contrast.md` |
| Halves: steps 0–4 dark, 5–9 light | `colour-and-contrast.md`, `contrast-check.mjs` |
| Diagrams as an exception zone to the one-colour-field and radius-0 rules | `colour-and-contrast.md`, `diagrams.md` |
| Lines tier: WCAG 1.4.11 only, no half rule; grey-6 guides exempt | `colour-and-contrast.md` |
| Step-8 card exception: a borderless `surface-subtle` or step-8 hue card on white needs at least `space-32` to every neighbouring surface (user's choice) | `colour-and-contrast.md`, `spacing-and-layout.md` |
| Image overlay defaults: one ramp, steps 3–5, 40–70% opacity, `multiply` / `screen` | `images.md` |
| Image tone range clamped to about grey-1 to grey-8 | `images.md` |
| Hero heavy dot run: starts at 11%, ends at 24.65%. 11 dots at 16px pitch span 13.65% of 1172px, more than the manual's 11–24% range. The page-8 render implies about 14px pitch, so the manual conflicts with itself | `corporate-id.md` |
| Hero thin dot run starts at 72% (inside the manual's 71–90%) | `corporate-id.md` |
| Article rule break follows the page-8 render (heavy line, dots, 16px stub at the right), not the table's "heavy near the left" | `corporate-id.md` |
| Rule CSS: the `cqi` scaling factors and `aria-hidden` on the rule | `corporate-id.md` |
| Frame break positions (12 dots, 25% down the right edge, 55% down the left edge), painted with `--ground`; frame dropped below 768px | `corporate-id.md` |
| Nav dotted underline padding (`space-8`) | `corporate-id.md` |
| Logo grounds: "pastel step" read as steps 6–9 of any ramp; no logo on hue steps 3–5, `grey-0`, `grey-4`, `grey-5`, `yellow-1`, `yellow-2` or photos (the manual lists neither); `<img>` not inline SVG (the files share ids and classes) | `corporate-id.md` |
| Diagram node names in pure black (`grey-0`, pp. 7 and 15) and all other diagram text in `ink`, against p. 14 "text stays ink" | `diagrams.md` |
| Diagram stacked-list fallback below 768px, connector dash lengths, node CSS | `diagrams.md` |
| All state treatments: underline offset and hover thickness, nav hover, current page mark, hover and active steps, selected bar, disabled dashed grey-5 border, error bar, sticky header offset | `states.md` |
| Unpinning pinned blocks that wrap on phones; keeping the focus band under hover shadows | `states.md` |
| All of `data-ui.md`: one grey block per view, monochrome chart fills (ink / grey-5 / ink dots at a 4px pitch), chart key layout, number-table rules, summary figures under a rule, skeleton and in-button progress dots, the filter sentence and its dotted-underline value controls, square radio, density rules, unpinning on phones | `data-ui.md` |
| Rule with content: splitting the hero rule across a row of columns (thin dots 12% into the last column, moved to the first when stacked; three-or-one layout) | `corporate-id.md` |
| Self-hosting the faces instead of a Google Fonts link (EU data residency) | `typography.md` |

## Sources dropped

| Source | Why |
|---|---|
| Refactoring UI | Could not be verified, so `states.md` does not cite it |
