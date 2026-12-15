# Data UI

Rules first. Token names are in `tokens.css`. The checker is `contrast-check.mjs`. The guidelines 1.0 cover the logotype, type, colour, frames, web pages and slides; apart from one sample graph (pp. 49–50) they have no app screens, forms, filters, tables or states. Everything here is *derived* from their rules, for dashboards, charts, tables, filters and their states, and is a proposal until a designer rules on it. `open-points.md` lists each value.

## Hard rules

1. Fewer surfaces, more lines. A data view has at most one grey block (`surface-subtle`). Summaries, figures and side controls hang from an `ink` line instead of sitting in a grey card.
2. Chart marks are either the greyscale set or steps of the secondary palette chosen by the guidelines' rule of thumb (one colour, or one step across colours). Colour is never the only cue. Every chart colour is a palette step.
3. Numbers in a table sit in their own right-aligned column, with tabular digits and a fixed number of decimals. A count and its share are two columns, never one cell.
4. No striped rows. The guidelines' table has none, and a one-step fill between rows breaks the surface tier (`colour-and-contrast.md`, tier 3). Rows are separated by a grey hairline or by space.
5. No circular spinner and no shimmer gradient. Progress is a run of ink dots; skeletons are plain blocks two ramp steps off their ground.
6. Body text never drops below 16px, so a data view is taller than a compact component-library version. Keep it scannable by grouping and disclosure, not by smaller type.
7. Anything pinned while scrolling must fit on one line at the viewport where it is pinned. If it wraps on phones, unpin it there.

## Chart marks

The guidelines show one graph twice: once with a colour series (p. 49) and once in greyscale (p. 50). Both are valid. Bars are square-ended and solid, gridlines are dotted grey, group labels are Platypi Italic, values sit at the bar ends in Geist Regular.

### Greyscale set (default)

| Mark | Fill | Check |
|---|---|---|
| First series or category | `--ink`, solid | — |
| Second | `--grey-5`, solid | `node contrast-check.mjs grey-5 surface --ui` 3.89:1 PASS; `grey-5 ink --ui` 4.32:1 PASS |
| Third | ink dots on `--surface` inside a 1px `--ink` outline | Dots are the corporate-ID technique; the outline carries the edge |

### Colour set

The secondary palette is reserved for exactly this: separating data. Follow the guidelines' rule of thumb.

| Choice | Rule |
|---|---|
| Steps | One colour in several steps (for example `blue-2`, `blue-4`, `blue-6`), or one step across colours (for example `green-4`, `red-4`, `blue-4`, `yellow-4`) |
| Contrast with the ground | Each mark needs 3:1 against white: steps 1–4 pass, step 5 and lighter need an `--ink` outline |
| One step across colours | The marks have the same lightness (`green-4` on `red-4` is 1.00:1), so hue is the only difference. Add a second cue: a direct label on or beside each mark, a fixed order, or a texture on one category |
| Meaning | Green and red may stand for correct and incorrect only together with that second cue |
| Black | `--ink` may join a colour set as the main series, as on p. 49 |
| Amount | Colour stays inside the chart. Titles, axes, labels and the key text stay `ink` and `text-muted` |

Example for three outcomes: correct `--green-4`, incorrect `--red-4`, missing as ink dots, each named in the key and with its value in the table beside the bar. This example is this skill's proposal, not a designer's ruling (`open-points.md`).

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
.fill-good { background: var(--green-4); }   /* colour set; needs a second cue */
.fill-bad  { background: var(--red-4); }
```

## Chart key

The key maps marks to names: series as `[A] name [B] name` (an `ink` square with a white Semibold letter), categories as `■ Correct ■ Incorrect ▦ Missing`, items in `ink`. Add group labels in `text-muted` only if the product already has them. When there are two groups, lay them out so both rows start in one column. Do not repeat data the summary already shows (dates, counts); show a date only when two series share a name.

## Number tables

The guidelines show one table, the programme on the roll-up (p. 53 and the delivered frames sheet): a header row in `ink`, body rows in mid-grey (`#686867`, `text-muted`), every row including the header closed by a thin grey hairline, text left-aligned, no fills and no stripes. The rules below extend that to numbers (*derived*).

| Part | Rule |
|---|---|
| Columns | Count and share in separate cells, both `text-align: end`; the group header spans both (`<th scope="colgroup" colspan="2">`) |
| Digits | `font-variant-numeric: tabular-nums` on the table |
| Decimals | Shares always one decimal (`2.0%`, `99.0%`), so widths match row to row |
| Colour and weight | Header `--ink`; counts `--ink`, shares and secondary values `--text-muted`; all Geist Regular. A row label may be Semibold (`title-18`) when it is the row's title |
| Separation | A 1px grey hairline under the header and under each row (`--grey-5` where the line must be seen as a boundary, `--grey-6` as plain decoration); `--space-8` padding; never fills |
| Labels | Each label and swatch once, in the column header, never per row |
| Alignment | An expanded breakdown uses the same columns as the row it opens from, and ends where that row's data area ends |
| Phones | When the pairs do not fit, show the shares and keep the counts for screen readers (visually hidden cells) |

Sorting and striping from generic table conventions: striping never (rule 4); sorting only when the table has more rows than fit in one view.

## Summary figures

A row of per-series figures (KPIs) is open columns, not grey cards. Each column hangs from an `--ink` line (`--frame-inner-stroke`, or 1px in a dense view) and holds three lines: the series name in Semibold (`title-24`) with its date in `text-muted` or Platypi Italic, the figure in a large-title token (`heading-48` or `heading-56`, Medium) with its unit beside it in `ink`, and one `text-muted` line of supporting values. The same treatment fits every per-series block on the page (law of similarity).

An open line (`corporate-id.md`) may sit once above the whole row. It is an accent: one per view, not one per column.

## Loading and progress

| Need | Auda answer |
|---|---|
| Data loading (several seconds) | Skeleton blocks in the success layout: `--grey-7` on white, `--grey-6` on `surface-subtle` (two steps off). Optional opacity pulse, off for `prefers-reduced-motion` |
| Action pending (1–2 seconds) | Disable the button (dashed `--grey-5` border, `text-muted` label, `states.md`) and show three ink dots (`--frame-outer-dot`) pulsing in turn inside it, before the label |

Animate opacity only. No `border-radius: 50%` spinner and no moving gradient.

## Filters

The guidelines have nothing on filters, forms or inputs. Both layouts below are built only from elements the guidelines do show: lines, mid-grey labels, the dotted underline and Platypi Italic. They are proposals until a designer rules on them (`open-points.md`).

### Rows (default)

One row per filter: the label on the left in `text-muted`, the value on the right as a control. Use the filter names and values the product already has; do not rename them.

| Part | Rule |
|---|---|
| Layout | A two-column grid (label, value), `body-18`; rows `--space-12` apart. A `<dl>` or a list of labelled buttons |
| Label | `text-muted`, Geist Regular |
| Value control | A button or `<details>`/`<summary>` in `--ink` with the dotted underline (`corporate-id.md`) and a chevron; solid line while open |
| Several values | Listed in the row, separated by a middle dot; each list is one control |
| Empty value | "Any" in Platypi Italic |
| Hint | One `text-muted` line under the row it belongs to ("Compare up to 3 runs.") |
| Edges | The block hangs from an `--ink` line or sits on the page; no grey ground |

### Sentence (for four values or fewer)

One sentence that states the whole selection, with each value as a control:

> *Comparing* [3 runs ⌄] on [9 fields ⌄] of [any document type ⌄] from suppliers in [DK, FI, NO, SE ⌄]

| Part | Rule |
|---|---|
| Sentence | `body-24` in `ink`; the opening word may be Platypi Italic ("the first words of a sentence") |
| Value text | A short summary ("9 fields"); the full value goes in the accessible name ("Target outputs: Document Date, …") |
| Spacing | Wrapped lines `--space-12` apart and the next block `--space-16` below, so text clears the dotted underlines |

### Both layouts

| Part | Rule |
|---|---|
| Menu | Opens below the control's row or the whole sentence, anchored to it, so it never runs off a phone screen. `--ink` border on `--surface`, grouped options in `<fieldset>` + `<legend>`, hint linked with `aria-describedby`, Escape closes |
| Chart | Takes the full width below the filters. A side panel is a last resort; then it hangs from a line, without a grey ground |

## Controls

| Control | Rule |
|---|---|
| Checkbox | 20px square, 1px `--ink` border; checked fills `--ink` with a white tick |
| Radio | Same square (controls stay square-cornered; circles belong to illustrations and dots); checked fills an inner `--ink` square inside a 4px `--surface` ring. Keep radios and checkboxes in separate groups so the two squares are not confused |
| Disabled option | Dashed `--grey-5` border, `text-muted` label, linked hint saying why |
| Button | Square, 1px `--ink` border on `--surface`; hover 2px; when hover and focus apply together keep both shadows (`states.md` rule 5) |

## Density

The 16px minimum makes tables and charts tall. Keep a view scannable with:

- headed groups of at most about seven rows, when the data has groups (Platypi Italic group label, `--ink` line under it); never invent groups the product does not have;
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
