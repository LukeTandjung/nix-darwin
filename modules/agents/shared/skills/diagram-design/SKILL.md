---
name: diagram-design
description: Design and draw editorial technical diagrams for Typst zettels using fletcher. Use when deciding whether a zettel needs a diagram, choosing a diagram type or semantic pattern, drafting or revising a Typst diagram under assets/diagrams, or applying the vault's diagram tokens, connector rules, complexity budgets, and render-and-look review. Adapted from cathrynlavery/diagram-design for Typst instead of HTML/SVG.
compatibility: Requires Typst 0.13+ (tested on 0.15.1), the @preview/fletcher 0.5.8 package, and a PDF/PNG renderer for visual review. Zettel work targets ~/Documents/vault.
license: MIT
metadata:
  author: Luke T
  upstream: cathrynlavery/diagram-design
---

# Diagram Design (Typst zettels)

Adapted from `cathrynlavery/diagram-design` for Typst. This skill keeps the
upstream editorial principles — deletion, a restrained palette, one focal
accent, semantic-pattern selection, strict connector geometry, and complexity
budgets — and replaces the HTML/SVG output layer with Typst and fletcher.

Use fletcher for node-and-edge diagrams. Use Typst `grid`/`stack`/`box` for
pure containment, and cetz or a purpose-built package such as `syntree` when
another Typst package is clearly the better tool. Output is Typst source inside
a zettel, not standalone HTML/SVG or Mermaid.

Reference map:

- [Style guide](references/style-guide.md) — tokens, typography, node treatments
- [Fletcher patterns](references/fletcher-patterns.md) — helpers, API, geometry rules, preview recipe
- [Type guide](references/type-guide.md) — selection table and Typst layout recipes
- [Semantic patterns](references/semantic-patterns.md) — behavior-first selection
- [Layout budget](references/layout-budget.md) — limits, spacing, zoning
- [Drawing checklist](references/drawing-checklist.md) — taste gate
- [Starter template](assets/template.typ) — copyable tokens and helpers

---

## 0. Workflow

1. **Read the zettel before drawing.** Open `zettels/<id>/main.typ` and inspect
   existing diagrams under `assets/diagrams/` (or `assets/typst-diagrams/` if
   that zettel uses it). Reuse the zettel's tokens, helper functions, naming,
   and figure/label convention. Do not introduce a second design system.
2. **Decide whether a diagram earns its space.** A reader must learn more from
   the visual than from prose, a table, or a list. If not, do not draw it.
3. **Choose a semantic pattern first, then a visual type.** When behavior,
   state, enforcement, risk, or dependency is load-bearing, open
   [semantic-patterns.md](references/semantic-patterns.md), pick one primary
   pattern, and use its nearest type. Otherwise choose directly from
   [type-guide.md](references/type-guide.md). Read only the recipe you need.
4. **State the plan in one line** before drawing: chosen type (and pattern, if
   any), focal element(s), and anything the budget forces out. Proceed without
   waiting for approval unless the brief is genuinely ambiguous.
5. **Draw in Typst.** Create `assets/diagrams/<slug>.typ` (or the zettel's
   established asset folder) and export a function that returns content. Copy
   the [starter template](assets/template.typ) only when the zettel has no
   local tokens/helpers to reuse.
6. **Compile a scratch preview and look at it.** Use the preview recipe in
   [Fletcher patterns](references/fletcher-patterns.md#preview-and-verify).
   Fix defects by restructuring, merging, rerouting, shortening, or splitting —
   never by shrinking type below the ramp.
7. **Integrate and compile the real zettel.** Wrap the diagram in the zettel's
   normal `#figure(...)` form with a content caption, compile `main.typ`, and
   check the rendered page.
8. **Run the [taste gate](references/drawing-checklist.md)** before delivery.

---

## 1. Philosophy

**The highest-quality move is usually deletion.**

- Every node represents a distinct idea. Merge nodes that always travel
  together.
- Every connector carries information. If layout already makes the relationship
  obvious, remove the line.
- `accent` is editorial, not a warning flag. Use it on **1–2 focal elements**
  per diagram. Using it on five nodes erases the signal.
- Target density is **4/10**: technically complete, not a diagram that needs a
  guide. Above nine nodes, split into an overview and a detail diagram.
- Node labels are a short name plus at most one concise sublabel. Avoid badge
  noise, middot chains, and unlabeled numbers.
- For a diagram of real code or a real system, every component and arrow needs
  evidence in the source. Do not invent infrastructure to fill a layout.
- If a table, paragraph, or list communicates the same thing, use that instead.

---

## 2. Selection: semantic pattern, then visual type

For behavior, state, enforcement, risk, or investigation dependency, load
[semantic-patterns.md](references/semantic-patterns.md) and choose one primary
pattern before choosing a layout. Otherwise pick a type directly from
[type-guide.md](references/type-guide.md).

Rules of thumb:

- If a three-column table communicates the same thing, pick the table.
- If two types seem useful, pick the dominant axis. A semantic pattern may add
  behavior-specific primitives, not a second layout grammar.
- If the content exceeds the [complexity budget](references/layout-budget.md),
  split it into an overview and a detail figure.
- If you are redrawing a source figure, preserve every source label and
  relationship; report any intentional merge or omission.

---

## 3. Design system

The [style guide](references/style-guide.md) is the single source of truth for
colors, typography, node treatments, and geometry. If the target zettel already
defines tokens, reuse those names and values instead of copying the defaults.

### Semantic roles

| Role | Purpose |
|---|---|
| `paper`, `paper-2` | Page surface and zone fills |
| `ink` | Primary text and strokes |
| `muted`, `soft` | Secondary text, default arrows, sublabels |
| `rule`, `rule-solid` | Hairline borders and baselines |
| `accent`, `accent-tint` | 1–2 focal elements per diagram |
| `link-blue` | HTTP/API calls and external arrows |
| `store-fill`, `ext-fill`, `zone-fill` | Semantic node and zone treatments |

**Focal rule:** `accent` goes on 1–2 elements maximum. Everything else uses
`ink`, `muted`, `soft`, or a neutral fill. If you want to accent four things,
you have not decided what is focal.

**Node treatments** (see the style guide for exact Typst values): focal,
backend/API, store/state, external, optional/async, and zone containers. Keep
one treatment consistent throughout a diagram.

**Typography:** IBM Plex Sans for node names; IBM Plex Mono for technical
sublabels, arrow labels, and zone eyebrows. No JetBrains Mono. No serif title
inside the diagram — the zettel heading and figure caption own the title.

**Hard constraints:** no shadows, no glows, no gradients, no rainbow palettes,
no pill-shaped badges, and no pure decoration. Color must never be the only
carrier of meaning; pair it with text, dash, or shape.

---

## 4. Draw with Fletcher

Read [Fletcher patterns](references/fletcher-patterns.md) before writing a new
diagram module. The [starter template](assets/template.typ) provides tested
helpers (`fit-diagram`, `snode`, `arrow-lbl`, `zone-lbl`, `nested-ring`); the
reference covers the API notes, geometry rules, and worked examples.

### Mandatory connector rules

These are non-negotiable. The [drawing checklist](references/drawing-checklist.md)
verifies each one.

1. **Orthogonal only.** Keep connected nodes on a shared row or column when
   possible. For off-axis routes, give `edge()` explicit waypoints that share
   x/y coordinates. Never draw a diagonal direct edge between off-axis nodes.
   Use `edge-corner-radius: 6pt` (4pt minimum in tight layouts).
2. **Label gap.** Every arrow label sits beside its segment with a visible gap,
   using `label-side: left` or `right` and `label-sep: 5pt` (adjust 4–8pt for
   room). Never place a label on top of its own line. If a label crosses a zone
   fill or another element, set the matching `label-fill`.
3. **No overlapping connectors.** Never stack parallel strokes. Use fletcher
   `shift` to separate parallel routes by at least 8–12pt, or restructure the
   layout. If a single crossing is truly unavoidable, use fletcher's crossing
   support so one line visibly hops the other.
4. **Fan the attach points.** When several connectors leave the same edge, give
   each its own anchor (`<node>.east`, `<node>.north-east`, explicit waypoint,
   etc.) or spread attach points along the edge with at least 8–12pt between
   them. No two connectors may share a single point on a box.
5. **Never transit behind a non-endpoint node.** Reroute around intervening
   boxes. If geometry makes transit unavoidable, draw that segment dashed and
   put the label at the visible end, with no marker on the intervening node.
6. **Labels must not overlap nodes.** Choose `label-pos` on a segment that runs
   through open space. A label mask inside a zone is fine; a mask colliding
   with a node is not.

Additional fletcher rules:

- Use `node(enclose: (...), layer: -1)` (and `-2` for outer rings) for zone
  containers so they paint behind contents. Do not fake containment with
  nested blocks inside a fletcher grid unless the whole diagram is block-based
  (`nested-ring`).
- `fit-diagram()` scales a wide diagram down to the column width. Do not shrink
  type sizes to make a diagram fit; remove content or split instead.
- Keep arrow labels short: at most 14 characters, uppercase via `arrow-lbl()`.
- Draw every connector between a real source and a real target. A connector
  must not end in empty space.

---

## 5. Complexity and spacing

Structural geometry follows a small fixed scale — fletcher grid coordinates for
placement, a consistent set of node widths, and 4-based radii/insets. The full
rules and per-type budgets are in [layout-budget.md](references/layout-budget.md).

Universal limits per diagram:

| Limit | Rule |
|---|---|
| Max nodes | 9 |
| Max arrows / transitions | 12 |
| Max accent elements | 2 |
| Max annotation callouts | 2 |
| Target density | 4/10 |

If you exceed a limit, split into overview + detail or delete detail. Zoning
(labeled `zone-fill` containers) is mandatory when a faithful redraw of a
source diagram must carry more than 9 nodes; split above 24. Never ship an
unzoned 20-node canvas.

---

## 6. Integrate into a zettel

Default diagram module location:

```text
zettels/<zettel-id>/assets/diagrams/<slug>.typ
```

Some existing zettels use `assets/typst-diagrams/`; match the zettel you are
editing. Export a function returning content, for example:

```typst
// assets/diagrams/query-path.typ
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
// tokens and helpers (reuse the zettel's module, or copy from the starter)

#let query-path-diagram() = fit-diagram({
  diagram(
    spacing: (10mm, 12mm),
    edge-stroke: 1pt + muted,
    edge-corner-radius: 6pt,
    mark-scale: 85%,
    // nodes, zones, edges
  )
})
```

Import and place it using the zettel's figure convention:

```typst
// main.typ
#import "assets/diagrams/query-path.typ": query-path-diagram

#figure(
  kind: image,
  query-path-diagram(),
  caption: [
    One sentence describing what the diagram shows. Describe the content, not
    the geometry.
  ],
) <fig:query-path>
```

If existing diagram modules in the zettel return a `figure(...)` themselves
(some use a note-local `attach-label(caption: ..., label: ...)` helper), match
that pattern and do not wrap a second figure around it. If the zettel labels
figures, attach a stable label; if not, omit it.

Keep diagram assets owned by their zettel. Do not edit unrelated diagrams or
move them into a shared template. If the direction or labels come from a
source diagram or notebook page, preserve the source terminology and compare
the rendered result against the source.

---

## 7. Preview and verify

### Render-and-look is part of drawing

Compile a scratch preview, open the image, and inspect it at real size before
delivery. Full commands are in
[Fletcher patterns § Preview and verify](references/fletcher-patterns.md#preview-and-verify).
Check for:

- clipped or overlapping text;
- a label away from its own connector, or sitting on the line;
- a connector crossing a box it does not attach to, or ending in empty space;
- stacked or converging connectors;
- uneven gaps between peers, or a dense cluster beside an empty band;
- content cut at the page/figure edge;
- text below the type floor, or three different node widths when two would do;
- zones whose labels are masked wrongly or whose hierarchy is unclear.

Name at least one defect, or state why each item does not apply. Fix by
restructuring, omitting, rerouting, shortening labels, or splitting. Never
"fix" by shrinking type below the ramp.

After integrating, compile the actual zettel (`main.typ`) and inspect the page
containing the figure, plus adjacent pages if pagination may have shifted.

If no renderer is available, say so; do not claim visual verification.

---

## 8. Anti-patterns

| Anti-pattern | Why it fails |
|---|---|
| Shadows, glows, gradients, cyan/purple "tech" palette | Decoration substitutes for design decisions |
| `corner-radius` above 8pt / pill badges | Softens the editorial register and wastes space |
| Accent on every "important" node | No element is focal |
| Diagonal spaghetti or automatic off-axis edges | Connections become hard to trace |
| Arrow labels on the line, or overlapping labels | The line disappears and attribution is ambiguous |
| Parallel connectors sharing one stroke | Two relationships read as one |
| Transit lines behind unrelated boxes | Implies a connection or interaction that is not real |
| Badges, chips, icons without a semantic job | Noise crowds the information |
| Ten or more unzoned nodes | Becomes a wiring diagram, not a schematic |
| Generic placeholders ("Service A", "Step 1") | The diagram teaches nothing |
| Miniature text to force a fit | Illegible at zettel size; split or delete instead |
| Caption narrating geometry ("boxes across the top") | Wastes the caption; state the meaning |
| Legend for obvious shapes, or missing legend for non-obvious line styles | Reader cannot decode the visual language |
| Drawing a list of attributes as boxes | A table is the right tool |

---

## 9. Reference details

- **Tokens and type ramp:** [style-guide.md](references/style-guide.md)
- **Fletcher API, helpers, routes, labels, preview recipe:** [fletcher-patterns.md](references/fletcher-patterns.md)
- **What type to use and how to lay it out in Typst:** [type-guide.md](references/type-guide.md)
- **Behavioral patterns:** [semantic-patterns.md](references/semantic-patterns.md)
- **Budgets, spacing, zoning, legend:** [layout-budget.md](references/layout-budget.md)
- **Final checklist:** [drawing-checklist.md](references/drawing-checklist.md)

The upstream skill is MIT licensed; see `DIAGRAM-DESIGN-UPSTREAM.md` and
`DIAGRAM-DESIGN-LICENSE` beside this skill directory.
