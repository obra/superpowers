# Colour and contrast

Rules first. Token names are in `tokens.css`. The checker is `contrast-check.mjs`. It lives in this skill's base directory: run it as `node <skill-dir>/contrast-check.mjs`.

## Hard rules

Rules 1–5 are the guidelines 1.0 (pp. 11 and 16). Rules 6–8 are the accessibility layer this skill adds (*derived*); the guidelines themselves say the palette "may need to be revised to improve accessibility".

1. The expression is black and white. Page is `surface` (white). Titles, body text, nav, lines and strokes are `ink` (digital black, `#1D1D1B`). Introductions, metadata and breadcrumbs are mid-grey: `text-muted` (`grey-4`) or `grey-3`. Lighter greys are for dividers and grounds only.
2. Neutrals create the layers: across typography, frames and fills. Reach for a grey before a colour.
3. Colour comes in small amounts, to bring variation to a page or a presentation. The secondary palette (blue, green, yellow, red) is reserved for illustrations and for separating data in diagrams and charts. The look-and-feel pages also use it for one callout band per page (`blue-3` with white text on p. 31, `green-7` with ink text on p. 36) and for image tiles.
4. Combine steps from the same colour, or the same step across colours (the same level of contrast). Four tiles in `blue-1`, `green-1`, `yellow-1`, `red-1` are fine; `blue-2` next to `red-6` is not.
5. Never paint a whole page in one colour. On a dark ground use white or light neutrals for text and the white logo files.
6. Text, icons and focus rings pass the contrast tiers below. Run `contrast-check.mjs` before using any pairing not in the tables.
7. Colour is never the only carrier of meaning (state, category, link). Add text, shape, pattern or position (`states.md`, `data-ui.md`).
8. No visible colour gradients, no beige or cream grounds, no dark theme (*derived* from the samples: every page is white, and the guidelines define no dark token set). CSS gradient functions are used only as the dot and solid-fill technique in `corporate-id.md`.

## Ramps

The primary colours are black and white (p. 13). The palette pages (pp. 14–15) draw every ramp as ten swatches: black, eight steps from dark to light, white. Tokens are `<ramp>-0` (black) to `<ramp>-9` (white), with the eight steps at 1–8. The halves are *derived*: steps 0–4 are the dark half, 5–9 the light half. Hex values are in `tokens.css` and match the palette pages swatch for swatch.

On screen, black means digital black: the guidelines name `#1D1D1B` (`grey-1`, `ink`) for text and the logotype. The pure black swatch (`#000000`, step 0) is drawn on the palette pages, but black is always digital black: never use `grey-0` for text, lines or fills (ruling in `open-points.md`).

The guidelines print each step's contrast against white (p. 16):

| Step | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| Neutrals | 16.9 | 12.1 | 8.2 | 5.6 | 3.9 | 2.1 | 1.25 | 1.1 |
| Blue, green, yellow, red | 13 | 8.5 | 5.2 | 3.7 | 2.5 | 1.7 | 1.25 | 1.1 |

| Ramp | Use |
|---|---|
| grey-1 = `ink` = `text-body` | Digital black: titles, body text, nav links, lines, dots, strokes, the black logo files |
| grey-2 | Dark neutral (12.1:1 on white). Dark grounds, second layer of black |
| grey-3 | Mid-grey text on white (8.2:1): introductions, metadata, breadcrumbs, chart annotations |
| grey-4 = `text-muted` | Mid-grey text (5.6:1 on white, 5.0:1 on grey-8). Lightest grey that is allowed as text |
| grey-5 | 3.9:1 on white. Non-text only: gridlines, borders, chart marks |
| grey-6 | Decoration only (2.1:1): guides, outlines of white swatches. Never text |
| grey-7 | Light grey field, dividers. Ink text on it passes |
| grey-8 = `surface-subtle` | Light ground for a card or block. Light text on dark or blue grounds (4.7:1 on blue-3) |
| grey-9 = `surface` | White. The page ground |
| hue steps 1–2 | Dark tiles and grounds (image tiles on p. 33). White text and the white logo files |
| hue steps 3–4 | Mid steps: the `blue-3` callout band (`accent-banner-blue`, white text 5.2:1, p. 31), chart marks, illustration fields |
| hue steps 5–6 | Chart marks and illustration fills. Check any text on them |
| hue steps 7–8 | Pale fills: the `green-7` callout band (`accent-banner-lime`, ink text 13.6:1, p. 36), tiles, note panels, diagram fills. Ink text passes |

Only palette colours are used. A colour that appears in a sample mock-up but is not on the palette pages is not a brand colour (ruling in `open-points.md`).

## Three tiers (*derived*)

### 1. Content on its ground (text, icons, focus rings, text over images)

Both must pass:
- Opposite halves: ground in steps 0-4 means content in 5-9, and the other way round.
- WCAG ratio: 4.5:1 small text, 3:1 large text, 3:1 focus rings.
- Icons: opposite half + 3:1, check with `--focus` (WCAG 1.4.11).

Large text means rendered at 24px or more. WCAG's other route (bold at 18.66px or more) does not apply: the heaviest Auda weight is Semibold 600, which is not bold.

Fluid sizes count as large only if their 375px minimum is 24px or more. That is `display-96`, `display-88`, `heading-72`, `heading-60`, `heading-56`, `heading-48`, `heading-40`. `title-24`, `body-24` and `accent-24` are small text. Pass the token to the checker (`--size body-24`), which uses the token's 375 minimum.

Consequences:
- Step-4 hue grounds take no small text: ink passes WCAG (4.56:1) but fails the half rule, white fails WCAG (3.7:1). White is large text only.
- grey-5 and white share the light half, so grey-5 is never text at any size. grey-5 is for non-text only.
- grey-6 and lighter are never text.
- Never ink on blue-3 or darker hue steps. Use white or light neutrals there (guidelines p. 16).

### 2. Lines and decoration (borders, dividers, rules, input outlines, diagram guides)

WCAG 1.4.11 only: 3:1 against the adjacent colour when the line identifies a UI component or state. No half rule. Use `--ui`. Purely decorative lines (grey-6 diagram guides) are exempt.

### 3. Surface on surface (card on page, tile on section, banner on page)

Surfaces may stay in the same half, but must be separated by an ink border or rule, or by a difference of 2 or more ramp steps. Never separate by a 1-step fill change alone.

One exception (the team's choice): a `surface-subtle` grey-8 card, or a step-8 hue card, may sit borderless on the white page when at least the `--space-32` step (32px at 1920, 20px at 375) separates it from every neighbouring surface. The gap marks the edge. The exception covers only step-8 cards on white. Any other 1-step pairing still needs a border or a 2-step difference. Two step-8 cards 16px apart are not exempt: use `--space-32` or a border. Content inside those cards still follows tier 1.

## Text on the blue band

White on `blue-3` is 5.2:1 and passes as small text; that is what the callout band on p. 31 uses. `blue-7` on `blue-3` is 4.17:1, so it is large text only (24px or more). Below 24px use white or `grey-8` (4.70:1).

## Checker

`node contrast-check.mjs <fg> <bg> [--size <px|type-token>] [--ui] [--focus]`. fg and bg are token names or hex. Exit 0 pass, 1 fail, 2 bad input (including `--ui` with `--focus`). Token names may carry a leading `--` (`--ink`). The last output line is `verdict (<tier>): PASS|FAIL` and matches the exit code; with `--size` a `size:` line shows the evaluated px. Without flags it tests small text. `--size 24` or more tests large text. `--ui` tests the lines tier. `--focus` tests focus rings (opposite halves and 3:1). Prefer token names: hex input has no ramp step, so the half rule is reported "not checked" and the checker warns.

| Command | Result |
|---|---|
| `node contrast-check.mjs text-muted surface` | 5.57:1, exit 0 |
| `node contrast-check.mjs grey-8 blue-3` | 4.70:1, exit 0 |
| `node contrast-check.mjs blue-7 blue-3` | 4.17:1, small text fails, exit 1 |
| `node contrast-check.mjs blue-7 blue-3 --size 24` | 4.17:1, large text passes, exit 0 |
| `node contrast-check.mjs blue-7 blue-3 --size heading-60` | passes as large text (minimum 28px), exit 0 |
| `node contrast-check.mjs blue-7 blue-3 --size body-24` | fails: `body-24` minimum is 18px, small text, exit 1 |
| `node contrast-check.mjs ink blue-4` | 4.56:1 but same half, exit 1 |
| `node contrast-check.mjs grey-5 surface` | 3.89:1, same half, exit 1 |
| `node contrast-check.mjs grey-5 surface --ui` | passes, exit 0 |
| `node contrast-check.mjs ink surface --focus` | 16.88:1, exit 0 |
| `node contrast-check.mjs --all` | self-test of every `PAIRS` row, exit 0 when all match |

## Reference pairs (copy)

Source of truth is `PAIRS` in `contrast-check.mjs`. Verdict is for text. The ratios against white are printed in the guidelines (p. 16); the others are computed.

| fg | bg | Ratio | Verdict |
|---|---|---|---|
| ink | surface | 16.9 | small text |
| grey-2 | surface | 12.1 | small text |
| text-muted | surface | 5.6 | small text |
| text-muted | surface-subtle | 5.0 | small text |
| grey-3 | surface | 8.2 | small text |
| grey-5 | surface | 3.9 | fail (non-text only) |
| grey-6 | surface | 2.1 | fail |
| blue-7 | blue-3 | 4.18 | large text only |
| grey-8 | blue-3 | 4.7 | small text |
| ink | green-7 | 13.6 | small text |
| ink | blue-3 | 3.2 | fail |

The checker also holds the hue-step rows (ink and white on steps 2-6 and 8 of each hue).

## Checked pairs (not in the guidelines)

Pairings that come up in app and data views, verified with the checker. Run it again for anything else.

| Command | Result | Use |
|---|---|---|
| `node contrast-check.mjs text-muted green-7 --size body-18` | 4.48:1, small text FAIL (exit 1) | No `text-muted` on a `green-7` fill; use `ink` |
| `node contrast-check.mjs ink green-7 --size body-18` | 13.55:1, PASS | Text on a `green-7` fill |
| `node contrast-check.mjs surface blue-3 --size body-18` | 5.21:1, PASS | White text on the `blue-3` callout band |
| `node contrast-check.mjs green-4 surface --ui` | 3.69:1, ui PASS | A `green-4` chart mark on white |
| `node contrast-check.mjs red-4 surface --ui` | 3.70:1, ui PASS | A `red-4` chart mark on white |
| `node contrast-check.mjs green-5 surface --ui` | 2.50:1, ui FAIL (exit 1) | Step 5 and lighter are too pale for a chart mark on white without an outline |
| `node contrast-check.mjs green-4 red-4 --ui` | 1.00:1, ui FAIL (exit 1) | The same step of two hues has the same lightness: hue alone does not separate them (`data-ui.md`) |
| `node contrast-check.mjs ink grey-7 --size body-18` | 13.52:1, PASS | Text on a `grey-7` chip or tag |
| `node contrast-check.mjs surface ink --size body-18` | 16.88:1, PASS | White letter on an `ink` series badge |
| `node contrast-check.mjs grey-5 ink --ui` | 4.32:1, ui PASS | `grey-5` chart segment next to an `ink` segment |
| `node contrast-check.mjs grey-5 surface-subtle --ui` | 3.51:1, ui PASS | Dashed disabled border on the grey card |

## Research basis

| Source | What it backs | URL |
|---|---|---|
| WCAG 1.4.1 Use of Color | State is never colour alone | https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html |
| WCAG 1.4.3 Contrast (Minimum) | 4.5:1 small, 3:1 large text | https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html |
| WCAG 1.4.11 Non-text Contrast | 3:1 for UI components and focus rings | https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html |
| WCAG failure F83 | Colour alone to mark text or links fails | https://www.w3.org/WAI/WCAG22/Techniques/failures/F83 |
| USWDS color grades | Grade distance predicts contrast; the half rule follows it | https://designsystem.digital.gov/design-tokens/color/overview/ |
| Radix Colors scale | Step roles: backgrounds, borders, solid fills, text | https://www.radix-ui.com/colors/docs/palette-composition/understanding-the-scale |
