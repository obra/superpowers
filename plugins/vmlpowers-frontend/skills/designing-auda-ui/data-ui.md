# Data UI

Rules first. Token names are in `tokens.css`. The checker is `contrast-check.mjs`. The manual is written for slides, articles and diagrams; it has no app screens. Everything here is *derived* from its rules for dashboards, charts, tables, filters and their states. `open-points.md` lists each value.

## Hard rules

1. Fewer surfaces, more rules. A data view has at most one grey block (`surface-subtle`). Summaries, figures and side controls hang from an `ink` rule instead of sitting in a grey card.
2. Chart marks are monochrome ramp steps with a texture for the third category, never three hues. New charts do not use the off-ramp `chart-*` tokens.
3. Numbers in a table sit in their own right-aligned column, with tabular digits and a fixed number of decimals. A count and its share are two columns, never one cell.
4. No striped rows. A one-step fill between rows breaks the surface tier (`colour-and-contrast.md`, tier 3). Rows are separated by space or a `grey-5` hairline.
5. No circular spinner and no shimmer gradient. Progress is a run of ink dots; skeletons are plain blocks two ramp steps off their ground.
6. Body text never drops below 16px, so a data view is taller than its MUI version. Keep it scannable by grouping and disclosure, not by smaller type.
7. Anything pinned while scrolling must fit on one line at the viewport where it is pinned. If it wraps on phones, unpin it there.

## Chart marks for three outcomes

| Mark | Fill | Check |
|---|---|---|
| First category (e.g. correct) | `--ink`, solid | — |
| Second category (e.g. incorrect) | `--grey-5`, solid | `node contrast-check.mjs grey-5 surface --ui` 3.89:1 PASS; `grey-5 ink --ui` 4.32:1 PASS |
| Third category (e.g. missing) | ink dots on `--surface` inside a 1px `--ink` outline | Dots are the corporate-ID technique; the outline carries the edge |

Separate adjacent segments with a 1px `--surface` gap. Gridlines on the track are `--grey-6` decoration (exempt from 3:1). The legend uses the same fills as 16px square swatches.

```css
.fill-a { background: var(--ink); }
.fill-b { background: var(--grey-5); }
.fill-c {
  background:
    radial-gradient(circle at 50% 50%,
      var(--ink) calc(var(--rule-nav-dot) / 2 - 0.5px),
      transparent calc(var(--rule-nav-dot) / 2 + 0.5px))
    0 0 / 4px 4px repeat,                  /* derived: 4px pitch */
    var(--surface);
  box-shadow: inset 0 0 0 1px var(--ink);
}
```

## Chart key

Two labelled groups, the label in `text-muted`, items in `ink`: `Runs [A] name [B] name` and `Outcomes ■ Correct ■ Incorrect ▦ Missing`. Lay it out as a two-column grid (label | items) so both rows start in one column. Do not repeat data the summary already shows (dates, counts); show a date only when two series share a name.

## Number tables

| Part | Rule |
|---|---|
| Columns | Count and share in separate cells, both `text-align: end`; the group header spans both (`<th scope="colgroup" colspan="2">`) |
| Digits | `font-variant-numeric: tabular-nums` on the table |
| Decimals | Shares always one decimal (`2.0%`, `99.0%`), so widths match row to row |
| Colour | Counts `--ink`, shares `--text-muted`, headers `--text-muted` |
| Separation | Header row gets a 1px `--grey-5` line; rows separate by `--space-8` padding, not fills |
| Labels | Each label and swatch once, in the column header, never per row |
| Alignment | An expanded breakdown uses the same columns as the row it opens from, and ends where that row's data area ends |
| Phones | When the pairs do not fit, show the shares and keep the counts for screen readers (visually hidden cells) |

Sorting and striping from generic table conventions: striping never (rule 4); sorting only when the table has more rows than fit in one view.

## Summary figures

A row of per-series figures (KPIs) is open columns, not grey cards. Each column hangs from a `--rule-thin` `--ink` line and holds three lines: series and date, the figure in `heading-48` with its unit beside it in `text-body`, and one `text-muted` line of supporting values. The same treatment fits every per-series block on the page (law of similarity).

The hero rule may be split across such a row: the heavy row spans the summary and the columns' top lines are the thin row. `corporate-id.md`, "Rule with content", has the geometry.

## Loading and progress

| Need | auda answer |
|---|---|
| Data loading (several seconds) | Skeleton blocks in the success layout: `--grey-7` on white, `--grey-6` on `surface-subtle` (two steps off). Optional opacity pulse, off for `prefers-reduced-motion` |
| Action pending (1–2 seconds) | Disable the button (dashed `--grey-5` border, `text-muted` label, `states.md`) and show three `--rule-dot-thin` ink dots pulsing in turn inside it, before the label |

Animate opacity only. No `border-radius: 50%` spinner and no moving gradient.

## Filters

Prefer one sentence that states the whole selection, with each value as a control, over a side panel of form fields:

> *Comparing* [3 runs ⌄] on [9 fields ⌄] of [any document type ⌄] from suppliers in [DK, FI, NO, SE ⌄]

| Part | Rule |
|---|---|
| Sentence | `body-24` in `text-body`; the opening word may be the accent face (eyebrow role) |
| Value control | `<details>`/`<summary>` or a button, `--ink`, the nav dotted underline (`corporate-id.md`) plus a chevron; solid line while open (*derived*: the manual gives the dotted underline only to nav and "View all" links) |
| Value text | A short summary ("9 fields"); the full value goes in the accessible name ("Target outputs: Document Date, …") |
| Menu | Opens below the whole sentence, anchored to it, so it never runs off a phone screen. `--ink` border on `--surface`, grouped options in `<fieldset>` + `<legend>`, hint linked with `aria-describedby`, Escape closes |
| Spacing | Wrapped lines `--space-12` apart and the next block `--space-16` below, so text clears the dotted underlines |

The chart then takes the full width. Keep a side panel only when the filters are too many for a sentence; then it hangs from a rule, without a grey ground.

## Controls

| Control | Rule |
|---|---|
| Checkbox | 20px square, 1px `--ink` border; checked fills `--ink` with a white tick |
| Radio | Same square (circles are reserved, rule 10 of `SKILL.md`); checked fills an inner `--ink` square inside a 4px `--surface` ring. Keep radios and checkboxes in separate groups so the two squares are not confused |
| Disabled option | Dashed `--grey-5` border, `text-muted` label, linked hint saying why |
| Button | Square, 1px `--ink` border on `--surface`; hover 2px; when hover and focus apply together keep both shadows (`states.md` rule 5) |

## Density

The 16px minimum and weight 400 make tables and charts tall. Keep a view scannable with:

- headed groups of at most about seven rows (accent-face group label, `--ink` line under it);
- detail in expandable rows rather than more columns;
- no repeated values (dates and counts once per view);
- `ch`-based widths for numeric columns.

## Sources

| Source | Used for |
|---|---|
| WCAG 2.2 SC 1.4.1 Use of Color, https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html | Texture for the third category |
| WCAG 2.2 SC 1.4.11 Non-text Contrast, https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html | 3:1 for chart marks against each other and the ground |
| WCAG 2.2 SC 2.4.11 Focus Not Obscured (Minimum), https://www.w3.org/WAI/WCAG22/Understanding/focus-not-obscured-minimum.html | Rule 7, pinned elements |
| WAI tables tutorial, multi-level headers, https://www.w3.org/WAI/tutorials/tables/multi-level/ | `scope="colgroup"` headers over count and share |
