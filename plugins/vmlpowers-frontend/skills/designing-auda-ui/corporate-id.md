# Corporate ID

Rules first. Token names are in `tokens.css`. Source: guidelines 1.0, p. 8 (logotype) and p. 25 (frames and illustration elements), plus the delivered frame and illustration sheets. Values marked *derived* are not in the guidelines; values marked *carried over* come from the earlier manual v2. `open-points.md` lists both.

## Hard rules

1. The graphic element is the open frame: lines that turn into dots, "work that is not finished yet but is on its way". Use it as a frame or as an open line (divider). It is an accent; it does not have to be in every design, section or page.
2. Every line, dot and frame is `--ink` on a light ground, white on a dark ground. Never a colour.
3. A frame has one or two lines. With two, the outer line is heavier and the inner line lighter.
4. Each line has exactly one opening. With two lines the openings sit on different sides.
5. Where a line breaks it continues as round dots that follow the shape of the line (straight on a straight line, along the curve on a circle).
6. The two line ends that face the dots are rounded. Every other end is straight, and corners are square.
7. Keep the proportions of the construction table at every scale, and keep one scale within a context.
8. Draw lines, dots and frames in CSS or SVG, never as raster images. Never `border-style: dotted`: the browser's dots have the wrong size and pitch.
9. The logotype and icon are the official SVGs in `assets/` only. Pick the black or white file by the ground. Never set "AUDA" or the A in a typeface, never redraw, stretch or recolour a mark.
10. Corners are square (`--radius: 0`). Round shapes are the dots, the rounded line ends (`--line-cap`), and circles in illustrations, diagrams, badges and swatches.

## Frames and open lines (guidelines p. 25)

This page of the guidelines carries the whole construction. Everything below is read from it; the measured values were taken from the vector page at scale 1:1 and agree with its printed numbers.

### Construction at scale 1:1

| # on the sheet | Part | Value | Relation | Token |
|---|---|---|---|---|
| 1 | Outer stroke | 5px, rounded towards the dots | The base unit. A single line uses it too | `--frame-outer-stroke` |
| 2 | Outer dots | 6.25px diameter, "gap 16px" | 125% of the outer stroke. The 16px is centre to centre (measured) | `--frame-outer-dot`, `--frame-outer-pitch` |
| 3 | Inner stroke | 3px | 60% of the outer stroke | `--frame-inner-stroke` |
| 4 | Inner dots | 3.75px diameter, "gap 9.6px" | 125% of the inner stroke; pitch is 60% of the outer pitch | `--frame-inner-dot`, `--frame-inner-pitch` |
| 5 | Distance between the lines | 15px, centre to centre | 3 × the outer stroke. Leaves 11px of ground between the two lines | `--frame-line-distance` |
| 6 | Lines inside the frame (illustration) | 4px on the sheet | "Can vary" | `--illustration-stroke` |

How the parts depend on each other:

- Everything hangs on the outer stroke. Inner stroke and inner pitch are 60% of the outer ones; each dot is 125% of the stroke of its own line; the lines are three outer strokes apart.
- At another scale multiply every value by the same factor. Half scale: 2.5 / 1.5px strokes, 3.125 / 1.875px dots, 8 / 4.8px pitch, 7.5px distance.
- "Keep the construction consistent within a context. Size and placement change how heavy a line looks, so a small element may need thinner lines to look as heavy as a larger or airier one." So the scale is a choice per context (one page, one deck), not a function of the element's width.
- Dots are larger than their line, so a run of dots reads as heavy as the line it replaces.
- Dots sit on the line's centreline.
- The rounded line end and the first dot are about one pitch apart, centre of the rounded end to centre of the dot (measured: 15–17px on the outer line, 8.5–10.5px on the inner line). *Derived*: the sheet does not print this.
- The number of dots is free. The sheet shows 5 outer and 8 inner dots; other samples use 4 and about 17. The opening may sit anywhere along a side, but ends before the corner.
- A single line (one-line frame, round badge, one-line divider) uses the outer values.
- Closed variants: several samples come in pairs, once with the openings and once with every line closed (frames on pp. 19, 28 and 45, the divider on p. 35, the large circle on p. 30). The text asks for one opening per line, and this was confirmed: always use the version with dots, never the closed one (`open-points.md`, Rulings).

### Where to use it

| Use | From the guidelines |
|---|---|
| Frame | Around titles, covers, ads, roll-ups and illustrations |
| Open line | As a divider, for example under a title |
| Web page | It can mark the hero section, without returning in every section |
| Presentation | It can mark the cover, without returning on every page |
| Elsewhere | "Other uses are fine when they suit the layout" |
| Colour | Black on white, or white on dark grounds |

### The open line (divider)

Two lines of equal length, 15px apart centre to centre, under a title. The heavy line carries the opening; the light line is unbroken in every sample. The outer ends of both lines are straight; only the two ends that face the dots are rounded.

| What varies in the samples | Seen |
|---|---|
| Order | Light line on top, heavy line below (pp. 23, 25, 34, 38, 47). Heavy line on top, light line below (p. 20, and the banners on pp. 40–41) |
| Opening | Starts 17% in with 5 dots (p. 25); starts near the left end with 15 dots (p. 47); sits in the middle or towards the right with 17 to 29 dots (pp. 20, 23, 34) |
| Stub | The short piece of heavy line beside the opening may be very short (p. 47) |

Order, position and length are free. Keep one choice within a context. The CSS below draws the light line on top; add `class="rule heavy-first"` for the other order.

```html
<div class="rule" aria-hidden="true">
  <i class="thin"></i>
  <div class="heavy"><i class="seg"></i><i class="dots"></i><i class="seg"></i></div>
</div>
<!-- one line only: class="rule single"; heavy line on top: class="rule heavy-first" -->
```

Set `--start` (where the opening begins) and `--n` (dots) on the element. The line is decoration, so it is `aria-hidden` (*derived*).

### The frame

The outer line is the element's border; the inner line sits 15px inside it. Each opening is one extra element placed on a side.

```html
<section class="frame">
  <i class="frame-break outer left" aria-hidden="true"></i>
  <i class="frame-break inner right" aria-hidden="true"></i>
  …
</section>
<!-- one line only: class="frame single" with one outer opening -->
```

Set `--at` (how far down the side the opening begins) and `--n` (dots) on each opening. On a dark ground set `color: var(--surface)` and `--ground` to the ground colour on the frame. For an opening on the top or bottom side, swap the axes of `.frame-break` (*derived*; the CSS below covers the left and right sides). Below 768px wide, drop to a single line or leave the frame out (*derived*).

### CSS (*derived*)

The guidelines give the construction, not code. This CSS is written from the table above and was rendered and measured against the sheet: strokes 5 and 3px, lines 15px apart, dots 6.25 and 3.75px at 16 and 9.6px.

```css
/* derived: CSS written from the construction values on guidelines p. 25. */
.rule, .frame {
  --k: 1;                                                   /* one scale factor per context */
  --o: calc(var(--frame-outer-stroke) * var(--k));          /* outer stroke */
  --i: calc(var(--frame-inner-stroke) * var(--k));          /* inner stroke, 60% */
  --od: calc(var(--frame-outer-dot) * var(--k));            /* outer dot, 125% of its stroke */
  --id: calc(var(--frame-inner-dot) * var(--k));            /* inner dot, 125% of its stroke */
  --op: calc(var(--frame-outer-pitch) * var(--k));          /* outer dots, centre to centre */
  --ip: calc(var(--frame-inner-pitch) * var(--k));          /* inner dots, 60% */
  --dist: calc(var(--frame-line-distance) * var(--k));      /* line centre to line centre */
  color: var(--ink);                                        /* set to var(--surface) on a dark ground */
}

/* The open line: light line on top, heavy line with one opening below. */
.rule {
  --n: 5;                 /* dots in the opening */
  --start: 17%;           /* where the opening begins */
  display: grid;
  row-gap: calc(var(--dist) - var(--i) / 2 - var(--od) / 2);
}
.rule > .thin  { block-size: var(--i); background: currentColor; }
.rule > .heavy { display: flex; align-items: center; block-size: var(--od); }
.rule .seg { block-size: var(--o); background: currentColor; }
.rule .seg:first-child { flex: 0 0 var(--start); border-radius: 0 var(--line-cap) var(--line-cap) 0; }
.rule .seg:last-child  { flex: 1 1 0; border-radius: var(--line-cap) 0 0 var(--line-cap); }
.rule .dots {
  box-sizing: border-box;
  flex: 0 0 calc((var(--n) + 1) * var(--op) - var(--o));
  block-size: var(--od);
  padding-inline: calc(var(--op) / 2 - var(--o) / 2);
  background:
    radial-gradient(circle at 50% 50%,
      currentColor calc(var(--od) / 2 - 0.5px),
      transparent calc(var(--od) / 2 + 0.5px))
    0 0 / var(--op) 100% repeat-x content-box;
}
.rule.single > .thin { display: none; }    /* a single line uses the outer values */
.rule.heavy-first > .thin { order: 2; }    /* heavy line on top, as on p. 20 */

/* The frame: heavy outer line, light inner line, square corners. */
.frame {
  --ground: var(--surface);                /* the section ground; the openings paint it */
  position: relative;
  border: var(--o) solid currentColor;
  background: var(--ground);
  padding: calc(var(--dist) - var(--o) / 2 + var(--i) / 2 + var(--space-32));
}
.frame::after {
  content: "";
  position: absolute;
  inset: calc(var(--dist) - var(--o) / 2 - var(--i) / 2);
  border: var(--i) solid currentColor;
  pointer-events: none;
}
.frame.single::after { display: none; }

/* An opening: covers the line with the ground, rounds the two line ends, paints the dots. */
.frame-break {
  --n: 5;                 /* dots in the opening */
  --at: 22%;              /* where the opening begins, down the side */
  position: absolute;
  z-index: 1;
  inset-block-start: var(--at);
  inline-size: var(--d);
  block-size: calc((var(--n) + 1) * var(--p));
  background:
    radial-gradient(circle at 50% 0,
      currentColor calc(var(--w) / 2 - 0.5px), transparent calc(var(--w) / 2 + 0.5px)),
    radial-gradient(circle at 50% 100%,
      currentColor calc(var(--w) / 2 - 0.5px), transparent calc(var(--w) / 2 + 0.5px)),
    var(--ground);
}
.frame-break::before {
  content: "";
  position: absolute;
  inset: calc(var(--p) / 2) 0;
  background:
    radial-gradient(circle at 50% 50%,
      currentColor calc(var(--d) / 2 - 0.5px), transparent calc(var(--d) / 2 + 0.5px))
    0 0 / 100% var(--p) repeat-y;
}
.frame-break.outer { --w: var(--o); --d: var(--od); --p: var(--op); }
.frame-break.inner { --w: var(--i); --d: var(--id); --p: var(--ip); }
.frame-break.outer.left  { inset-inline-start: calc((var(--o) + var(--od)) / -2); }
.frame-break.outer.right { inset-inline-end:   calc((var(--o) + var(--od)) / -2); }
.frame-break.inner.left  { inset-inline-start: calc(var(--dist) - var(--o) / 2 - var(--id) / 2); }
.frame-break.inner.right { inset-inline-end:   calc(var(--dist) - var(--o) / 2 - var(--id) / 2); }
```

How it holds the construction:

| Step | Effect |
|---|---|
| `--k` | One factor scales strokes, dots, pitch and distance together, so the proportions never drift |
| `row-gap` of the open line: distance − half the light stroke − half the dot | The two line centres are exactly `--frame-line-distance` apart |
| `.dots` width `(n + 1) × pitch − stroke`, padded by `pitch/2 − stroke/2` | n dots, the first and last one pitch from the centre of the rounded line end |
| `--line-cap` on the two inner ends of `.seg` | Rounded towards the dots; outer ends stay straight |
| `.frame::after` inset `distance − outer/2 − inner/2` | Inner line centre is `--frame-line-distance` from the outer line centre |
| `.frame-break` | Paints the ground over the line, a half circle of the stroke's width at each end (the rounded ends), and n dots |

### Round frames and badges

A circular single line (the round badge on p. 25) uses the outer values and follows the curve. Draw it in SVG:

```html
<svg viewBox="0 0 302 302" role="img" aria-label="Auda">
  <circle cx="151" cy="151" r="151" fill="var(--ink)"/>
  <!-- the line: an arc with round ends, the opening left out -->
  <path d="…" fill="none" stroke="var(--surface)" stroke-width="5" stroke-linecap="round"/>
  <!-- the dots: zero-length dashes with round caps, on the arc of the opening -->
  <path d="…" fill="none" stroke="var(--surface)" stroke-width="6.25" stroke-linecap="round" stroke-dasharray="0 16"/>
</svg>
```

On the sheet the badge is a 302px `--ink` disc with the white wordmark; the line's centre runs 18.75px inside the disc's edge (measured, *derived*).

The guidelines also show this badge as a logotype version, "Line and tagline" (p. 6): the wordmark with the tagline "Agentic Verified Accounting" in Geist under it, inside the open circle, as a black disc with white marks and as a white disc with black marks. No artwork file for it is in the delivered package, and the logotype must not be recreated by hand, so ask for the file before using it (`open-points.md`).

### Illustrations inside a frame

"Lines inside frames can vary." On the sheet they are 4px: solid lines for the triangle, 4px circles for the nodes, dashed lines (28px dash, 20px gap) to the centre, and an `--ink` disc holding the white icon. Labels are Platypi Italic; in the delivered artwork they are drawn larger than the 24px the type rule allows, so in anything we set ourselves use `accent-24`. `diagrams.md` has the rules for diagrams.

## Dotted underlines (*carried over*)

The look-and-feel pages underline "Sign in", "Get access" and "View all →" with dots. The guidelines give no values for these; the values below are kept from the earlier manual.

| Use | Dot diameter | Pitch | Position |
|---|---|---|---|
| Nav links "Sign in", "Get access" | `--rule-nav-dot` 2.5px | `--rule-nav-pitch` 8.19px | about 8px below the text |
| "View all →" link | `--rule-viewall-dot` 5px | `--rule-viewall-pitch` 10.47px | below the text |

```css
.dot-b { position: relative; --h: var(--rule-nav-dot); --p: var(--rule-nav-pitch); padding-block-end: var(--space-8); }
.dot-b::after {
  content: ""; position: absolute; left: 0; right: 0; bottom: 0; height: var(--h);
  background:
    radial-gradient(circle at calc(var(--p) / 2) 50%,
      currentColor calc(var(--h) / 2 - 0.5px), transparent calc(var(--h) / 2 + 0.5px))
    0 0 / var(--p) 100% repeat-x;
}
.dot-b.view-all { --h: var(--rule-viewall-dot); --p: var(--rule-viewall-pitch); }
```

Plain nav links ("Platform", "Solutions") have no underline. "Learn more →" and "Register now →" are Semibold text with an arrow and no underline (`states.md`).

## The logotype and icon

Source: guidelines p. 8. The official files are the delivered RGB SVGs, copied unchanged into this skill's `assets/` folder (byte-identical to the delivered `auda-brand…-digital-…svg` files):

| File | Mark | viewBox | Colour |
|---|---|---|---|
| `assets/auda-wordmark-black.svg` | Wordmark | 294.47 × 94.2 | `#1D1D1B` (`--ink`) |
| `assets/auda-wordmark-white.svg` | Wordmark | 294.47 × 94.2 | `#FFFFFF` |
| `assets/auda-icon-black.svg` | Icon (the A alone) | 83.82 × 92.29 | `#1D1D1B` (`--ink`) |
| `assets/auda-icon-white.svg` | Icon (the A alone) | 83.82 × 92.29 | `#FFFFFF` |

The wordmark has the U and D sharing one stem and a stencil break in the A. The icon is that A alone. Copy the files into the project (for example `public/brand/`) and never edit their paths.

### Rules from the guidelines

| Rule | Detail |
|---|---|
| Name in text | Write "Auda" in body text, although the logotype is set in capitals |
| Primary logo | The black wordmark with the full name. It is short and works in most cases |
| Icon | Only when space is very limited (favicon, app tile), or when the wordmark is already in the design (for example inside an illustration) |
| Colour | Digital black `#1D1D1B` on screen, CMYK 100 K in print. On dark grounds the white version |
| Clear space, wordmark | x/2 on all sides, where x is the inner width of the U, between its two stems, as drawn on p. 8 |
| Clear space, icon | y/2 on all sides, where y is the length of the crossbar, from the inside of the right leg to its free end |
| Clear space, scope | Minimum distances, free of text and graphics. Not required at extremely small sizes such as a favicon |
| Final artwork | Never recreate the logotype by hand or from screenshots. Use the supplied files, in the right version for the context. Never alter it |

### Which file on which ground

Each file is one colour and cannot change colour as an image. Pick the file by the ground it sits on:

| Ground | File |
|---|---|
| White and pastel steps: 6–9 of any ramp (`surface`, `surface-subtle`, `green-7`, `blue-8` …) | black |
| Solid dark grounds: `grey-1`, `grey-2`, `grey-3`, `blue-1`, `blue-2`, `green-1`, `green-2`, `red-1`, `red-2` | white |
| Anything else: steps 3–5 of a hue (including `blue-3` bands), `grey-0`, `grey-4`, `grey-5`, `yellow-1`, `yellow-2`, photos | no logo. Move it to a listed ground |

The guidelines say only "on dark backgrounds, use the white version". The table above is *derived* from contrast and kept from the earlier manual (`open-points.md`). Black is never on `blue-3` or darker, white never on `blue-3` or lighter.

### Sizes and uses

| Use | Mark | Size | Place |
|---|---|---|---|
| Header | wordmark | 34px high (*carried over*) | top left of the nav row |
| Footer | wordmark | 26px high (*carried over*) | centred at the bottom of article pages |
| Favicon, app tile | icon | as the platform needs | |
| Centre of an illustration or diagram | white icon on an `--ink` disc | see `diagrams.md` | the wordmark is already in the design |

```html
<a href="/" class="logo-link">
  <img class="logo" src="/brand/auda-wordmark-black.svg" alt="Auda" width="294" height="94">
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
- set the logotype or the A in a typeface (no `AUDA` in Geist, no serif "A" as an icon);
- stretch either mark or set both `inline-size` and `block-size` to fixed values;
- recolour a mark, make a one-colour version in a hue, or swap the file's fill with CSS;
- redraw or trace a mark in SVG or CSS;
- put the black file on `blue-3` or darker, or the white file on `blue-3` or lighter.

## Shape

| Shape | Value | Use |
|---|---|---|
| Square | `--radius: 0` | bands, cards, tiles, frames, images, buttons, inputs, chart bars. No rounded corners (*derived* from the samples; the guidelines do not state it) |
| Rounded line end | `--line-cap` | only the two line ends that face a run of dots |
| Circle | `border-radius: 50%` or SVG | dots, illustration and diagram nodes, the icon disc, partner-logo nodes, round badges, colour swatches. White swatches get a 1px `--grey-6` outline |
| Diagram container node | 8px | only inside layered architecture diagrams (*carried over* working decision), see `diagrams.md` |
