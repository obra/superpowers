# States without colour

Rules first. Token names are in `tokens.css`. The checker is `contrast-check.mjs`. The guidelines 1.0 show three kinds of link and nothing else about states, forms or controls, so everything else here is *derived*. The expression is black and white and the secondary palette is reserved for illustrations and data, so every state must read without colour. The red and green ramps are never a signal on their own.

## Hard rules

1. Every state change is carried by shape, text or an icon, never by colour alone.
2. A link is recognisable without colour: an arrow link (Semibold with "→"), a dotted underline, or a plain underline in running text. Bare nav labels in the header row are the one exception.
3. Focus uses `:focus-visible` and the two-tone ring below. Never `outline: none` without that ring in its place.
4. A sticky header never covers the focused element.
5. Hover and active never lower the contrast of focus or selected marks.
6. Disabled gets a dashed border and stays readable. Inside diagrams a dashed outline means something else, see `diagrams.md`.
7. Errors and success use text, an icon and a border change. Forms with errors get an error summary.

## Links

| State | Treatment |
|---|---|
| Arrow link ("Learn more →", "Register now →") | Geist Semibold in `--ink` (white on a dark band) followed by "→", no underline. From the guidelines' web pages |
| Dotted link ("Sign in", "Get access", "View all →") | Geist Regular with the dotted underline (`.dot-b`, `corporate-id.md`). From the guidelines' web pages |
| Nav label ("Platform", "Solutions") | Geist Regular in `--ink`, no underline. From the guidelines' web pages |
| Body link | `--ink` text, `text-decoration: underline`, `text-underline-offset: 0.2em` (*derived*) |
| Hover, arrow link | the arrow moves `--space-4` to the right, or a 1px underline appears (*derived*) |
| Hover, dotted link | dots become a solid `--ink` line of the dot diameter (*derived*) |
| Hover, body link | underline thickness goes from 1px to 2px (*derived*) |
| Current page | `aria-current="page"`, solid `--ink` line under the link at `--frame-inner-stroke` (*derived*) |

## Focus

Two-tone ring: an `--ink` outline with a `--surface` ring outside it. Whatever the ground, one of the two colours contrasts with it.

```css
:focus-visible {
  outline: 2px solid var(--ink);
  outline-offset: 0;
  box-shadow: 0 0 0 4px var(--surface);  /* white band from 2px to 4px outside the element */
}
html { scroll-padding-top: var(--header-height); }  /* sticky header height, set by the page (derived) */
```

- Set `--header-height` to the sticky header's real height, plus `--space-8` (*derived*), so focused and scrolled-to elements land below it.
- Any other pinned block (a chart key, an axis) must fit on one line where it is pinned. If it wraps to several lines on phones, unpin it there (`position: static` below the breakpoint): a fixed offset cannot keep focused rows clear of a block whose height changes.
- Hover styles that set `box-shadow` replace the ring's white band. When hover and focus apply together, keep both: `:hover:focus-visible { box-shadow: <hover shadow>, 0 0 0 4px var(--surface); }`.
- Check the ring on every ground it sits on: run `node contrast-check.mjs <ring> <ground> --focus` for both `ink` and `surface`. At least one must pass.

| Ground | `ink` ring | `surface` ring | Result |
|---|---|---|---|
| `surface` | 16.88:1 PASS | 1.00:1 FAIL | passes on ink |
| `surface-subtle` | 15.21:1 PASS | 1.10:1 FAIL | passes on ink |
| `green-7` | 13.55:1 PASS | 1.24:1 FAIL | passes on ink |
| `blue-4` | 4.56:1 FAIL (same half) | 3.70:1 PASS | passes on white |
| `blue-3` | 3.23:1 FAIL (same half) | 5.21:1 PASS | passes on white |
| `blue-1` | 1.30:1 FAIL | 12.96:1 PASS | passes on white |
| `ink` | 1.00:1 FAIL | 16.88:1 PASS | passes on white |

Exit code 0 means PASS, 1 means FAIL. If neither ring colour passes on a ground, the ground is wrong. Change the ground, not the ring.

## Hover, active, selected

| State | Treatment |
|---|---|
| Hover, filled control | Fill shifts one ramp step: `--surface` to `--grey-8`, or on a hue ground one step toward the middle (*derived*) |
| Hover, outlined control | Border goes from 1px to 2px `--ink` (*derived*) |
| Active (pressed) | One more step: `--grey-8` to `--grey-7` (*derived*) |
| Selected | A mark, not a tint: an `--ink` bar or border of `--frame-inner-stroke` on the leading or bottom edge, plus `aria-selected` or `aria-current` (*derived*) |

Rerun the checker for the text on every hover and active fill. A step shift may cross the half boundary.

## Disabled

- Use the `disabled` attribute on native controls. Use `aria-disabled="true"` when the control must stay focusable.
- Visible cue: `border: 1px dashed var(--grey-5)` (*derived*). grey-5 is a line, not text: `node contrast-check.mjs grey-5 surface --ui` gives 3.89:1, ui PASS (exit 0). On `surface-subtle` it gives 3.51:1, ui PASS.
- The label stays readable. Use `--text-muted` (5.57:1 on `surface`), never grey-5 or lighter.
- Never show disabled by lowering opacity alone.

## Error and success

| Part | Error | Success |
|---|---|---|
| Text | Message after the label and hint, starting with a visually hidden "Error:" | Message saying what was saved or sent |
| Icon | Error icon before the message, `aria-hidden="true"` | Check icon, `aria-hidden="true"` |
| Border | Field border goes to 2px `--ink`, and a 4px `--ink` bar at the left of the field group (*derived*) | none on the field; the message sits in a bordered panel (*derived*) |
| Linking | `aria-describedby` from the field to the message, `aria-invalid="true"` | `role="status"` on the panel |

- Put an error summary at the top of the form. Give it a heading and one link per error, pointing to its field. Move focus to it on submit.
- Use the same message text in the summary and next to the field.
- Red is optional. If used, `--red-3` passes as a line and as small text on white (5.20:1). It never replaces the text, icon or border.

## Sources

| Source | Used for |
|---|---|
| WCAG 2.2 SC 1.4.1 Use of Color, https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html | Hard rule 1 |
| WCAG 2.2 SC 2.4.7 Focus Visible, https://www.w3.org/WAI/WCAG22/Understanding/focus-visible.html | Never hide focus |
| WCAG 2.2 SC 2.4.11 Focus Not Obscured (Minimum), https://www.w3.org/WAI/WCAG22/Understanding/focus-not-obscured-minimum.html | Sticky header and `scroll-padding-top` |
| WCAG 2.2 SC 2.4.13 Focus Appearance, https://www.w3.org/WAI/WCAG22/Understanding/focus-appearance.html | 2px solid ring, 3:1 change |
| F73, links not visually evident without colour vision, https://www.w3.org/WAI/WCAG22/Techniques/failures/F73 | Underlined links |
| F81, required or error fields identified by colour only, https://www.w3.org/WAI/WCAG22/Techniques/failures/F81 | Error text, icon and border |
| GOV.UK Design System, Error message, https://design-system.service.gov.uk/components/error-message/ | Message placement, hidden "Error:" prefix, error summary |
| Sara Soueidan, "A guide to designing accessible, WCAG-conformant focus indicators", https://www.sarasoueidan.com/blog/focus-indicators/ | Two-tone ring (dark outline plus light `box-shadow` ring), 2px solid outline, keep the focused element visible |
