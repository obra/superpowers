# Typography

Rules first. Token names are in `tokens.css`. Contrast rules are in `colour-and-contrast.md`.

## Hard rules

1. Regular 400 only. Tracking 0. Never bold, never `font-weight` above 400, never `letter-spacing`.
2. Hierarchy comes from size, whitespace and rules. Never from weight, tracking or colour shifts.
3. Headings and labels in sentence case. No all caps, no title case.
4. Use only the `--text-*` tokens below for `font-size` and `line-height`. No raw px or rem.
5. Body text is never below 16px at any viewport (*derived*). Every body and mono token bottoms out at 16px or more.
6. Check text contrast with the size token: `node contrast-check.mjs ink surface --size heading-60`.

## Faces

| Token | Face | Role |
|---|---|---|
| `--font-sans` | Geist, 400 | Headlines and text |
| `--font-mono` | Geist Mono, 400 | The `auda.dev` footer line and similar technical strings |
| `--font-accent` | Platypi Light 300, italic | Eyebrow above a headline, figure labels, bylines |
| `--font-diagram` | Fraunces, italic | Diagram node labels, in pure black. Weight is unconfirmed (about 420); 400 is used. See `open-points.md` |

## Loading the faces

Self-host the faces; do not link `fonts.googleapis.com`. A Google Fonts link sends every visitor's IP address to a non-EU processor with no consent step, which breaks EU data residency. All four faces are under the SIL Open Font License, so their files may ship with the site.

| Stack | How |
|---|---|
| Next.js | `next/font/local` with the `.woff2` files in the repo (or `next/font/google`, which downloads at build time and serves first-party) |
| Static HTML | `@font-face` rules pointing at `.woff2` files next to the page, `font-display: swap` |

Load only the weights in use: Geist 400, Geist Mono 400, Platypi 300 italic, Fraunces 400 italic (diagrams only).

## Type tokens

Size and line height are slide px at the 1920 reference width (manual pp. 6-7). The 375 minimum is *derived*. Each token is a pair: `--text-<name>-size` and `--text-<name>-lh` (unitless).

| Token | Face | Role | 1920 size / line height | Min at 375 (*derived*) |
|---|---|---|---|---|
| `display-96` | Geist | Cover title | 96 / 104 | 40 |
| `display-88` | Geist | Closing statement | 88 / 96 | 36 |
| `heading-72` | Geist | Hero headline | 72 / 80 | 32 |
| `heading-60` | Geist | Chart title | 60 / 72 | 28 |
| `heading-48` | Geist | Section heading | 48 / 55 | 26 |
| `heading-40` | Geist | Article title | 40 / 46 | 24 |
| `body-32` | Geist | Hero body copy, in `text-body` or `ink` | 32 / 48 | 20 |
| `body-24` | Geist | Figure caption, chart values | 24 / 34 | 18 |
| `body-20` | Geist | Article abstract in `text-muted`, chart labels | 20 / 28 | 17 |
| `body-18` | Geist | Article body in `text-body`, nav links, breadcrumb and meta in `text-muted` | 18 / 28 | 16 |
| `mono-18` | Geist Mono | Footer URL in `text-body` | 18 / 26 | 16 |
| `accent-32` | Platypi | Eyebrow above a headline, chart group labels | 32 / 42 | 20 |
| `accent-25` | Platypi | Figure label | 25 / 34 | 18 |
| `accent-21` | Platypi | Byline under an article | 21 / 28 | 16 |
| `diagram-36` | Fraunces | Diagram node labels | 36 / 52 | 20 |

Headings are `ink`. Roles come from the manual's slide usage; on the web, pick the token whose role matches the element.

```css
h2 {
  font: 400 var(--text-heading-48-size) / var(--text-heading-48-lh) var(--font-sans);
  letter-spacing: 0;
}
```

## Fluid scaling (*derived*)

The manual says a web page scales slide sizes down and keeps the ratios. Each size is `clamp(<min at 375>, <a> + <b>vw, <1920 size>)`, reaching the slide value at 1920px and shrinking linearly to the 375 minimum. Line height is unitless, so it scales with the size. Never override the clamp with a media query or a raw size. The scale is marked derived, confirm with designer, in `open-points.md`.

## Large text

"Large text" for contrast means 24px or more at the smallest rendered size, which is the 375 minimum for fluid tokens. Exactly six tokens count as large:

`display-96`, `display-88`, `heading-72`, `heading-60`, `heading-48`, `heading-40`.

Everything else is small text, including `body-24` (renders 18px on phones) and `accent-32` (renders 20px). Do not test them with `--size 24`. Pass the token name so the checker uses its 375 minimum:

| Command | Result |
|---|---|
| `node contrast-check.mjs blue-7 blue-3 --size heading-40` | 4.17:1, passes as large text (minimum 24px), exit 0 |
| `node contrast-check.mjs blue-7 blue-3 --size body-24` | 4.17:1, fails as small text (minimum 18px), exit 1 |

The thresholds themselves (4.5:1 small, 3:1 large, opposite halves) are in `colour-and-contrast.md`.

## Sources

- Utopia (utopia.fyi): fluid type and space scales with `clamp()` between a small and a large viewport. Basis for the fluid note.
- Every Layout (every-layout.dev), "Modular scale": sizes follow a ratio, not ad hoc values. The manual's sizes are the scale; add no sizes of your own.
