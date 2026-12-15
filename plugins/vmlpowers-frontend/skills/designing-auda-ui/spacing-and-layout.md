# Spacing and layout

Rules first. Token names are in `tokens.css`. The guidelines 1.0 give no spacing scale, grid or column widths; they give line-height steps in multiples of 4 (p. 11) and the frame construction (p. 25). The step scale is *derived*, and partly *carried over* from the earlier manual (see `open-points.md`).

## Hard rules

1. Use only `--space-*` tokens for margin, padding and gap. No raw px or rem.
2. Components set no outer margin. The parent spaces its children with `gap` or a stack layout (a flex or grid column with `gap`).
3. Space inside a group is smaller than space between groups. Use the relation table below; do not invent pairings.
4. Rectangles are square (`--radius: 0`). Round shapes are dots, rounded line ends and circles in illustrations (`corporate-id.md`, Shape).
5. A borderless step-8 card needs `--space-32` between it and every neighbouring surface. Two such cards at `--space-16` fail. Use `--space-32` or a border. The rule is in `colour-and-contrast.md`, tier 3.

## Scale

px at the 1920 reference width. Fluid steps use `clamp()` and reach the listed value at 1920 (*derived*). Fixed steps never change.

| Token | px | Fixed or fluid | Min at 375 (*derived*) |
|---|---|---|---|
| `--space-4` | 4 | fixed | 4 |
| `--space-8` | 8 | fixed | 8 |
| `--space-12` | 12 | fixed | 12 |
| `--space-16` | 16 | fixed | 16 |
| `--space-20` | 20 | fixed | 20 |
| `--space-24` | 24 | fluid | 16 |
| `--space-32` | 32 | fluid | 20 |
| `--space-40` | 40 | fluid | 24 |
| `--space-52` | 52 | fluid | 32 |
| `--space-72` | 72 | fluid | 40 |

Every step is a multiple of 4, in line with the guidelines' line heights. 52 and 72 were the slide insets of the earlier manual (*carried over*). The scale as a whole is *derived*.

## Relations (all *derived*, confirm with designer)

One token per relation. Use it every time.

| Relation | Token |
|---|---|
| accent line to title | `--space-12` |
| title to text | `--space-24` |
| text to text in a group | `--space-8` |
| group to group | `--space-32` |
| title or text to an open line | `--space-24` |
| card padding | `--space-32` |
| section to section | `--space-72` |

```css
.stack { display: flex; flex-direction: column; gap: var(--space-8); }
.card { padding: var(--space-32); }
```

## Columns

Column widths are max-widths, centred, never fixed widths (*derived* as a web translation). At narrower viewports the column shrinks to the viewport minus the section's side padding.

| Column | Max-width | Use |
|---|---|---|
| hero | 1172px | Centred hero text column and its open line (*carried over*) |
| article | 602px | Blog article column and its open line (*carried over*) |

## Frame

A frame's own geometry (strokes, dots, the 15px between its lines) is in `corporate-id.md` and is not a spacing step. Content inside a frame starts `--space-32` inside the inner line (*derived*). Keep at least `--space-32` between a frame and its neighbours.

## Sources

- Carbon spacing (carbondesignsystem.com/elements/spacing/overview/): a small named step scale, applied consistently.
- Every Layout (every-layout.dev), "The Stack": parents space children, children carry no outer margin.
