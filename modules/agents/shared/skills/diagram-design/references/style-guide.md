# Style guide

Single source of truth for the Typst diagram design system. Every diagram draws
from these semantic roles, not from ad-hoc colors or sizes. If the target zettel
already defines tokens, reuse the zettel's values under the same semantic names;
this file is the default for a new diagram module.

The palette is adapted from `cathrynlavery/diagram-design` for Typst pages. The
paper token is white so diagrams sit directly on the zettel page; secondary
fills are cool neutral greys rather than a second hue.

---

## Tokens

```typst
#let paper = rgb("#ffffff")
#let ink = rgb("#2d3142")
#let muted = rgb("#4f5d75")
#let soft = rgb("#5a6580")
#let rule = ink.transparentize(88%)
#let rule-solid = rgb("#bfc0c0")
#let accent = rgb("#bf4520")
#let accent-tint = rgb("#f9ece8")
#let link-blue = rgb("#2e5aa8")

#let store-fill = rgb("#f4f5f7")
#let ext-fill = rgb("#f8f8fa")
#let ext-stroke = rgb("#c0c2c9")
#let zone-fill = rgb("#fafafb")
#let zone-stroke = rgb("#d9dce2")
#let opt-stroke = rgb("#ced1d8")

#let font-sans = ("IBM Plex Sans", "Liberation Sans", "DejaVu Sans")
#let font-mono = ("IBM Plex Mono", "DejaVu Sans Mono")
```

| Role | Value | Purpose |
|---|---|---|
| `paper` | `#ffffff` | Page background, default node fill |
| `ink` | `#2d3142` | Primary text, primary stroke |
| `muted` | `#4f5d75` | Secondary text, default arrow stroke |
| `soft` | `#5a6580` | Sublabels, boundary labels, default arrow labels |
| `rule` | `ink` at 12% opacity | Hairline dividers and table rules |
| `rule-solid` | `#bfc0c0` | Stronger borders, baselines, boundary rules |
| `accent` | `#bf4520` | Focal elements only, 1–2 max |
| `accent-tint` | `#f9ece8` | Fill behind accent-bordered focal boxes |
| `link-blue` | `#2e5aa8` | HTTP/API calls, external/system arrows |
| `store-fill` | `#f4f5f7` | State, storage, queue, and data-store nodes |
| `ext-fill` | `#f8f8fa` | External systems and out-of-process nodes |
| `ext-stroke` | `#c0c2c9` | External node stroke |
| `zone-fill` | `#fafafb` | Zone/container background |
| `zone-stroke` | `#d9dce2` | Zone/container hairline stroke |
| `opt-stroke` | `#ced1d8` | Optional/dashed node stroke |

### Contrast contract

- Regular text, including `soft`, `link-blue`, or `accent` used as text, needs
  at least 4.5:1 contrast against its actual background.
- Essential non-text marks — arrows, borders, data marks — need at least 3:1
  against the adjacent surface.
- `rule`, `zone-fill`, and translucent tints have no minimum, but they may
  never be the only carrier of meaning. Pair them with text, dash, or shape.
- A token used in several roles must pass the strictest role. Do not use very
  light text just because the color is usually a stroke.
- `accent` is a single color. Do not add a second accent hue, a rainbow series
  palette, or a semantic traffic-light system. If a chart genuinely needs
  multiple series, use a small desaturated set and keep `accent` for the focal
  series only.

---

## Typography

Typst roles:

```typst
#let arrow-lbl(txt, color: soft) = text(
  font: font-mono,
  size: 6.5pt,
  weight: "medium",
  tracking: 0.05em,
  fill: color,
  upper(txt),
)

#let zone-lbl(txt, color: soft) = text(
  font: font-mono,
  size: 6.8pt,
  weight: "semibold",
  tracking: 0.13em,
  fill: color,
  upper(txt),
)
```

| Role | Family | Size | Weight | Use |
|---|---|---|---|---|
| `node-name` | IBM Plex Sans | 8.5pt | semibold | Human-readable node names |
| `sublabel` | IBM Plex Mono | 6.8pt | regular | Ports, protocols, URLs, field types, short keys |
| `arrow-label` | IBM Plex Mono | 6.5pt | medium, tracked 0.05em, uppercase | Arrow annotations, ≤14 characters |
| `zone-label` | IBM Plex Mono | 6.8pt | semibold, tracked 0.13em, uppercase | Zone eyebrows, layer indices |
| `callout` | IBM Plex Sans | 7.5pt | regular, italic optional | 1–2 short asides only |

Rules:

- Use at most two families inside a diagram: Plex Sans for names, Plex Mono for
  technical values and labels. Never JetBrains Mono.
- Mono is for technical content, not as a blanket "developer" font. Human names
  stay in the sans family.
- Minimum effective size is about 6.4pt. If a diagram only fits by shrinking
  text or scaling `fit-diagram()` below roughly 0.8×, remove content or split.
- Do not add a title inside the diagram. The zettel heading and `figure`
  caption own the title and explanation.
- Keep node names short. One concise sublabel at most; no middot chains, no
  stacked badges, no "name · role · version · env" strings.

---

## Node treatments

Define node styles once in the diagram module and use semantic roles:

| Role | Fill | Stroke | Use |
|---|---|---|---|
| `focal` | `accent-tint` | `1.1pt + accent` | 1–2 elements the reader must notice |
| `backend` | `paper` | `1pt + ink` | Default service, process, step |
| `store` | `store-fill` | `0.9pt + muted` | State, database, queue, cache, memory |
| `external` | `ext-fill` | `0.9pt + ext-stroke` | External system, OS boundary, third party |
| `optional` | `zone-fill` | `0.85pt` dashed `opt-stroke` | Optional, async, or passive element |
| `zone` | `zone-fill` | `0.95pt + zone-stroke` | Grouping container; corner radius 8pt |
| `accent-zone` | `accent-tint` | `1.1pt + accent` | One focal zone, only when the zone itself is focal |

Security/trust boundaries may use a dashed `accent.transparentize(50%)` stroke
when the boundary is the point of the diagram. Do not use it as generic
decoration.

All nodes use `corner-radius: 6pt` (containers/rings 8pt, small tags 2–4pt).
No pills, no radius above 8pt, no shadows or glows.

---

## Geometry and spacing

Typst/fletcher does not need the upstream 4px web grid, but it keeps the same
discipline: a small fixed scale, integer grid placement, and no arbitrary
one-off values.

| Token | Value | Use |
|---|---|---|
| `stroke-thin` | 0.8–0.85pt | Optional nodes, tags, hairlines |
| `stroke-default` | 0.9–1pt | Most nodes and connectors |
| `stroke-strong` | 1.1pt | Focal node/connector |
| `radius-sm` | 4pt | Small inner boxes, tags |
| `radius-md` | 6pt | Node boxes |
| `radius-lg` | 8pt | Zones, rings, nested containers |
| `node-inset` | 6–7pt | Standard node padding |
| `zone-inset` | 8–12pt | Container padding |
| `spacing` | `(8–14mm, 9–14mm)` | Fletcher column/row gutters |

Practical rules:

- Use integer fletcher grid coordinates `(x, y)` for nodes. Reserve empty grid
  cells where connectors need to route.
- Pick from a small set of node widths (for example 2.6, 2.8, 3.1, 3.5, 3.8cm).
  Use at most two widths in one diagram unless contents genuinely require more.
- Keep gutter spacing consistent between peers. Uneven gaps make a diagram look
  accidental.
- Place edges with explicit anchors or waypoints; avoid hand-tuned fractional
  coordinates except for small header/label placements or explicit route
  points.
- Zones use `layer: -1` (inner) and `layer: -2` (outer) so they paint behind
  nodes and connectors.

---

## Customization

- **Existing zettel:** reuse its local tokens/helpers first. Do not fork values
  for one diagram.
- **New diagram family:** copy the starter template into the zettel's diagram
  module (or a note-local token module shared by that zettel's diagrams) and
  change the token block there.
- **New palette requested by the user:** change the semantic token values while
  keeping the roles and constraints — one accent, neutral ink/paper, contrast
  floor, at most two font families. Re-check the rendered preview.
