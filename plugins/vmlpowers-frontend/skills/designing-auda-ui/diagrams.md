# Diagrams and illustrations

Token names are in `tokens.css`. Sources: guidelines 1.0, p. 11 (labels), p. 16 (colour), pp. 18–25 (illustrations) and the delivered illustration sheet. Values marked *derived* are not in the guidelines; the layered architecture rules are a *carried over* working decision from the earlier manual and are listed in `open-points.md`.

## What the guidelines show

| Part | In the guidelines' illustrations |
|---|---|
| Lines | `--ink`, about 4px at scale 1:1 (`--illustration-stroke`); "lines inside frames can vary" |
| Nodes | Circles with an `--ink` outline and a white fill |
| Solid line | A firm relation (the sides of the "truth" triangle) |
| Dashed line | A link to the centre or to a partner (28px dash, 20px gap on p. 25) |
| Centre | An `--ink` disc holding the white icon, or a large open circle holding the wordmark |
| Open circle | The large circle has one opening that continues as dots, like a frame line (`corporate-id.md`) |
| Labels | Platypi Italic ("labels in diagrams", p. 11), in `ink` |
| Frame | An illustration may sit in a frame (`corporate-id.md`) |
| Colour | The secondary palette is reserved for illustrations and for separating data in diagrams. Combine steps of one colour, or the same step across colours |

## Rules

1. Lines and outlines are `--ink` at one weight within a drawing.
2. Nodes that are points are circles. Text labels sit outside or inside them in Platypi Italic (`--font-accent`, `accent-24` or `accent-20`); captions and values are Geist Regular.
3. All diagram text is `ink`. No pure black, no third typeface.
4. The centre of the system is an `--ink` disc holding `assets/auda-icon-white.svg` as an `<img>`. Never set an "A" in a typeface instead.
5. Colour separates data or roles, never decorates. Pick the fills from one colour, or from one step across colours (guidelines p. 16), and keep text contrast (`colour-and-contrast.md`).
6. Never rely on colour alone: every role also has a label, and the diagram has a legend when a line style or fill carries meaning.
7. On narrow screens, replace the drawing with a stacked list in the same style: the same fills, outlines and labels, one node per item. Switch below 768px (*derived*).

## Layered architecture diagrams (*carried over* working decision)

The guidelines 1.0 do not cover box-and-layer diagrams. The rules below were a working decision in the earlier manual, made for the first system overview, and stay until the designer rules on them:

| Part | Rule |
|---|---|
| Container nodes | Rectangles with an 8px corner radius, outlined in `--ink` at about 1.75px. This is the one place a rectangle is rounded |
| Solid outline | Available |
| Dashed outline | Intended future service (not the disabled cue of `states.md`). Always add a legend that says so |
| Connectors | Dashed `--ink` lines at the outline weight |
| Guides | Dotted guides in `--grey-6` show which columns a node covers. Decoration, exempt from the 3:1 line rule. Draw them with radial-gradient dots |
| Node names and lane labels | Platypi Italic, `accent-24` |
| Technical captions | Geist Regular, `body-18` |
| Frame | The diagram may sit in a frame with an open line on top (`corporate-id.md`) |

### Fills by role

| Role | Fill |
|---|---|
| Data cells | `--grey-8` |
| Control plane | `--red-7` |
| Products | `--blue-6` |
| Intended services | `--blue-7` or `--blue-8` |
| Shared evaluation | `--green-7` |
| Analytics | `--yellow-8` |

This set mixes steps 6, 7 and 8. The guidelines' rule of thumb is the same colour or the same step; for a new diagram prefer step 7 for every hue (`--red-7`, `--blue-7`, `--green-7`, `--yellow-7`) with `--grey-8` for data cells. The existing set is an open point.

All fills are in the light half, so `ink` text passes on every one:

| Command | Result |
|---|---|
| `node contrast-check.mjs ink blue-6 --size accent-24` | 9.94:1, all PASS (exit 0). The lowest of the fills |
| `node contrast-check.mjs surface ink --focus` | 16.88:1, PASS (exit 0). The white icon on the `--ink` disc (an icon: opposite halves and 3:1) |

Never add a fill from step 5 or darker without running the checker.

## CSS sketch (*derived*)

```css
.node--point {                           /* a circle node, as in the guidelines' illustrations */
  border: var(--illustration-stroke) solid var(--ink);
  border-radius: 50%;
  background: var(--surface);
}
.node {                                  /* a container node in a layered architecture diagram */
  border: 1.75px solid var(--ink);
  border-radius: 8px;
  padding: var(--space-16);
  background: var(--grey-8);
}
.node--future { border-style: dashed; }  /* intended future service, not disabled */
.node__name {
  font-family: var(--font-accent);
  font-style: italic;
  font-weight: var(--weight-accent);
  font-size: var(--text-accent-24-size);
  line-height: var(--text-accent-24-lh);
  color: var(--ink);
}
.node__centre {                          /* ink disc holding <img src="auda-icon-white.svg" alt=""> */
  display: grid;
  place-items: center;
  inline-size: 56px;
  block-size: 56px;
  border-radius: 50%;
  background: var(--ink);
}
.node__centre img { block-size: 32px; inline-size: auto; }
.node__caption {
  font-family: var(--font-sans);
  font-weight: var(--weight-body);
  font-size: var(--text-body-18-size);
  line-height: var(--text-body-18-lh);
  color: var(--ink);
}
```

In SVG, draw the dashed links of an illustration as `stroke: var(--ink); stroke-width: 4; stroke-dasharray: 28 20` (p. 25 at scale 1:1), and the connectors of a layered diagram as `stroke-width: 1.75; stroke-dasharray: 6 6` (*derived*).
