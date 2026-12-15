# Typography

Rules first. Token names are in `tokens.css`. Contrast rules are in `colour-and-contrast.md`. Source: guidelines 1.0, pp. 10–11. Values marked *derived* are not in the guidelines; `open-points.md` lists them.

## Hard rules

1. Two typefaces only: Geist and Platypi Italic. No third face.
2. Weight follows the role, not taste:

   | Role | Face and weight | `font-weight` |
   |---|---|---|
   | Large titles, 40px and above | Geist Medium | 500 (`--weight-title-large`) |
   | Small titles, 24px and below | Geist Semibold | 600 (`--weight-title-small`) |
   | Body text | Geist Regular | 400 (`--weight-body`) |
   | Short accents, 24px and below | Platypi Italic | 400 italic (`--weight-accent`) |

   Never bold (700 or more) and never lighter than Regular in Geist.
3. Platypi Italic is for short accents only: a short line next to a title, the first words of a sentence, a byline, labels in diagrams. Never body text.
4. Line height: titles of 40px and above 107–121%; small titles, body text and accents of 24px and below 130–150%; both rounded to the nearest multiple of 4. The guidelines' samples are 48/56 and 24/36.
5. Text is `ink` (digital black). Introductions, metadata (date, reading time) and breadcrumbs are mid-grey: `text-muted` (`grey-4`) or `grey-3`. Lighter greys are for dividers and grounds only. On dark grounds use white or light neutrals.
6. Use only the `--text-*` tokens below for `font-size` and `line-height`. No raw px or rem.
7. Tracking 0, sentence case, no all caps (*derived* from the samples; the guidelines do not state it).
8. Body text is never below 16px at any viewport (*derived*).
9. In running text the name is written "Auda", although the logotype is set in capitals (`corporate-id.md`).

## Faces

| Token | Face | Role |
|---|---|---|
| `--font-sans` | Geist: Medium, Semibold, Regular | Titles and body text |
| `--font-accent` | Platypi Italic | Short accents |

Platypi follows the written rule: "Platypi Italic" is the 400 italic style, at 24px and below. Some sample mock-ups and the delivered illustrations render it larger or heavier; that is not copied (ruling in `open-points.md`).

## Loading the faces

Self-host the faces; do not link `fonts.googleapis.com`. A Google Fonts link sends every visitor's IP address to a non-EU processor with no consent step, which breaks EU data residency. Both faces are under the SIL Open Font License, so their files may ship with the site. (*Derived*: the delivered font folder points to Google Fonts for download only.)

| Stack | How |
|---|---|
| Next.js | `next/font/local` with the `.woff2` files in the repo (or `next/font/google`, which downloads at build time and serves first-party) |
| Static HTML | `@font-face` rules pointing at `.woff2` files next to the page, `font-display: swap` |

Load only what is used: Geist 400, 500 and 600 (or the variable file), and Platypi italic.

## Type tokens

Each token is a pair: `--text-<name>-size` and `--text-<name>-lh` (unitless). Sizes are px at the 1920 reference width. The guidelines give the weight and line-height rules and two samples (48/56, 24/36); the other sizes are read from the look-and-feel pages or kept from the earlier manual, so the scale as a whole is *derived*. The 375 minimum is *derived*.

| Token | Weight | Role | 1920 size / line height | Min at 375 |
|---|---|---|---|---|
| `display-96` | Medium | Presentation cover title | 96 / 104 | 40 |
| `display-88` | Medium | Presentation closing statement | 88 / 96 | 36 |
| `heading-72` | Medium | Centred hero title | 72 / 80 | 32 |
| `heading-60` | Medium | Chart title on a slide | 60 / 72 | 28 |
| `heading-56` | Medium | Hero title beside an illustration | 56 / 64 | 28 |
| `heading-48` | Medium | Section title | 48 / 56 | 26 |
| `heading-40` | Medium | Article title | 40 / 48 | 24 |
| `title-24` | Semibold | Item title, card title, "Learn more →" links | 24 / 36 | 20 |
| `title-20` | Semibold | Small title in a dense view | 20 / 28 | 18 |
| `title-18` | Semibold | Label that must stand out in running text or a table | 18 / 28 | 16 |
| `body-32` | Regular | Body under a centred hero title | 32 / 48 | 20 |
| `body-24` | Regular | Hero body copy, list under a hero title | 24 / 36 | 18 |
| `body-20` | Regular | Introduction in `text-muted` | 20 / 28 | 17 |
| `body-18` | Regular | Running text, nav links; metadata and breadcrumbs in `text-muted` | 18 / 28 | 16 |
| `accent-24` | Platypi Italic | Short line above or under a title, labels in diagrams, group label, first words of a callout | 24 / 36 | 18 |
| `accent-20` | Platypi Italic | Byline, date line | 20 / 28 | 16 |

The guidelines define Medium for 40px and above and Semibold for 24px and below, and give no title between the two. Do not invent a 28 or 32px title; pick `heading-40` or `title-24`.

Lists on slides use "→" as the marker, in the text's own weight and colour (p. 46). Web lists under a hero title use a small outline icon in `ink` before each item (p. 29).

```css
h2 {
  font: var(--weight-title-large) var(--text-heading-48-size) / var(--text-heading-48-lh) var(--font-sans);
  letter-spacing: 0;
}
h3 {
  font: var(--weight-title-small) var(--text-title-24-size) / var(--text-title-24-lh) var(--font-sans);
}
.byline {
  font: italic var(--weight-accent) var(--text-accent-20-size) / var(--text-accent-20-lh) var(--font-accent);
}
```

## Fluid scaling (*derived*)

Each size is `clamp(<min at 375>, <a> + <b>vw, <1920 size>)`, reaching the listed value at 1920px and shrinking linearly to the 375 minimum. Line height is unitless, so it scales with the size; the multiple-of-4 rule holds at the 1920 size. Never override the clamp with a media query or a raw size.

On phones a large title drops below 40px. It keeps its Medium weight: the weight belongs to the role, not to the rendered size (*derived*).

## Large text

"Large text" for contrast means 24px or more at the smallest rendered size, which is the 375 minimum for fluid tokens. Exactly seven tokens count as large:

`display-96`, `display-88`, `heading-72`, `heading-60`, `heading-56`, `heading-48`, `heading-40`.

Everything else is small text, including `title-24` (renders 20px on phones), `body-24` (18px) and `accent-24` (18px). WCAG's second route to large text is bold at 18.66px or more; Semibold 600 is not bold, so it does not apply. Do not test with `--size 24`. Pass the token name so the checker uses its 375 minimum:

| Command | Result |
|---|---|
| `node contrast-check.mjs blue-7 blue-3 --size heading-40` | 4.17:1, passes as large text (minimum 24px), exit 0 |
| `node contrast-check.mjs blue-7 blue-3 --size body-24` | 4.17:1, fails as small text (minimum 18px), exit 1 |

The thresholds themselves (4.5:1 small, 3:1 large, opposite halves) are in `colour-and-contrast.md`.

## Sources

- Auda visual identity guidelines 1.0 (December 2026), pp. 10–11: typefaces, weights, line height, text colour, hierarchy with neutrals.
- Utopia (utopia.fyi): fluid type and space scales with `clamp()` between a small and a large viewport. Basis for the fluid note.
