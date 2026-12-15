# Colour and contrast

Rules first. Token names are in `tokens.css`. The checker is `contrast-check.mjs`. It lives in this skill's base directory: run it as `node <skill-dir>/contrast-check.mjs`.

## Hard rules

1. Page is `surface` (grey-9), cards are `surface-subtle` (grey-8), headlines, nav, rules and strokes are `ink` (grey-1), running text is `text-body` (grey-2), meta text is `text-muted` (grey-4).
2. Colour enters only as one solid field or one small chart mark at a time. One hue per element. Never two hues touching. Never one hue for more than one role in a view.
3. A view is one page section (a full-width band, the web version of one deck slide). Each section of a scrolling page may carry its own single colour field.
4. Light is the default. No dark theme: the manual defines no dark token set yet. A dark solid ground is allowed as one section's colour field, with the white logo file (`corporate-id.md`). No beige or cream grounds. No visible colour gradients, especially purple "AI gradients"; CSS gradient functions only as the dot and solid-fill technique in `corporate-id.md`. Headings in sentence case.
5. Exception: inside diagrams, several ramp fills by role are allowed. See `diagrams.md`.
6. Run `contrast-check.mjs` before using any pairing not in the table below.

## Ramps

Steps 0-9. Step 0 is black, 9 is white. Halves: steps 0-4 dark, 5-9 light. Hex values are in `tokens.css`, token pattern `<ramp>-<step>`.

| Ramp | Steps | Use (manual pp. 4-5, 15-17) |
|---|---|---|
| grey-0 | 0 | Pure black. Diagram labels and the dark end of every tint ramp |
| grey-1 = `ink` | 1 | Brand ink: headlines, nav links, rules, dots, strokes, the black logotype file |
| grey-2 = `text-body` | 2 | Running text on white (12.1:1) |
| grey-3 | 3 | Chart annotations, secondary labels on white (8.2:1) |
| grey-4 = `text-muted` | 4 | Meta text, abstracts, axis labels (5.6:1 white, 5.0:1 grey-8). Lightest grey that is allowed as text |
| grey-5 | 5 | Mid grey, 3.9:1 on white. Non-text only: gridlines, borders |
| grey-6 | 6 | Decoration only (2.1:1): diagram guides, empty circle outline, background tiles. Never text |
| grey-7 | 7 | Light grey field. Decoration and quiet fills. Ink text on it passes |
| grey-8 = `surface-subtle` | 8 | Card ground. Light text on dark or blue grounds (4.7:1 on blue-3) |
| grey-9 = `surface` | 9 | White. The page ground |
| blue-1 to blue-8 | 1-8 | Hue ramp. blue-3 (`accent-banner-blue`) is the banner and card ground. blue-1 is a dark tile ground. blue-7 and blue-8 are pale tile colours |
| green-1 to green-8 | 1-8 | Hue ramp. green-7 (`accent-banner-lime`) is the lime banner and pastel tile; ink on it passes (13.6:1) |
| yellow-1 to yellow-8 | 1-8 | Hue ramp (ochre). yellow-7 is the pale pastel tile |
| red-1 to red-8 | 1-8 | Hue ramp. red-1 is a dark brick tile ground |
| hue steps 2-6 | 2-6 | Manual lists only "ink on it / white on it" ratios. Use the checker, not memory |

Off-ramp `chart-*` tokens (`chart-ochre`, `chart-near-black`, `chart-teal-fill`, `chart-teal-line`) have no ramp step. They are open points (see `open-points.md`) and are not on the official palette sheet. Use them only to match existing deck charts, never for text; new charts use ramp steps. The checker has no half rule for them: text, large text and `--focus` always FAIL, and `--ui` is WCAG-only.

## Three tiers

### 1. Content on its ground (text, icons, focus rings, text over images)

Both must pass:
- Opposite halves: ground in steps 0-4 means content in 5-9, and the other way round.
- WCAG ratio: 4.5:1 small text, 3:1 large text, 3:1 focus rings.
- Icons: opposite half + 3:1, check with `--focus` (WCAG 1.4.11).

Large text means rendered at 24px or more. auda uses Regular 400 only, so the bold-18.5px route does not exist.

Fluid sizes count as large only if their 375px minimum is 24px or more. That is `display-96`, `display-88`, `heading-72`, `heading-60`, `heading-48`, `heading-40`. `body-24` and `accent-32` are small text. Pass the token to the checker (`--size body-24`), which uses the token's 375 minimum.

Consequences:
- Step-4 hue grounds take no small text: ink passes WCAG (4.56:1) but fails the half rule, white fails WCAG (3.7:1). White is large text only.
- grey-5 and white share the light half, so grey-5 is never text at any size. grey-5 is for non-text only.
- grey-6 and lighter are never text.
- Never ink on blue-3 or darker hue steps. Use light text there.

### 2. Lines and decoration (borders, dividers, rules, input outlines, diagram guides)

WCAG 1.4.11 only: 3:1 against the adjacent colour when the line identifies a UI component or state. No half rule. Use `--ui`. Purely decorative lines (grey-6 diagram guides) are exempt.

### 3. Surface on surface (card on page, tile on section, banner on page)

Surfaces may stay in the same half, but must be separated by an ink border or rule, or by a difference of 2 or more ramp steps. Never separate by a 1-step fill change alone.

One exception (user's choice): a `surface-subtle` grey-8 card, or a step-8 hue card, may sit borderless on the white page when at least the `--space-32` step (32px at 1920, 20px at 375) separates it from every neighbouring surface. The gap marks the edge. The exception covers only step-8 cards on white. Any other 1-step pairing still needs a border or a 2-step difference. Two step-8 cards 16px apart are not exempt: use `--space-32` or a border. Content inside those cards still follows tier 1.

## Correction to the manual

The manual allows blue-7 text on blue-3 "at 18px or larger". At 4.17:1 that is large text only, so it needs 24px or more. Below 24px use `grey-8` (4.70:1). Recorded in `open-points.md`.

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

## Manual pairs (copy)

Source of truth is `PAIRS` in `contrast-check.mjs`. Verdict is for text.

| fg | bg | Manual ratio | Verdict |
|---|---|---|---|
| ink | surface | 16.9 | small text |
| text-body | surface | 12.1 | small text |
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

## Checked pairs (not in the manual)

Pairings that come up in app and data views, verified with the checker. Run it again for anything else.

| Command | Result | Use |
|---|---|---|
| `node contrast-check.mjs text-muted green-7 --size body-18` | 4.48:1, small text FAIL (exit 1) | No `text-muted` on the lime band; use `text-body` |
| `node contrast-check.mjs text-body green-7 --size body-18` | 9.72:1, PASS | Running and supporting text on the lime band |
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
