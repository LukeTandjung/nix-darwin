# Layout, budgets, and zoning

Routed from SKILL.md. This file holds the universal limits, per-type budgets,
spacing rules, zoning, and legend guidance for Typst zettel diagrams.

---

## Universal complexity budget

| Limit | Rule |
|---|---|
| Max nodes | 9 |
| Max arrows / transitions | 12 |
| Max accent elements | 2 |
| Max annotation callouts | 2 |
| Target density | 4/10 |

These apply to every type. A semantic pattern's budget can only tighten them.
If you exceed a limit, split into an overview and a detail diagram, or delete
non-essential elements. A diagram is not done when everything is added; it is
done when nothing can be removed.

---

## Per-type budgets

| Type | Limit |
|---|---|
| Architecture | ≤3 zones, ≤9 nodes, ≤12 paths |
| Architecture delta | ≤8 components, ≤10 relationships, ≤8 ledger entries |
| Sequence | ≤5 lifelines, ≤12 messages; ≤1 combined fragment (2 only if each is single-region `opt`/`loop`); ≤2 `alt` regions; nesting ≤1 |
| State machine | ≤9 states, ≤12 transitions |
| ER / data model | ≤8 entities |
| Steps | ≤7 stages, exactly 1 focal stage |
| Timeline | ≤9 events, ≤8 spans, ≤6 sub-events, ≤2 breaks |
| Swimlane | ≤5 lanes |
| Nested | ≤6 nesting levels |
| Tree | depth ≤4, ≤5 children per level |
| Org chart | depth ≤4, ≤12 nodes |
| Layer stack | ≤6 layers |
| Quadrant | ≤12 items |
| Radar | ≤5 axes, ≤5 series, ≤1 focal series |
| Polar | ≤8 categories, ≤1 series |
| Venn | ≤3 circles |
| Pyramid / funnel | ≤6 layers |
| Bar chart | ≤8 bars |
| Waterfall | ≤8 bars including totals, ≤1 subtotal |
| Treemap | ≤8 cells |
| Line chart | ≤5 series |
| Heatmap | ≤8 × 8 cells is a practical ceiling; use a table above that |
| Gantt | ≤12 tasks |
| Scatter plot | ≤30 points |
| Dashboard / process | ≤6 stages, ≤12 flows |
| High-level | ≤3 tiers / ≤9 components |
| Medallion | ≤4 tiers, ≤9 nodes |
| Sankey | ≤3 stages, ≤8 nodes, ≤12 flows |
| Fishbone | ≤6 bones, ≤3 sub-causes each |
| Dependency graph | ≤9 nodes, ≤14 edges, ≤4 ranks, ≤1 cycle |
| Deployment | ≤3 zones, ≤6 nodes, ≤8 paths, ≤9 artifacts |
| Packet structure | ≤6 rows, ≤9 field cells, one bit scale |
| UML class | ≤7 classes, ≤8 relationships, ≤5 members per compartment |
| Database schema | ≤5 tables, ≤8 shown columns per table, ≤6 FKs |
| Requirement traceability | ≤6 rows, ≤1 primary design link per row, ≤1 verification link per row |
| Event modeling | ≤6 stages, ≤1 command/event/read-model per stage, 2 accent uses |
| Schedule network | ≤8 tasks, ≤12 precedence links, ≤5 ranks |
| Procedure chart | ≤12 steps, ≤24 activities, ≤6 handoffs, 2 accent elements |
| Unit grid | 100 equal cells (10 × 10), one count, ≤1 focal completed cell |
| Kanban | ≤5 columns, ≤12 cards total, ≤4 per column |
| User journey | ≤6 stages, ≤3 rows, ≤2 pain markers |
| Service blueprint | ≤6 stages, required customer/frontstage/backstage, optional evidence/support, 1 focal cell |
| Story map | ≤5 activities, ≤3 slices, ≤12 cards |
| Wardley map | ≤9 components, ≤12 links, ≤2 movement arrows |

For a type not listed, apply the universal limits.

---

## Typst spacing system

Use a small fixed scale instead of arbitrary values:

| Category | Allowed values |
|---|---|
| Node widths | 2.6, 2.8, 3.1, 3.5, 3.8cm (pick ≤2 per diagram unless content requires more) |
| Fletcher spacing | `(8–14mm, 9–14mm)` column/row gutters, consistent between peers |
| Node inset | 6–7pt |
| Zone inset | 8–12pt |
| Corner radius | 4pt (small), 6pt (node), 8pt (zone/ring) |
| Stroke | 0.8–0.85pt thin, 0.9–1pt default, 1.1pt focal |
| Grid coordinates | Integers for nodes; reserve empty cells for routes; fractional values only for deliberate route waypoints/header placement |

Type sizes follow the role ramp in [style-guide.md](style-guide.md), not the
spacing grid. Do not scale a diagram below ~0.8× just to fit; if the content
needs it, split or cut.

---

## Zoning

When a figure carries more than 9 nodes (only legitimate for a **faithful
redraw** of a source diagram; normal zettel diagrams should split), zoning is
mandatory:

- Every node belongs to one labeled zone, 2–4 zones per diagram.
- Zones use `zone-fill`, a hairline `zone-stroke`, 8pt corner radius, and a
  mono uppercase zone label at top-left (masked with the zone fill).
- Use `layer: -1` for inner zones and `-2` for outer zones in fletcher; keep
  nodes at 0.
- Connector rules never relax. If routes still collide, the diagram is over the
  real ceiling — split it.

**Faithful redraw rules:** preserve every distinct component and relationship;
only exact duplicates may merge. Up to 24 nodes is allowed if zoned; above 24,
produce an overview (zones as nodes) plus one detail diagram per zone. Report
any intentional merge, collapse, or omission in the caption or response.

---

## Legend

- Do not put a legend inside the diagram area. If a symbol or line style is
  genuinely non-obvious (dashed = async, open arrow = return, accent =
  focal path), add a compact horizontal legend below the diagram, separated by
  a hairline `rule`.
- A legend covers only the symbol types actually used and nothing extra. If a
  shape's meaning is already obvious from labels, omit it.
- Never use vertical writing-mode text.
- Prefer a direct label over a legend whenever the direct label fits.

---

## Page composition

A zettel diagram is a figure inside the zettel, not a standalone page:

- No HTML/export chrome, no summary cards, no fake viewBox size presets, no
  title inside the diagram.
- The zettel heading and `#figure(caption: [...])` supply title and context.
- Keep the figure near the prose it explains; caption describes the content and
  takeaway, not the geometry.
- White page + `paper` token means no frame is needed. Only add a frame if the
  zettel already uses framed figures or the diagram must sit on a tinted panel.
