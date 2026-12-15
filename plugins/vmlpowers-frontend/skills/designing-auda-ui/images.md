# Images

The guidelines 1.0 have no written image rules. They show imagery on the "Web Imagery" look-and-feel pages (pp. 32–33, 37). This file describes what those pages show and adds the accessibility rules for text over images (*derived*). Token names are in `tokens.css`.

## What the guidelines show

| Kind | Sample | Notes |
|---|---|---|
| Line illustration on a colour field | Chalk-like drawing in a pale yellow on a `blue-3` square | One hue as the ground, the drawing in a light step |
| Photograph | A portrait in natural colour | Square crop, calm background. Full colour is in the samples |
| Texture tile | Dotted-network drawing on a dark step-1 ground (`blue-1`, `green-1`, `yellow-1`, `red-1`) or on a pale step-7 ground | A row of tiles uses the same step across the four colours (guidelines p. 16) |
| Title over an image | White Geist Semibold (`title-24`) at the bottom left of the tile | Sits on the dark part of the image |
| Title under an image | `ink` Semibold title with `text-muted` metadata below the tile | No text on the image at all |
| Icon | Small outline icons in `ink` at text height before list items (p. 29); a play mark on a translucent white square at the top left of a video tile (p. 32) | One line weight, no fills, no colour |

## Rules

1. Images are square-cornered and sit on the white page. Never a full-page colour or image ground (guidelines p. 16: never paint a whole page in one colour).
2. In a row of colour tiles, keep one step across the colours, or steps of one colour.
3. Texture tiles (grain, dotted network) are raster images, not CSS.
4. Prefer the title under the image. Put text on an image only where the image is calm and dark or light enough behind every letter (next section).
5. Greyscale or a single-hue overlay is an option when a photo is too loud next to the type. It was the only allowed treatment in the earlier manual; the guidelines 1.0 show colour photos, so it is no longer required (*carried over* as an option).

## Text over images (*derived*)

Text over an image is content on a ground (tier 1 in `colour-and-contrast.md`).

- Check against the lightest part of the image behind the letters (for white text) or the darkest part (for dark text). Sample that pixel and pass it as hex.
- If the image does not pass on its own, put a solid panel or a flat scrim in `ink`, grey or white between image and text. Never a gradient scrim and never a second hue.
- The hex has no ramp step, so the half rule is "not checked". Place the sampled hex in a half yourself: grey-5 `#818180` or lighter counts as the light half, grey-4 `#686867` or darker as the dark half. Then pick a text colour from the opposite half.

```bash
node contrast-check.mjs surface "#4F4F4E" --size title-24   # sampled hex behind the text
```

Needs 4.5:1 for small text, 3:1 for large (24px or more rendered; `title-24` is small text on phones).

## Optional treatments (*carried over*)

Greyscale, done at build time:

```js
import sharp from 'sharp';
await sharp('in.jpg').grayscale().toFile('out.jpg');
```

Single-hue overlay: a greyscale image plus one overlay colour from one ramp.

```css
.tint { position: relative; }
.tint::after {
  content: "";
  position: absolute;
  inset: 0;
  background: var(--blue-4);
  opacity: 0.55;
  mix-blend-mode: multiply; /* screen for light hues */
  pointer-events: none;
}
```

| Setting | Default (*derived*) |
|---|---|
| Overlay colour | One ramp, steps 3-5 |
| Opacity | 40-70% |
| Blend mode | `multiply` for dark hues, `screen` for light hues |
| Hues per image | One |

## Sources

| Source | URL |
|---|---|
| MDN `grayscale()` | https://developer.mozilla.org/en-US/docs/Web/CSS/filter-function/grayscale |
| sharp colour API | https://sharp.pixelplumbing.com/api-colour |
| web.dev blend modes | https://web.dev/learn/css/blend-modes |
