# Fletcher patterns

Fletcher is the primary layout engine for node-and-edge diagrams in zettels.
This reference covers the API you need, the project's geometry rules, and the
preview workflow. Copy the complete helper definitions from
[`assets/template.typ`](../assets/template.typ) into a diagram module (or reuse
the target zettel's local helpers when it already has them).

```typst
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
```

---

## API essentials

### `diagram()`

Set these defaults once on each diagram:

```typst
diagram(
  spacing: (10mm, 12mm),       // (column gap, row gap)
  edge-stroke: 1pt + muted,    // default connector stroke
  edge-corner-radius: 6pt,     // rounded right-angle bends
  mark-scale: 85%,             // arrowhead size
  label-sep: 5pt,              // default label gap
  // ...
)
```

Other useful options: `node-stroke`, `node-fill`, `node-corner-radius`,
`node-inset`, `crossing-fill: paper`, `axes: (ltr, ttb)` (default top-to-bottom
row order).

### `node()`

```typst
node(
  (x, y),                      // integer grid position
  name: <id>,                  // used by edges and anchors
  width: 3.1cm,                // optional fixed width
  height: ...,                 // optional fixed height
  fill: paper,
  stroke: 1pt + ink,
  corner-radius: 6pt,
  inset: 7pt,
  layer: 0,                    // zones use -1 / -2
)[label content]
```

- The label is usually an `align(center)[...]` block with a name and at most
  one sublabel. The template's `snode()` wrapper keeps this consistent.
- Use `enclose: (<hdr>, <a>, <b>)` to make a zone container around named nodes.
  Place a header node at the top-left and give the zone `layer: -1` (or `-2`
  for an outer ring).
- Named anchors such as `<node>.north`, `<node>.east`, `<node>.south`,
  `<node>.west` resolve to edge midpoints. Use them when edges need to leave a
  specific edge.

### `edge()`

```typst
edge(
  <a>, <b>,                    // node names or coordinates
  "->",                        // marks: "->", "<->", or "-->" for a dashed arrow
  label: arrow-lbl("REQUEST"),
  label-side: right,           // left / right / center
  label-pos: 0.5,              // fraction along the edge or (segment, fraction)
  label-sep: 5pt,
  label-fill: paper,           // when the label crosses a zone fill
  stroke: 1pt + muted,
  shift: 0pt,                  // offset parallel routes
  bend: 0deg,                  // arcs/paths, when needed
  crossing: true,              // give a single crossing a visible hop
)
```

- A `"-->"` mark string draws a dashed arrow; `stroke: (paint: muted, thickness: 1pt, dash: (5pt, 4pt))` gives explicit dash control.
- For explicit orthogonal routes, pass waypoints between the endpoints:
  `edge(<a.east>, (2.4, 1), (2.4, 3), <b.north>, "->", ...)`. Waypoints share
  the diagram's coordinate system; choose coordinates that share x or y with
  the adjacent segment.
- For parallel edges between the same nodes, offset with `shift: -14pt` (or
  separate them in the layout). Do not stack strokes.
- For a self-loop, use a small explicit waypoint loop or a `bend`/`loop-angle`
  arc; keep the label beside the loop, not on it.

---

## Helpers in the starter template

`assets/template.typ` defines the tested versions of:

- `fit-diagram(body, fit: true)` — scales a wide diagram to the zettel column
  width without changing its internal proportions; sets the body font and
  `paper`/`ink` defaults.
- `snode(pos, name, title, sub: none, role: "backend", width: 3.2cm)` — creates
  a semantic node with one title and optional one sublabel. `role` is one of
  `focal`, `backend`, `store`, `external`, `optional`.
- `arrow-lbl(txt, color: soft)` — uppercase mono arrow label at the role size.
- `zone-lbl(txt, color: soft)` — uppercase tracked mono zone eyebrow.
- `nested-ring(label, cue: none, body, ...)` — Typst block/place containment
  ring for pure containment diagrams; use it when the whole figure is nested
  scope rather than an edge graph.

Keep names and typography from these helpers unless the zettel already defines
an equivalent. Do not create a second node helper in the same module.

---

## Mandatory connector rules

These six rules are non-negotiable; the [drawing checklist](drawing-checklist.md)
checks each one.

1. **Orthogonal only.** Connected nodes should sit in the same row or column.
   For off-axis routes, add explicit waypoints sharing x/y with adjacent
   segments. Never emit a diagonal direct edge between off-axis nodes. Set
   `edge-corner-radius: 6pt` (4pt minimum in tight layouts).
2. **Label gap.** Use `label-side: left` or `right` with `label-sep: 5pt`
   (range 4–8pt). Labels sit beside the connector, never on top of it. Keep
   labels ≤14 characters and uppercase through `arrow-lbl()`.
3. **No overlapping connectors.** Offset parallel routes with `shift` by at
   least 8–12pt, or restructure. If a single crossing is unavoidable, use
   fletcher's `crossing: true` hop so one line visibly passes over the other.
4. **Fan the attach points.** When N connectors leave one edge, use distinct
   anchors or explicit waypoints spread along the edge with ≥8–12pt between
   them. No two connectors share the same point on a node.
5. **No transit behind a non-endpoint node.** Reroute. If geometry makes a
   direct orthogonal path unavoidable, draw that segment dashed and put the
   label at the visible end, with no marker on the intervening node.
6. **Labels must not overlap nodes.** Pick a `label-pos` on an open segment.
   A label mask inside a zone is fine; a mask colliding with a node is not.
   Use `label-fill` matching the surface (`paper` or the zone fill) when a
   label crosses a filled region.

### Good routes vs. bad routes

```typst
// Good: same row, straight horizontal edge.
edge(<client>, <api>, "->", label: arrow-lbl("HTTPS"), label-side: right, label-sep: 5pt)

// Good: off-axis route through explicit x/y-aligned waypoints.
edge(<api.east>, (3.0, 0), (3.0, 2), <db.north>, "->",
  label: arrow-lbl("QUERY"), label-side: left, label-sep: 5pt)

// Bad: relies on a diagonal edge between off-axis nodes.
edge(<api>, <db>, "->")

// Bad: two relationships drawn on the same stroke.
edge(<a>, <b>, "->", label: arrow-lbl("READ"))
edge(<a>, <b>, "->", label: arrow-lbl("WRITE"))

// Good: separate parallel routes.
edge(<a>, <b>, "->", shift: -12pt, label: arrow-lbl("READ"), label-side: left)
edge(<a>, <b>, "->", shift: 12pt, label: arrow-lbl("WRITE"), label-side: right)
```

### Zones and layering

```typst
node((0, 0), align(left)[#zone-lbl("NODE PROCESS")], stroke: none, inset: 2pt, name: <zone-hdr>)
snode((0, 1), <js>, "server.listen()", sub: "port 3000", role: "store", width: 2.8cm)
snode((1, 1), <host>, "Node & libuv", sub: "native bindings", role: "focal", width: 3.0cm)

node(
  enclose: (<zone-hdr>, <js>, <host>),
  name: <node-proc>,
  fill: zone-fill,
  stroke: 0.95pt + zone-stroke,
  corner-radius: 8pt,
  inset: 10pt,
  layer: -1,
)
```

- Header nodes use `stroke: none`, `inset: 2pt`, and `zone-lbl()`.
- Outer zones use `layer: -2`, inner zones `-1`; ordinary nodes stay at 0.
- Accent a zone only when the boundary itself is the focal idea; otherwise keep
  zone strokes neutral.

### Nested containment

For pure containment (OS process → runtime → engine, trust boundaries, scope
rings), use `nested-ring()` from the template. It places the label on a
paper-colored mask over the ring border and keeps padding consistent. Give at
most one inner ring the accent treatment.

---

## Card-like nodes (ER, UML class, database schema)

For entities or classes, use a single fletcher node whose label is a small
`block`/`grid` with a header band and rows. Keep row heights consistent so
connectors can attach predictably.

```typst
node((0, 0), name: <order>, width: 4.2cm, fill: paper, stroke: 0.9pt + ink,
  corner-radius: 6pt, inset: 0pt)[
  #block(width: 100%, inset: (x: 8pt, y: 5pt))[
    #text(font: font-sans, size: 8.5pt, weight: "semibold")[Order]
  ]
  #line(length: 100%, stroke: 0.5pt + rule)
  #block(width: 100%, inset: (x: 8pt, y: 6pt))[
    #text(font: font-mono, size: 6.8pt)[\#id: uuid] \
    #text(font: font-mono, size: 6.8pt)[\#customer_id: uuid]
  ]
]
```

Attach relationship edges to `.east`/`.west`/`.north`/`.south` anchors and put
cardinality labels near the entity edge (using `label-pos` or a short separate
label). Do not use a tiny table plus a separate box; the card is the node.

---

## Preview and verify

Create a scratch wrapper in a temporary directory, compile it to PNG, and open
the image with your file-reading tool. Do not leave preview files in the vault.

```bash
vault="$HOME/Documents/vault"
zettel="$vault/zettels/<zettel-id>"
fn="<diagram-function-name>"
scratch="$(mktemp -d)"

cat > "$scratch/preview.typ" <<EOF
#import "$zettel/assets/diagrams/<slug>.typ": $fn
#set page(width: 180mm, height: auto, margin: 8mm)
#set text(font: ("IBM Plex Sans", "Liberation Sans", "DejaVu Sans"), size: 9pt)
#$fn()
EOF

typst compile --root / "$scratch/preview.typ" "$scratch/preview.png" --format png --ppi 144
```

Then inspect `$scratch/preview.png`. For the integrated zettel, compile the real
document and rasterize the affected pages:

```bash
typst compile --root "$vault" "$zettel/main.typ" "$scratch/zettel.pdf"
pdftoppm -png -r 150 "$scratch/zettel.pdf" "$scratch/page"
```

Clean up the scratch directory after inspection. If the preview function is
named differently or lives under `assets/typst-diagrams/`, adjust the import
path; keep the same workflow.

Look for clipped/overlapping text, labels detached from their connectors,
connectors crossing unrelated boxes or ending in space, stacked connectors,
uneven gaps, dense clusters beside empty bands, content cut at an edge, and
text below the type floor. Name at least one defect or explain why each item
does not apply. Fix by restructuring, deleting, rerouting, shortening, or
splitting — never by shrinking type.
