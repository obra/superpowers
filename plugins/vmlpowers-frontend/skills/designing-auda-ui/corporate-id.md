# Corporate ID

Rules first. Token names are in `tokens.css`. Sources are manual v2 (9 December 2026) pages 8–13 and 17–18. Values marked *derived* are not in the manual; `open-points.md` lists them.

## Hard rules

1. Draw rules, dotted borders and the frame in CSS, never as images.
2. Every rule, dot and frame line is `--ink`. The logotype is the black file on light grounds (`--ink`), the white file on the listed dark grounds.
3. Dots are round and sit on the line's centreline. The first and last dot of a run are centred exactly on the line ends.
4. Never `border-style: dotted`. The browser draws square dashes at the wrong pitch. Use radial-gradient dots.
5. The logotype and icon are the official SVGs in `assets/` only. Pick the black or white file by the ground. Never set "auda" or the A in a typeface, never redraw, stretch or recolour a mark.
6. Corners are square (`--radius: 0`). Circles (`border-radius: 50%`) only for point-like diagram nodes, bank-logo nodes and colour swatches. Diagram container nodes use 8px, see `diagrams.md`.

## The dot-broken rule

A rule is two lines: a heavy line of thickness T and a thin line of T/2. Each line is cut by one run of round dots. T is 0.66% of the rule width (8px on a 1172px rule). Keep T proportional to the width.

### Geometry

| | Hero (slides 16, 23) | Article (slides 21, 22) |
|---|---|---|
| Width | 1172px column | 602px column |
| Order | heavy on top, thin below | thin on top, heavy below |
| Heavy line T | `--rule-heavy` 8px | `--rule-heavy-article` 3.94px |
| Thin line T/2 | `--rule-thin` 4px | `--rule-thin-article` 1.97px, plain (no dots) |
| Heavy dot diameter | T (8px) | T (3.94px) |
| Thin dot diameter | 0.625T = 1.25× the thin line, `--rule-dot-thin` 5px | none |
| Dot pitch | 2T, `--rule-pitch` 16px, on both lines | 5.33T, `--rule-pitch-article` 21px |
| Dots per run, both ends included | heavy 11, thin 14 | 19, or 8 for the short variant |
| Line centres apart | 2.46T, `--rule-offset` 19.7px | 2.67T, `--rule-offset-article` 10.5px |
| Break position | heavy 11–24%, thin 71–90% of the width | the run ends in a 16px stub of heavy line at the right |

Notes:
- Article break: the manual's table says "heavy near the left". The page-8 render shows the heavy line running long from the left, then the dots, then the 16px stub. The CSS follows the render.
- Hero heavy break: 11 dots at 16px pitch span 160px centre to centre, which is 13.65% of 1172px. The manual's range 11–24% is 13% wide, so the run cannot fit inside it exactly. The default starts at 11% and ends at 24.65% (*derived*).

### Do and do not

| Do | Do not |
|---|---|
| Keep the rule colour `--ink` | Leave a gap between a line end and its first dot |
| Keep both runs of dots (hero) | Round the line ends |
| Keep T proportional to the width | Give thin-line dots the size of the line (they are 1.25× it) |
| | Draw the dots as dashes |

### Markup (manual, page 9)

```html
<div class="rule">
  <div class="row heavy"><i class="seg"></i><i class="dots"></i><i class="seg"></i></div>
  <div class="row thin"><i class="seg"></i><i class="dots"></i><i class="seg"></i></div>
</div>
<!-- article variant: class="rule sparse" (add "short" for 8 dots) -->
```

The rule is decoration. Add `aria-hidden="true"` to the `.rule` element (*derived*).

### CSS (*derived*)

The manual has only the markup. This CSS is written from the geometry table above. The user confirmed no original CSS exists yet. Replace this block if the designer's CSS turns up.

```css
/* derived: written from the manual's rule geometry (pp. 8, 17-18). Replace with the designer's CSS if it turns up. */
.rule {
  container-type: inline-size;       /* cqi below = % of the rule's own width */
  display: flex;
  flex-direction: column;
  inline-size: 100%;
  max-inline-size: 1172px;           /* hero column */
  /* Each value is the token at the reference width, scaled down with the rule below it.
     The cqi factor is token / 1172 x 100 (derived). */
  --t:   min(var(--rule-heavy), 0.6826cqi);      /* T */
  --t2:  min(var(--rule-thin), 0.3413cqi);       /* T/2 */
  --dt:  min(var(--rule-dot-thin), 0.4266cqi);   /* thin-line dot, 0.625T */
  --p:   min(var(--rule-pitch), 1.3652cqi);      /* pitch, 2T */
  --gap: min(var(--rule-offset), 1.6809cqi);     /* line centres, 2.46T */
}
.rule > .row { display: flex; align-items: center; block-size: var(--t); }
.rule > .row + .row { margin-block-start: calc(var(--gap) - var(--t)); }

.rule .seg { display: block; block-size: var(--line); background: var(--ink); min-inline-size: 0; }
.rule .seg:first-child { flex: 0 0 var(--start); }   /* ends on the first dot centre */
.rule .seg:last-child  { flex: 1 1 0; }              /* starts on the last dot centre */

.rule .dots {
  display: block;
  flex: 0 0 auto;
  inline-size: calc((var(--n) - 1) * var(--p) + var(--d));
  block-size: var(--d);
  margin-inline: calc(var(--d) / -2);
  background:
    radial-gradient(circle at calc(var(--d) / 2) 50%,
      var(--ink) calc(var(--d) / 2 - 0.5px),
      transparent calc(var(--d) / 2 + 0.5px))
    0 0 / var(--p) 100% repeat-x;
}

/* Hero. Break positions are derived, inside the manual's ranges (see Geometry notes). */
.rule .heavy { --line: var(--t);  --d: var(--t);  --n: 11; --start: 11%; }
.rule .thin  { --line: var(--t2); --d: var(--dt); --n: 14; --start: 72%; }

/* Article: thin plain line on top, heavy line with dots and a 16px stub below. */
.rule.sparse {
  max-inline-size: 602px;            /* article column */
  /* cqi factor is token / 602 x 100 (derived) */
  --t:    min(var(--rule-heavy-article), 0.6545cqi);
  --t2:   min(var(--rule-thin-article), 0.3272cqi);
  --p:    min(var(--rule-pitch-article), 3.4884cqi);
  --gap:  min(var(--rule-offset-article), 1.7442cqi);
  --stub: min(16px, 2.6578cqi);      /* 16px stub from the manual */
}
.rule.sparse > .thin  { order: 1; margin-block-start: 0; }
.rule.sparse > .heavy { order: 2; margin-block-start: calc(var(--gap) - var(--t)); }
.rule.sparse .heavy {
  --n: 19;
  --start: calc(100% - (var(--n) - 1) * var(--p) - var(--stub));
}
.rule.sparse.short .heavy { --n: 8; }
.rule.sparse .thin .seg:first-child { flex: 1 1 0; }
.rule.sparse .thin .dots,
.rule.sparse .thin .seg:last-child { display: none; }
```

How the end dots land on the line ends:

| Step | Effect |
|---|---|
| `.dots` width is `(n−1)×pitch + d` | Room for n dots, from the first dot's left edge to the last dot's right edge |
| Gradient circle at `d/2` inside each pitch-wide tile, tiles from x = 0 | Dot centres at `d/2 + k×pitch`, k = 0 … n−1. The last centre is at width − d/2. Tile n starts past the box, so exactly n dots paint |
| `margin-inline: −d/2` | The box takes `(n−1)×pitch` in the row, so the first segment ends on the first centre and the second segment starts on the last centre |
| Rows `align-items: center` | Dots sit on the line's centreline |
| Row height T, second row offset `gap − T` | Line centres are `--rule-offset` apart |

Checked numbers at the reference widths (computed and painted in a scratch page):

| Rule | Segment 1 | First dot centre | Last dot centre | Segment 2 |
|---|---|---|---|---|
| Hero heavy, 1172 | 0–128.9 | 128.9 (11.0%) | 128.9 + 10×16 = 288.9 (24.65%) | 288.9–1172 |
| Hero thin, 1172 | 0–843.8 | 843.8 (72.0%) | 843.8 + 13×16 = 1051.8 (89.75%) | 1051.8–1172 |
| Article, 602 | 0–208 | 208 | 208 + 18×21 = 586 | 586–602 (16px stub) |
| Article short, 602 | 0–439 | 439 | 439 + 7×21 = 586 | 586–602 |

Below the reference width every length scales with the rule, so the percentages and dot counts stay the same. At 343px the hero T is 2.3px and the thin line 1.2px.

## Rule with content (*derived*)

The hero rule may be split across a row of columns (summary figures, per-series blocks): the heavy row spans the whole row, and the columns' top lines together form the thin row. The manual does not cover this; every value below is *derived*.

| Part | Rule |
|---|---|
| Heavy row | Full width of the row of columns, with its run of 11 dots, directly above them |
| Thin row | Each column's top line at T/2; the gaps between columns break it |
| Thin dots | Keep the run of 14 dots (both runs stay, "Do and do not"). In a row of three put it on the last column, about 12% in; when the columns stack, move it to the first column so it stays next to the heavy row |
| Spacing | Line centres stay `--rule-offset` apart: the gap between the heavy row box and the column tops is `--gap − T` |
| Scaling | Put `container-type: inline-size` on the parent that holds both rows and compute T, T/2, dot size and pitch from it (same `cqi` factors as `.rule`), so the thin row stays half the heavy row at every width |
| Layout | Three columns or one, never 2 + 1, so no column is stranded away from the heavy row |
| States | When the columns are absent (error, empty), show the whole two-row hero rule instead |

## Dotted borders

Use radial-gradient dots at the manual's diameter and pitch. Never `border-style: dotted`.

| Use | Dot diameter | Pitch | Position |
|---|---|---|---|
| Nav links "Sign in", "Get access" | `--rule-nav-dot` 2.5px | `--rule-nav-pitch` 8.19px | about 8px below the text |
| "View all" link | `--rule-viewall-dot` 5px | `--rule-viewall-pitch` 10.47px | below the text |

Manual CSS (page 10):

```css
.dot-b{position:relative;--h:2.5px;--p:8.19px}
.dot-b::after{content:"";position:absolute;left:0;right:0;bottom:0;height:var(--h);
  background:radial-gradient(circle at calc(var(--p)/2) 50%,var(--ink)
    calc(var(--h)/2 - .5px),transparent calc(var(--h)/2 + .5px))
    0 0/var(--p) 100% repeat-x}
```

With tokens (the padding is *derived*, to place the dots about 8px below the text):

```css
.dot-b { --h: var(--rule-nav-dot); --p: var(--rule-nav-pitch); padding-block-end: var(--space-8); }
.dot-b.view-all { --h: var(--rule-viewall-dot); --p: var(--rule-viewall-pitch); }
```

Underline dots start half a pitch in from the left edge, as in the manual. Only rule and frame runs need dots on the line ends.

## The frame

| Line | Thickness | Inset from the edge | Dotted stretch |
|---|---|---|---|
| Outer | `--rule-frame-outer` 5px | `--frame-outer-inset` 52px | one stretch on the right edge, 5px dots at `--rule-pitch` |
| Inner | `--rule-frame-inner` 2.5px | `--frame-inner-inset` 72px | one stretch on the left edge, 2.5px dots at `--rule-pitch` |

- The lines are 20px apart, centre to centre. The insets are measured to the line centres (72 − 52 = 20).
- Dots start and end centred on the line ends, as in the rule.
- The manual gives no position or length for the stretches. The CSS uses 12 dots, starting 25% down the right edge and 55% down the left edge (*derived*).
- Diagrams are wrapped in the frame with the article rule on top. See `diagrams.md`.
- Below 768px wide, leave the frame out (*derived*). The fixed insets leave too little room.

```css
/* derived: written from the manual's frame geometry (pp. 10, 13, 18). */
.frame {
  position: relative;
  --ground: var(--surface);    /* set to the section ground; the break paints it */
  background: var(--ground);
  padding: calc(var(--frame-inner-inset) + var(--space-32));
}
.frame::before, .frame::after { content: ""; position: absolute; pointer-events: none; }
.frame::before {
  inset: calc(var(--frame-outer-inset) - var(--rule-frame-outer) / 2);
  border: var(--rule-frame-outer) solid var(--ink);
}
.frame::after {
  inset: calc(var(--frame-inner-inset) - var(--rule-frame-inner) / 2);
  border: var(--rule-frame-inner) solid var(--ink);
}
/* A break covers the line between its first and last dot centre with the ground, then paints the dots. */
.frame-break {
  position: absolute;
  z-index: 1;
  --n: 12;
  inline-size: var(--d);
  block-size: calc((var(--n) - 1) * var(--rule-pitch) + var(--d));
  background:
    radial-gradient(circle at 50% calc(var(--d) / 2),
      var(--ink) calc(var(--d) / 2 - 0.5px), transparent calc(var(--d) / 2 + 0.5px))
      0 0 / 100% var(--rule-pitch) repeat-y,
    linear-gradient(var(--ground), var(--ground))
      50% 50% / 100% calc(100% - var(--d)) no-repeat;
}
.frame-break.outer {
  --d: var(--rule-frame-outer);
  inset-block-start: 25%;
  inset-inline-end: calc(var(--frame-outer-inset) - var(--d) / 2);
}
.frame-break.inner {
  --d: var(--rule-frame-inner);
  inset-block-start: 55%;
  inset-inline-start: calc(var(--frame-inner-inset) - var(--d) / 2);
}
```

```html
<section class="frame">
  <i class="frame-break outer" aria-hidden="true"></i>
  <i class="frame-break inner" aria-hidden="true"></i>
  …
</section>
```

## The logotype and icon

Source: manual pp. 11–12. The official files are the Illustrator exports of 8 December 2026, copied unchanged into this skill's `assets/` folder:

| File | Mark | viewBox | Colour |
|---|---|---|---|
| `assets/auda-wordmark-black.svg` | Wordmark | 294.47 × 94.2 | `#1D1D1B` (`--ink`) |
| `assets/auda-wordmark-white.svg` | Wordmark | 294.47 × 94.2 | `#FFFFFF` |
| `assets/auda-icon-black.svg` | Icon (the A alone) | 83.82 × 92.29 | `#1D1D1B` (`--ink`) |
| `assets/auda-icon-white.svg` | Icon (the A alone) | 83.82 × 92.29 | `#FFFFFF` |

The wordmark has the U and D sharing one stem and a stencil break in the A. The icon is that A alone. Copy the files into the project (for example `public/brand/`) and never edit their paths.

### Which file on which ground

Each file is one colour and cannot change colour as an image. Pick the file by the ground it sits on:

| Ground | File |
|---|---|
| White and pastel steps: 6–9 of any ramp (`surface`, `surface-subtle`, `green-7`, `blue-8` …) | black |
| Solid dark grounds: `grey-1`, `grey-2`, `grey-3`, `blue-1`, `blue-2`, `green-1`, `green-2`, `red-1`, `red-2` | white |
| Anything else: steps 3–5 of a hue (including `blue-3` banners), `grey-0`, `grey-4`, `grey-5`, `yellow-1`, `yellow-2`, photos | no logo. Move it to a listed ground (*derived*: the manual lists only the two groups above) |

Black is never on `blue-3` or darker, white never on `blue-3` or lighter. The manual lists the dark grounds without `yellow-1`/`yellow-2` and calls the list inferred from contrast (`open-points.md`), so keep to it. Dark grounds are an option for one section, not the default (no dark token set exists).

### Sizes and uses

| Use | Mark | Size | Place |
|---|---|---|---|
| Header | wordmark | 34px high | top left of the nav row |
| Footer | wordmark | 26px high | centred at the bottom of article pages |
| Favicon, app tile | icon | as the platform needs | |
| Diagram orchestrating element | white icon on an `--ink` square | see `diagrams.md` | |

```html
<a href="/" class="logo-link">
  <img class="logo" src="/brand/auda-wordmark-black.svg" alt="auda" width="294" height="94">
</a>
<!-- footer: class="logo logo--footer" -->
<link rel="icon" href="/brand/auda-icon-black.svg" type="image/svg+xml">
```

```css
.logo         { display: block; block-size: 34px; inline-size: auto; }   /* about 106px wide */
.logo--footer { block-size: 26px; }                                       /* about 81px wide */
```

The `width` and `height` attributes only reserve the aspect ratio (3.13:1); CSS sets the height and `inline-size: auto` keeps the ratio. Use `<img>`, not inline `<svg>`: all four files share `id="Lager_2"` and class `cls-1`, so two inlined copies clash and the white fill can override the black one. Print uses the CMYK `.ai` files from the brand package, never the RGB values.

Do not:
- set the name or the A in a typeface (no `AUDA` in Geist, no serif "A" as an icon);
- stretch either mark or set both `inline-size` and `block-size` to fixed values;
- recolour a mark, make a one-colour version in a hue, or swap the file's fill with CSS;
- redraw or trace a mark in SVG or CSS;
- put the black file on `blue-3` or darker, or the white file on `blue-3` or lighter.

## Shape

| Shape | Value | Use |
|---|---|---|
| Square | `--radius: 0` | banners, cards, tiles, frames, buttons, inputs. No rounded corners anywhere |
| Circle | `border-radius: 50%` | point-like diagram nodes, bank-logo nodes, colour swatches only. White swatches get a 1px `--grey-6` outline (palette sheet) |
| Diagram container node | 8px | only inside diagrams (section 08 working decision), see `diagrams.md` |
