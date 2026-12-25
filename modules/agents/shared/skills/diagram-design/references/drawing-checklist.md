# Drawing checklist (taste gate)

Run this before delivering a diagram and again after any fix. A checklist item
is satisfied by evidence — the compiled preview, the rendered zettel, or the
diagram source — not by assumption.

---

## Type fit

- [ ] Would the reader learn more from this than from a paragraph, table, or
      list? If not, don't draw it.
- [ ] If behavior, state, enforcement, or dependency is load-bearing, did I
      choose one primary semantic pattern first and read
      [semantic-patterns.md](semantic-patterns.md)?
- [ ] Is this the right visual type for the dominant axis? Did I read the
      matching recipe in [type-guide.md](type-guide.md)?
- [ ] Did I state the plan in one line (type/pattern, focal elements, planned
      cuts) before drawing?
- [ ] For a diagram of real code or a system, does every node and connector
      have evidence in the source?
- [ ] For a redraw of a source figure, is every source label and relationship
      present, with any merge/omission reported?

## Remove test

- [ ] Can I remove any node? Would the reader still understand?
- [ ] Can I merge any two nodes? Do they always travel together?
- [ ] Can I remove any arrow? Is the relationship obvious from layout?
- [ ] Can I remove any label? Do color/shape/position already signal it?
- [ ] Can I shorten any node name or sublabel without losing meaning?
- [ ] Could any part of this be a table instead?

## Signal

- [ ] `accent` appears on ≤2 focal elements (not every "important" node).
- [ ] One visual treatment per semantic role; no second accent hue or rainbow.
- [ ] Every node label is a short name + at most one concise sublabel; no
      middot chains or badge noise.
- [ ] Arrow labels are ≤14 characters, uppercase, and carry a relationship or
      payload meaning.
- [ ] Legend exists only for non-obvious symbols and covers only symbols used;
      it sits below the diagram, never inside it.
- [ ] Within the universal budget (≤9 nodes, ≤12 arrows/transitions, ≤2
      callouts) and the type/pattern budget in
      [layout-budget.md](layout-budget.md).

## Design system

- [ ] Tokens are semantic roles from the zettel's token module or
      [style-guide.md](style-guide.md); no ad-hoc colors.
- [ ] Text meets the contrast contract; no very light text on `paper`.
- [ ] Font families are IBM Plex Sans + Mono (or the zettel's equivalent);
      no JetBrains Mono and no serif title inside the diagram.
- [ ] Type sizes stay on the role ramp; smallest effective text is ≥ ~6.4pt
      and `fit-diagram()` is not scaling below ~0.8×.
- [ ] No shadows, glows, gradients, pills (`corner-radius` > 8pt), or purely
      decorative icons.

## Fletcher geometry

- [ ] All connectors are orthogonal: same-row/column straight edges or explicit
      waypoints sharing x/y; no diagonal direct edges between off-axis nodes.
- [ ] Corner radius is 6pt (4pt minimum in tight layouts).
- [ ] Every arrow label sits off its line with a visible gap (`label-side`
      left/right, `label-sep` 4–8pt); no label masks its own connector.
- [ ] No overlapping or stacked parallel connectors; parallel routes use
      `shift` ≥8–12pt or separate layout rows/columns.
- [ ] Multiple connectors on one box edge use distinct attach points/anchors
      with ≥8–12pt separation.
- [ ] No connector transits behind a non-endpoint box; if unavoidable, it is
      dashed, labeled at the visible end, and has no marker on the intervening
      box.
- [ ] Label masks do not collide with nodes; `label-fill` matches the surface
      where a label crosses a fill.
- [ ] Zone containers use `layer: -1`/`-2` and paint behind contents; zone
      labels sit on a matching mask.
- [ ] Node widths, insets, gaps, and strokes come from the fixed scale; peers
      have even gaps and alignment.
- [ ] Every connector starts and ends on real elements and has a direction
      matching the meaning.

## Zettel integration

- [ ] Diagram module lives under the zettel's asset folder (default
      `assets/diagrams/<slug>.typ`) and follows the zettel's existing naming
      and figure convention.
- [ ] Reuses the zettel's local tokens/helpers instead of creating a duplicate
      design system.
- [ ] `main.typ` imports the diagram function and wraps it in `#figure(...)`
      (or matches a module that returns its own figure — no double wrapping).
- [ ] Caption is one sentence about what the diagram shows, not the geometry;
      label follows the zettel's convention if one is used.
- [ ] No preview/scratch files remain in the vault.

## Render and look

- [ ] Scratch preview compiled with `typst compile` and opened at real size.
- [ ] Inspected for: clipped/overlapping text; labels away from their own
      connector or on the line; connectors crossing unrelated boxes or ending
      in space; stacked/converging connectors; uneven gaps; dense cluster beside
      an empty band; content cut at an edge; text too small; wrong zone label
      masking.
- [ ] Named at least one defect, or stated why each visual item does not apply;
      fixed defects by restructuring/omitting/rerouting/splitting, not by
      shrinking type.
- [ ] Actual `main.typ` compiled successfully and the rendered page (and
      adjacent pages if pagination moved) inspected.
- [ ] If no renderer was available, that limitation is stated rather than
      claiming visual verification.
