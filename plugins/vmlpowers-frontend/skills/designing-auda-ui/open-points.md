# Open points

Everything here is unconfirmed. Use the value given, but never present it as brand. When the designer settles an item, update the value in `tokens.css` or the topic file, and delete the row here.

The source is the Auda visual identity guidelines 1.0 (December 2026) with the delivered design files (logo, fonts, palette, frames, illustrations, look-and-feel pages). They replace the earlier design manual v2 (9 December 2026). Three labels are used:

| Label | Meaning |
|---|---|
| (none) | Read from the guidelines 1.0 or the delivered files |
| *derived* | Not in the guidelines; worked out by this skill from their rules or samples |
| *carried over* | Kept from the earlier manual v2 because the guidelines 1.0 are silent on it and nothing contradicts it |

## What the guidelines do not cover

| Area | What the skill does now |
|---|---|
| App and data views: forms, inputs, filters, buttons, tables, tags, loading, errors | All of `data-ui.md` and most of `states.md` are proposals built from the documented elements (lines, mid-grey labels, dotted underline, Platypi Italic). A designer should confirm them or extend the guidelines |
| Spacing scale, grid, column widths | `spacing-and-layout.md`, *derived* and partly *carried over* |
| Type sizes | The guidelines give weights, line-height rules and two samples; the token scale is read from the look-and-feel pages or *carried over* (`typography.md`) |
| Phone and tablet sizes | Every 375px minimum is *derived* |
| Image treatment | No written rule; `images.md` describes the samples |
| Dark version | "On dark backgrounds, use white or light neutrals" and the white logo files. No dark token set, so no dark theme |

## Open points in the guidelines themselves

| Item | What is unclear | What the skill does now |
|---|---|---|
| "Line and tagline" badge | Shown as a logotype version (p. 6), but no artwork file is in the delivered package | Not used until the file arrives |
| Accessibility of the palette | The guidelines say the palette "may need to be revised to improve accessibility" | The contrast tiers and the checker (`colour-and-contrast.md`) |

## Changes from the earlier manual v2

Rules the skill held before and no longer holds, because the guidelines 1.0 say otherwise:

| Was | Now | Source |
|---|---|---|
| Geist Regular 400 only; hierarchy never from weight | Medium for large titles, Semibold for small titles, Regular for body text | p. 11 |
| Four faces: Geist, Geist Mono, Platypi Light, Fraunces | Two typefaces: Geist and Platypi Italic. Fraunces is gone; diagram labels are Platypi Italic | p. 11 |
| Running text in `grey-2` | Titles and body text are digital black; `--text-body` now aliases `grey-1` | p. 11 |
| Diagram node names in pure black `#000000` | All text is `ink` | p. 11 |
| One colour field per section, one hue per element, never two hues touching | Colour in small amounts; the secondary palette for illustrations and data; combine one colour or one step; never a whole page in one colour | p. 16 |
| Charts strictly monochrome | Greyscale or secondary-palette steps (both shown) | pp. 16, 49–50 |
| Images greyscale or single-hue overlay only | Colour photos and colour tiles are in the samples; greyscale is optional | pp. 32–33 |
| Hero rule 8px + 4px, article rule 3.94px + 1.97px, each with its own dot pitch | One construction: 5px and 3px lines, dots at 125%, 15px apart, scaled as a whole | p. 25 |
| Frame lines 5px and 2.5px, 20px apart, dots the size of the stroke | 5px and 3px, 15px apart, dots 125% of the stroke, rounded ends towards the dots | p. 25 |
| Orchestrating element: an `ink` square with the white icon | An `ink` disc with the white icon | pp. 18–25 |
| The name written "auda" | "Auda" in body text | p. 8 |
| Filters preferably as one sentence | Rows by default, the sentence as an alternative; both are proposals | not in the guidelines |

## Carried over from the earlier manual v2

| Value | File |
|---|---|
| Dotted underline sizes: nav 2.5px dots at 8.19px, "View all" 5px dots at 10.47px | `corporate-id.md`, `tokens.css` |
| Wordmark 34px high in the header, 26px in the footer | `corporate-id.md` |
| Logo grounds: black file on white and steps 6–9, white file on `grey-1`–`grey-3`, `blue-1`, `blue-2`, `green-1`, `green-2`, `red-1`, `red-2`; no logo elsewhere | `corporate-id.md` |
| Presentation sizes `display-96`, `display-88`, `heading-60`, and `heading-40` for the article title | `typography.md` |
| Column widths 1172 and 602 as centred max-widths | `spacing-and-layout.md` |
| Spacing steps 52 and 72 | `spacing-and-layout.md` |
| Layered architecture diagrams: 8px container nodes, dashed "intended" outline, fills by role (which mix steps 6–8) | `diagrams.md` |
| Greyscale and single-hue overlay as optional image treatments | `images.md` |
| Square corners everywhere (`--radius: 0`), tracking 0, sentence case, no gradients, no beige grounds | `corporate-id.md`, `typography.md`, `colour-and-contrast.md` |
| The ink-on-step contrast numbers in the checker's reference pairs | `contrast-check.mjs` |

## Rulings

| Item | Skill says | Why |
|---|---|---|
| grey-5 text | Never text, at any size. Non-text only (borders, gridlines, chart marks; 3.9:1 passes `--ui`) | The guidelines: lighter greys are for dividers and grounds only. grey-5 and white also sit in the same half |
| Fluid large text | A fluid type token is large text only if its 375px minimum is 24px or more: `display-96`, `display-88`, `heading-72`, `heading-60`, `heading-56`, `heading-48`, `heading-40` | The others render below 24px on phones (`typography.md`) |
| `blue-7` on `blue-3` | 24px or more only; below that white or `grey-8` | 4.17:1 is below 4.5:1 |
| ink on `blue-3` | Never | 3.2:1 and the same half; the guidelines use white on that band |
| Same step of two hues in a chart | Needs a second cue besides hue | `green-4` on `red-4` is 1.00:1 (`data-ui.md`) |
| Closed frames and dividers | Never. Every frame line and open line has its opening with dots, as p. 25 says. The fully closed versions drawn on pp. 19, 28, 30, 35 and 45 are not used | Asked and confirmed on 15 December 2026: always use the version with dots |
| Text before mock-ups | The skill follows what the guidelines say in writing. Where a sample page, slide or mock-up in the PDF shows something else (a third typeface in a slide footer, chart colours outside the palette, a wrong swatch on p. 14), the written rule stands and the mock-up is not copied. Samples are used only where the text is silent, and then marked *derived* | A mock-up can be wrong; the text is the rule. Decided by the team on 15 December 2026 |
| Typefaces | Geist and Platypi Italic only. No Geist Mono | p. 11: "Auda uses two typefaces" |
| Chart colours | Only palette steps | p. 16 |
| Accent type | Platypi Italic (400 italic), 24px and below, exactly as written on p. 11. Larger or heavier Platypi in the sample mock-ups and delivered illustrations is not copied | The written rule wins over how a mock-up happens to render; confirmed by the team on 15 December 2026 |
| Black | Always digital black `#1D1D1B` (`ink`), never pure black `#000000`, although the palette pages draw a pure black swatch | The guidelines' text names digital black for screen (pp. 8, 11, 16); confirmed by the team on 15 December 2026 |

## Derived values

Each is marked *derived* in place.

| Value | File |
|---|---|
| The halves (steps 0–4 dark, 5–9 light) | `colour-and-contrast.md`, `contrast-check.mjs` |
| The three contrast tiers, the step-8 card exception (`space-32` to every neighbour; the team's choice) | `colour-and-contrast.md`, `spacing-and-layout.md` |
| Spacing scale 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 · 52 · 72, fixed below 24, and the relation mapping | `spacing-and-layout.md`, `tokens.css` |
| Fluid `clamp()` scaling of type and space between 375 and 1920, every 375 minimum, body text never below 16px | `typography.md`, `spacing-and-layout.md`, `tokens.css` |
| No title token between 24 and 40px (Medium is defined from 40px, Semibold up to 24px). Type sizes read from the look-and-feel pages: `heading-72`, `heading-56`, `heading-48`, `title-24`, `body-32`, `body-24`, `body-20`, `body-18`; the added `title-20` and `title-18`; a title keeps its weight when it shrinks below 40px on phones | `typography.md` |
| Self-hosting the faces instead of a Google Fonts link (EU data residency) | `typography.md` |
| Frame and open-line CSS; `--k` scaling; "gap" read as dot centre to dot centre; about one pitch from a line end to the first dot; the number of dots and the position of an opening; the order of the two lines in a divider; only the heavy line of a divider opens; `aria-hidden`; frame dropped or single below 768px; the round badge's inset | `corporate-id.md` |
| Diagram stacked-list fallback below 768px, connector dash lengths, node CSS | `diagrams.md` |
| Text-over-image contrast method | `images.md` |
| All state treatments: hover and active steps, focus ring, current page mark, selected bar, disabled dashed `grey-5` border, error bar, sticky header offset, unpinning pinned blocks on phones | `states.md` |
| All of `data-ui.md`: one grey block per view, the greyscale and colour chart sets and the three-outcome example, chart key, number-table rules, summary figures under a line, skeleton and in-button progress dots, filter rows and filter sentence, square checkbox and radio, density rules | `data-ui.md` |

## Sources dropped

| Source | Why |
|---|---|
| Design manual v2 (9 December 2026) | Replaced by the guidelines 1.0; remaining values are listed above as *carried over* |
| Refactoring UI | Could not be verified, so `states.md` does not cite it |
