---
name: designing-auda-ui
description: Use when designing, building, styling or reviewing anything for Auda or auda.dev (Agentic Verified Accounting) - pages, sections, components, cards, buttons, CSS, design tokens, colours, spacing, typography, fonts, images, photos, diagrams, rules, logotype, logo, icon, favicon, and app or data views (dashboards, charts, tables, KPI summaries, filters, loading and error states). Only when the request itself is about Auda or auda.dev; a folder or file name alone is not enough. Holds the Auda brand rules from the visual identity guidelines 1.0 (black and white with neutrals, Geist and Platypi Italic, the secondary palette for illustrations and data, open frames of lines and dots, the logotype), tokens, a contrast checker and a brand lint. Not for other VML apps.
---

# Designing Auda UI

Auda (auda.dev) is black and white: digital black on white, layered with neutrals, colour only in small amounts. Titles are Geist Medium and Semibold, text is Geist Regular, short accents are Platypi Italic. The graphic element is the open frame: lines that turn into dots, showing work that is not finished yet but is on its way. The identity is clear, calm and competent; it draws on book design and scientific reports. This skill is the Auda visual identity guidelines 1.0 (December 2026) in text form, with the official logo files in `assets/`, every value in `tokens.css`, a contrast checker, `contrast-check.mjs` (in this skill's base directory, run as `node <skill-dir>/contrast-check.mjs`), that proves each pairing instead of eyeballing it, and a brand lint, `brand-lint.mjs` (run as `node <skill-dir>/brand-lint.mjs <file or dir>`), that scans CSS and HTML for the mechanical rules. The hard rules below are the summary. The topic files hold the detail and the reasons.

The guidelines cover the logotype, typography, colour, frames and illustrations, web pages and slides. They do not cover app screens. Where a sample mock-up in the guidelines differs from the written rule, the written rule wins. Values the text does not give are marked *derived*; values kept from the earlier design manual v2 are marked *carried over*. Both are listed in `open-points.md` and are never presented as brand.

## Hard rules

1. Black and white: `surface` page, `ink` (digital black `#1D1D1B`) for titles, body text, lines and strokes, `text-muted` (`grey-4`) or `grey-3` for introductions, metadata and breadcrumbs. Lighter greys are for dividers and grounds only. Neutrals make the layers; reach for a grey before a colour.
2. Colour in small amounts. The secondary palette (blue, green, yellow, red) is for illustrations and for separating data in diagrams and charts; the web samples add one callout band per page (`blue-3` or `green-7`) and image tiles. Combine steps of one colour, or one step across colours. Never paint a whole page in one colour.
3. Content on its ground (text, icons, focus rings, text over images) sits in the opposite ramp half (steps 0-4 vs 5-9) and passes WCAG: 4.5:1 small text, 3:1 large text (24px or more at 375px: only `display-*` and `heading-*` tokens), 3:1 focus. Lines that identify a control need 3:1 against the adjacent colour (`--ui`).
4. Surface on surface needs an `ink` border or a 2-step difference. Only exception: a borderless step-8 card (`surface-subtle` or a hue's step 8) on white with at least `space-32` to every neighbouring surface.
5. On light grounds, no text lighter than `text-muted` (grey-4). grey-5 is never text. Never ink on `blue-3` or darker hue steps; use white or light neutrals there.
6. Always run `node <skill-dir>/contrast-check.mjs <fg> <bg> [--size <token>] [--ui|--focus]` for any pairing not already in `colour-and-contrast.md`, and pass the type token, not a px size.
7. Colour is never the only carrier of meaning: states, links and chart categories also get text, shape, pattern or position.
8. Two typefaces: Geist and Platypi Italic. Geist Medium (500) for large titles of 40px and above, Geist Semibold (600) for small titles of 24px and below, Geist Regular (400) for body text. Never 700 or bolder. Platypi Italic only for short accents: a short line next to a title, the first words of a sentence, a byline, labels in diagrams; never body text.
9. Line height: large titles 107–121%, text of 24px and below 130–150%, rounded to a multiple of 4. Use the `--text-*` tokens only; tracking 0; sentence case.
10. In running text the name is "Auda". The logotype and icon are the official SVGs in `assets/` only, as `<img>`: the black wordmark is the primary logo; the icon (the A alone) only where space is very limited (favicon, app tile) or the wordmark is already in the design. White files on dark grounds. Clear space x/2 around the wordmark and y/2 around the icon (`corporate-id.md`). Never set "AUDA" or the A in a typeface, redraw, stretch or recolour a mark.
11. Frames and open lines follow the construction on guidelines p. 25 (`corporate-id.md`): outer line 5px, inner line 3px (60%), dots 125% of their line's stroke, outer dots 16px apart and inner 9.6px, lines 15px apart, all scaled together. One opening per line, on different sides, always: never a fully closed frame or divider, even though some sample pages draw one; the line continues as dots; ends facing the dots are rounded, all others straight. A frame is an accent (hero, cover, illustration), not a border for every block. `ink` on white, or white on dark.
12. Radius 0 on rectangles. Round shapes are the dots, the rounded line ends, and circles in illustrations, diagrams, badges and swatches. Never `border-style: dotted`; dots are radial-gradient or SVG circles at the documented size and pitch.
13. Only `--space-*` tokens for margin, padding and gap; no raw px or rem (15px becomes `space-16`). Components set no outer margin.
14. No visible colour gradients; CSS gradient functions only as the dot and solid-fill technique in `corporate-id.md`. Light is the default and there is no dark theme (no dark token set); a dark solid section ground is fine. No beige or cream grounds.
15. Derived and carried-over values are flagged where you use them, never presented as brand.
16. Before calling Auda CSS or HTML done, run `node <skill-dir>/brand-lint.mjs <file or dir>` and fix every error. It checks weights, typefaces, tracking, radius, dotted borders, raw spacing and type, raw hex, gradients, disabled opacity, uppercase and Google Fonts links. It does not check contrast (rule 6) or layout.
17. App and data views (dashboards, charts, tables, KPI summaries, filters, loading states) follow `data-ui.md`. The guidelines do not cover them, so that file is a proposal: at most one grey block per view, chart fills in greyscale or secondary-palette steps with a second cue, count and share in separate columns, no striping, no spinner. When restyling an existing screen, keep its content, names and values; change only the look.

Token names (from `tokens.css`, use them even if you cannot open it): colours `--<ramp>-<0-9>` for grey, blue, green, yellow, red, plus `--ink`, `--text-body` (same as ink), `--text-muted`, `--surface`, `--surface-subtle`. Space `--space-4`, `-8`, `-12`, `-16`, `-20`, `-24`, `-32`, `-40`, `-52`, `-72`. Type pairs `--text-<name>-size` and `--text-<name>-lh` for `display-96`, `display-88`, `heading-72`, `heading-60`, `heading-56`, `heading-48`, `heading-40` (Medium), `title-24`, `title-20`, `title-18` (Semibold), `body-32`, `body-24`, `body-20`, `body-18` (Regular), `accent-24`, `accent-20` (Platypi Italic, 24px and below). Weights `--weight-title-large`, `--weight-title-small`, `--weight-body`, `--weight-accent`. Faces `--font-sans`, `--font-accent`. Frame values `--frame-outer-stroke`, `--frame-inner-stroke`, `--frame-outer-dot`, `--frame-inner-dot`, `--frame-outer-pitch`, `--frame-inner-pitch`, `--frame-line-distance`, `--line-cap`. Card padding is `--space-32`, group to group `--space-32`, title to text `--space-24` (*derived*).

## When to read

- `tokens.css`: every colour, space, type, weight and frame value. Copy it into the project; never retype hex or px.
- `colour-and-contrast.md`: the colour rules, ramps, the three contrast tiers, the step-8 card exception, checker commands, reference pairs.
- `typography.md`: faces and weights, how to load them (self-hosted, no Google Fonts link), the type token table, fluid scaling, which tokens count as large text.
- `corporate-id.md`: frames and open lines (the construction on p. 25 and its CSS), dotted underlines, the logo and icon files, clear space, which file on which ground, shape.
- `data-ui.md`: app and data views — chart fills, chart key, number tables, summary figures, loading and progress, filters, checkbox and radio, density, pinned blocks.
- `spacing-and-layout.md`: the spacing scale, relation mapping (card padding, title to text, group to group), columns.
- `images.md`: what the guidelines' imagery shows, tiles, text over images, optional greyscale.
- `diagrams.md`: illustrations and diagrams — lines, nodes, labels, colour by role, layered architecture diagrams.
- `states.md`: links, focus ring, hover, active, selected, disabled, error and success without colour.
- `open-points.md`: what the guidelines do not cover, their own open points, what changed from the earlier manual, and every derived or carried-over value. Read it before calling any value final.

## Relationship to other frontend skills

- `vmlpowers-frontend:writing-frontend-code` still governs code conventions (TypeScript, state, forms, the four view states). Where it conflicts with this skill on a visual matter, this skill wins for Auda. The conflicts that come up, and the Auda answer:

  | Convention | Auda answer |
  |---|---|
  | Spinner inside the button for a 1–2 s action | Three ink dots pulsing inside the disabled button (`data-ui.md`) |
  | Skeleton loader | Plain blocks two ramp steps off their ground, opacity pulse only; no shimmer gradient |
  | Striped table rows | None; rows separate by space or a `grey-5` hairline |
  | Snackbar or alert colours | Text, icon and border, never colour alone (`states.md`) |
- `vmlpowers-frontend:designing-frontend-ui` gate: for Auda, Route A's "Do you have a design manual?" is answered by this skill. Skip manual generation and reference-shot capture until the site exists.
- `frontend-design:frontend-design` (or a repo's own frontend-design skill) aesthetic exploration is not used for Auda. The aesthetic is fixed by the guidelines. If the user asks for that skill anyway, take only its users, use cases and principles (for example from a project's design-context file, .impeccable.md) and keep every visual choice from this skill; its fonts, palette and "bold direction" never apply.

## Red flags

Seen in baseline runs or predicted, without this skill. Each one means stop and apply the rule.

| Thought or code | Reality |
|---|---|
| "No repo, so I'll guess the tokens" (`--space-4, 16px`, `--radius-md`) | The tokens exist: `tokens.css`. Use their names |
| `padding: 15px` "because you asked" | Not a step. Use `space-16` and say why |
| Two grey cards with `gap: 16px` and no border | 1-step surfaces need `space-32` between them or an `ink` border |
| `border: 1px solid transparent` as the card edge | Not an edge. Use the `space-32` gap or a real `ink` border |
| A grey caption in "some light grey" on the grey card | `text-muted` on `surface-subtle` is 5.0:1; nothing lighter. Run the checker |
| Running text in a dark grey to "soften" it | Titles and body text are `ink`. Only introductions, metadata and breadcrumbs are mid-grey |
| Hero photo with a black `linear-gradient` scrim under the text | No gradient. Put the title under the image, or use a solid panel or flat scrim, and check the sampled tone (`images.md`) |
| `font-weight: 700` or `bold`, `letter-spacing: -0.02em` on titles or buttons | Medium for large titles, Semibold for small titles, Regular for text; tracking 0, size tokens only |
| Everything in Regular 400 "because Auda has one weight" | That was the earlier manual. Titles are Medium (40px and above) or Semibold (24px and below) |
| Fraunces, Geist Mono or a third face for labels, code or numbers | Two typefaces. Labels in diagrams are Platypi Italic; numbers are Geist with tabular digits |
| "The sample page in the PDF does it differently" | The written rule wins over a mock-up. Follow the text; note the difference in `open-points.md` only if the text is silent |
| A paragraph, a long quote or a table set in Platypi Italic | Short accents only: a line next to a title, the first words of a sentence, a byline, a label |
| `border-radius: 8px` or `.5rem` on a card or button | Radius 0. 8px exists only on container nodes of layered diagrams |
| `clamp(2.25rem, ...)` or raw rem sizes | Use `--text-*` and `--space-*` tokens; they are already fluid |
| `opacity: 0.5` for disabled | Dashed border plus a readable `text-muted` label (`states.md`) |
| "The design gate route question comes first, so I'll write nothing auda-specific" | The gate's manual step is answered by this skill. Apply these rules in whatever you write |
| Inventing `--text-body-16`, `--text-heading-32`, `--text-display-1` | Not tokens. Use the names in the token list above; there is no title between 24 and 40px |
| A placeholder box or `<span>AUDA</span>` in Geist where the logo goes | The official files are in `assets/`. Copy them and use `<img>` |
| A white serif "A" typed on the black disc of a diagram | Use `assets/auda-icon-white.svg`. Never set the A in a face |
| "auda" or "AUDA" in a sentence | In running text the name is "Auda" |
| The icon as the header logo "because it is compact" | The wordmark is the primary logo. The icon is for very small spaces, or where the wordmark is already in the design |
| Text or a button touching the wordmark | Clear space: x/2 on all sides (`corporate-id.md`) |
| Black wordmark on a `blue-3` banner or a `blue-1` tile | Black only on white and steps 6–9. On `blue-1` use the white file; on `blue-3` no logo |
| Inlining both SVGs, or `fill: currentColor` on the mark | The files share ids and classes, and recolouring is banned. Pick the black or white file as `<img>` |
| "The folder is called auda, so this portal task is Auda" | Fire only when the request is about Auda. Other apps never get Auda rules |
| "It passes 3:1 at 24px" for `body-24` | `body-24` renders 18px on phones: small text. Pass `--size body-24` |
| KPI summary as three grey `surface-subtle` cards, filters in a grey side panel | Reads heavy. One grey block per view at most; figures hang from an `ink` line, filters become rows of label and dotted-underlined value (`data-ui.md`) |
| Red / green / amber bar segments picked by eye, or a colour copied from a sample chart that is not in the palette | Greyscale (`ink`, `grey-5`, ink dots), or palette steps by the rule of thumb: one colour, or one step across colours, plus a second cue (`data-ui.md`) |
| A blue page ground, or `blue-2` next to `red-6` | Never a whole page in one colour; combine one colour's steps or one step across colours |
| A frame around every card, or a dotted line as a generic border | The frame is an accent for a hero, cover or illustration. One opening per line, built to the p. 25 construction (`corporate-id.md`) |
| Frame dots the same width as the line, or square line ends at the opening | Dots are 125% of their line; the two ends facing the dots are rounded |
| Inner frame line half the outer one, 20px apart | Inner is 60% (3px to 5px) and the centres are 15px apart; scale all values together |
| New sections, labels, groups or helper controls added while restyling an existing screen | Restyle only what the screen has. Keep its names, values and content |
| `<td>4,583 <span>96.2%</span></td>` right-aligned as one unit | The pair drifts row to row. Count and share in separate right-aligned columns, tabular digits, one fixed decimal |
| `tr:nth-child(odd) { background: var(--grey-8) }` | One-step fill between rows breaks tier 3. No striping |
| `border-radius: 50%` spinner or a shimmer `linear-gradient` skeleton | No spinner and no moving gradient. Ink progress dots; two-step skeleton blocks |
| `text-muted` meta line on a `green-7` fill | 4.48:1, fails. Use `ink` there (`colour-and-contrast.md`, checked pairs) |
| `<link href="https://fonts.googleapis.com/…">` | Sends visitor IPs outside the EU. Self-host the faces (`typography.md`) |
| A sticky chart key that wraps to three lines on phones | Hides focused rows. Unpin it below the breakpoint (`states.md`) |
| The key repeats each series' date and count from the summary above | Every value once per view. The key maps marks to names only |
