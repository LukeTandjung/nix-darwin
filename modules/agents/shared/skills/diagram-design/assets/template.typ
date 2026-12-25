// Diagram Design starter template — editorial Typst + Fletcher system for zettels.
// Copy the tokens and helpers into the zettel's diagram module (or a note-local
// shared module) and replace the example diagram. If the zettel already defines
// tokens/helpers, reuse those instead of copying a second system.
//
// Reference: ~/.omp/agent/skills/diagram-design/
// Upstream design principles: cathrynlavery/diagram-design (MIT).

#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge

// ============================================================================
// Design tokens — semantic roles, never inline ad-hoc colors
// ============================================================================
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

// ============================================================================
// Helpers
// ============================================================================

// Scale a wide diagram down to the available column width without changing
// its internal proportions. Sets the diagram body font and ink color.
#let fit-diagram(body, fit: true) = block(
  width: 100%,
  breakable: false,
  {
    set text(font: font-sans, fill: ink)
    if fit {
      layout(avail => {
        let m = measure(body)
        let s = if m.width > 0pt { calc.min(1, avail.width / m.width) } else { 1 }
        align(center, scale(x: s * 100%, y: s * 100%, reflow: true, body))
      })
    } else {
      align(center, body)
    }
  },
)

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

// Clean semantic node: name + single concise sublabel (no middot chains, no badge noise)
#let snode(pos, name, title, sub: none, role: "backend", width: 3.2cm) = {
  let style = if role == "focal" {
    (fill: accent-tint, stroke: 1.1pt + accent)
  } else if role == "store" {
    (fill: store-fill, stroke: 0.9pt + muted)
  } else if role == "external" {
    (fill: ext-fill, stroke: 0.9pt + ext-stroke)
  } else if role == "optional" {
    (fill: zone-fill, stroke: (paint: opt-stroke, thickness: 0.85pt, dash: (4pt, 3pt)))
  } else {
    (fill: paper, stroke: 1pt + ink)
  }

  node(
    pos,
    name: name,
    width: width,
    fill: style.fill,
    stroke: style.stroke,
    corner-radius: 6pt,
    inset: 7pt,
    align(center)[
      #text(font: font-sans, size: 8.5pt, weight: "semibold", fill: ink, title)
      #if sub != none [
        \ #v(2pt)
        #text(font: font-mono, size: 6.8pt, fill: muted, sub)
      ]
    ],
  )
}

// Nested containment ring: top-left eyebrow + optional concise right-aligned cue.
// Use for pure containment diagrams (scope boundaries, trust zones, process rings).
#let nested-ring(
  label,
  cue: none,
  body,
  stroke-paint: muted,
  stroke-width: 0.9pt,
  dash: none,
  fill: paper,
  label-color: soft,
  mask-fill: paper,
  inset: (x: 11pt, top: 14pt, bottom: 10pt),
) = block(
  width: 100%,
  inset: (top: 5pt),
  breakable: false,
  {
    box(
      width: 100%,
      radius: 8pt,
      fill: fill,
      stroke: if dash == none {
        stroke-width + stroke-paint
      } else {
        (paint: stroke-paint, thickness: stroke-width, dash: dash)
      },
      inset: inset,
      align(left, body),
    )
    place(
      top + left,
      dx: 10pt,
      dy: -5pt,
      box(
        fill: mask-fill,
        inset: (x: 4pt, y: 1pt),
        radius: 2pt,
        text(
          font: font-mono,
          size: 6.8pt,
          weight: "semibold",
          tracking: 0.13em,
          fill: label-color,
          upper(label),
        ),
      ),
    )
    if cue != none {
      place(
        top + right,
        dx: -10pt,
        dy: -5pt,
        box(
          fill: mask-fill,
          inset: (x: 4pt, y: 1pt),
          radius: 2pt,
          text(font: font-mono, size: 6.6pt, fill: muted, cue),
        ),
      )
    }
  },
)

// ============================================================================
// Reference example — replace with the zettel's diagram function
// ============================================================================
#let example-diagram() = fit-diagram({
  diagram(
    spacing: (10mm, 12mm),
    edge-stroke: 1pt + muted,
    edge-corner-radius: 6pt,
    mark-scale: 85%,

    node((0, 0), align(left)[#zone-lbl("Request path")], stroke: none, inset: 2pt, name: <path-hdr>),
    snode((0, 1), <client>, "Client", sub: "HTTPS", role: "external", width: 2.8cm),
    snode((1, 1), <gateway>, "API Gateway", sub: ":443", role: "focal", width: 3.0cm),
    snode((2, 1), <db>, "Postgres", sub: "primary", role: "store", width: 3.0cm),

    node(
      enclose: (<path-hdr>, <client>, <gateway>, <db>),
      name: <path-zone>,
      fill: zone-fill,
      stroke: 0.95pt + zone-stroke,
      corner-radius: 8pt,
      inset: 10pt,
      layer: -1,
    ),

    edge(<client>, <gateway>, "->",
      label: arrow-lbl("TLS"),
      label-side: right,
      label-sep: 5pt,
    ),
    edge(<gateway>, <db>, "->",
      stroke: 1.1pt + accent,
      label: arrow-lbl("QUERY", color: accent),
      label-side: right,
      label-sep: 5pt,
    ),
  )
})
