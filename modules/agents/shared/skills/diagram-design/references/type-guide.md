# Diagram type guide

Choose a layout by what the reader must understand. If behavior, state,
enforcement, or dependency is load-bearing, choose a
[semantic pattern](semantic-patterns.md) first and use its nearest type here.
Otherwise choose directly from the table.

After choosing, read the matching Typst layout recipe below when one exists.
For any unlisted arrangement, use the closest geometry and the universal
budget in [layout-budget.md](layout-budget.md).

---

## Selection table

| If the reader must see… | Use |
|---|---|
| Components and connections in one snapshot; zones or trust boundaries | **Architecture** |
| Structural Before/After change with a small changes ledger | **Architecture delta** |
| Role-scoped pipeline: who does what at each stage | **Data flow** |
| Where software runs: environment/network zones, hosts, artifacts, replicas | **Deployment** |
| Hierarchy through containment / scope | **Nested** |
| Stacked abstraction or memory levels | **Layer stack** |
| End-to-end data stack on a container cluster | **High-level** |
| Multi-actor sequential process with data handoffs | **Process** |
| Cross-functional process with lanes and handoffs | **Swimlane** |
| What depends on what, with fan-in or cycles | **Dependency graph** |
| Parent → children hierarchy | **Tree** |
| Ownership, reporting, routing, escalation | **Org chart** |
| Entities, fields, and cardinality | **ER / data model** |
| Physical tables, SQL types, constraints, indexes, column FKs | **Database schema** |
| Classes with attributes, operations, inheritance, composition | **UML class** |
| Decision logic with branches | **Flowchart** |
| Time-ordered messages between actors | **Sequence** |
| States + transitions + guards | **State machine** |
| Short ordered method with numbered stages | **Steps** |
| Events positioned in time | **Timeline** |
| Reinforcing cycle; the last step feeds the first | **Loop** |
| Branching models, releases, hotfixes, backports | **Git graph** |
| Task precedence, critical paths, float | **Schedule network** |
| People and paperwork through an administrative procedure | **Procedure chart** |
| Work-in-progress by state with WIP limits | **Kanban** |
| Requirements → design elements → tests with gaps explicit | **Requirement traceability** |
| Commands, events, and read models across stages | **Event modeling** |
| Fixed-width packet fields positioned by bit offsets/lengths | **Packet structure** |
| Sources → core → consumers on a data platform | **DP integration** |
| Per-role or per-component access permission matrix | **DP security matrix** |
| Multi-tier storage with quality levels and access policies | **Medallion** |
| Causes of one effect grouped by category | **Fishbone** |
| Narrative backbone sliced into releases | **Story map** |
| What a person does across experience stages | **User journey** |
| Customer actions vs hidden service layers across stages | **Service blueprint** |
| Two-axis positioning or prioritization | **Quadrant** |
| Entities scored across 3–5 criteria | **Radar / spider** |
| One series across cyclic categories (angle=category, radius=magnitude) | **Polar** |
| Overlap between sets | **Venn** |
| Ranked hierarchy or conversion drop-off | **Pyramid / funnel** |
| Quantitative comparison across categories | **Bar chart** |
| Start total bridged to end total by signed contributions | **Waterfall** |
| Part-of-whole where relative sizes are the story | **Treemap** |
| Cross-tabulated values with fill encoding value | **Heatmap** |
| Trends, two-state slopes, distributions, rank changes | **Line chart** |
| Tasks and phases on a timeline | **Gantt** |
| Correlation or distribution of two variables | **Scatter plot** |
| Quantity splitting and merging across stages | **Sankey** |
| One bounded whole in 100 equal discrete units | **Unit grid** |
| Value chain against evolution | **Wardley map** |
| Parts of one object pulled apart along one axis | **Exploded axonometric** |
| One floor or site from above at an angle | **Axonometric plan** |
| Biological species/process bipartite graph | **SBGN** |
| Legacy landscape by phase or department | **IT current-state** |
| Sites along a linear asset with span lengths and a declared break | **Route strip** (Timeline) |

---

## Typst layout recipes

### Architecture

**Best for:** system overviews, integration maps, infra topology, runtime
boundaries.

- Lay out tiers or trust boundaries in rows/columns; pick one primary flow
  direction (left→right or top→bottom) and hold it.
- Use fletcher `snode()` for components and `node(enclose: ..., layer: -1/-2)`
  for zones. Use `nested-ring()` or `block`/`grid` when containment is pure.
- Put 1–2 `focal` components on the primary integration point, primary store,
  or key decision point. Do not accent an entire tier.
- Group by tier or boundary; keep edges orthogonal and labels short.
- Every component and arrow must have evidence in the source system.

**Budget:** ≤3 zones, ≤9 nodes, ≤12 arrows, ≤2 focal elements.  
**Anti-patterns:** unzoned 20-node wiring diagram; arrows crossing boxes; one
color per tier; decorative cloud icons.

### Data flow

**Best for:** pipelines with typed payloads, role-scoped data movement, and
fan-in/bottleneck stories.

- Organize columns by stage or role; show payload labels on edges
  (`arrow-lbl("RAW EVENTS")`, not sentence-length prose).
- Include a distinct source, transformation, and durable artifact/consumer;
  make a finite queue or constrained service visibly smaller or labeled with
  capacity/count.
- Use `store` for queues, tables, and sinks; `backend` for processing steps;
  `focal` for the constrained step or primary artifact.
- For a fan-in/Bottleneck pattern, read
  [semantic-patterns.md § Fan-in queue / bottleneck](semantic-patterns.md#1-fan-in-queue--bottleneck).

**Budget:** ≤9 nodes, ≤5 source nodes in a fan-in, ≤12 arrows.  
**Anti-patterns:** equal-width pipeline that hides contention; merged arrows
that lose provenance; unlabeled payloads.

### Flowchart

**Best for:** decision logic, branching algorithms, triage.

- Shape carries type: fletcher node `shape: diamond` for decisions; rounded
  rectangles (`corner-radius: 6pt`) for steps; small circles or dots for
  start/end/merge.
- Flow top→bottom. Label every outgoing branch, usually `YES`/`NO` or the
  predicate outcome. A diamond has at most 3 exits.
- Keep one decision column; route back-edges around the side with explicit
  waypoints.
- Use accent on the happy path or the single most consequential decision, not
  every decision.

**Budget:** ≤9 nodes, ≤12 transitions; split once a diamond needs 4 exits.  
**Anti-patterns:** fill color encoding node type; unlabeled branches; a
decision diamond that should be two diagrams.

### Sequence

**Best for:** request/response flows, API call traces, protocol exchanges,
auth/token refresh with branching.

- Actors are nodes in a top row. Draw a dashed vertical lifeline from each actor
  down the figure (`"--"` edge or explicit dashed route).
- Messages are horizontal arrows between lifelines; time flows top→bottom.
  Never draw an upward message for time progression; use labels for returns.
- Call = solid muted/`link-blue` stroke; return = dashed stroke with filled
  arrow; async/fire-and-forget = dashed with open-style marker if distinguishable
  (document it in a legend); headline success = solid accent, 1–2 max.
- Branching uses a rectangular frame (block/grid or fletcher zone) with an
  operator tab `OPT`, `ALT`, or `LOOP`; `alt` has at most 2 regions; nesting
  depth max 1.
- Keep activation bars (narrow muted boxes) consistent and closed; labels must
  not sit on another lifeline.

**Budget:** ≤5 lifelines, ≤12 messages, ≤1 combined fragment (2 only if both
are single-region `opt`/`loop`), ≤2 `alt` regions.  
**Anti-patterns:** upward time arrows; unlabeled branches; free-floating if/else
arrow clusters; coral on both branches.

### State machine

**Best for:** finite-state logic — order status, auth, connections, job
queues.

- States are rounded nodes (`corner-radius: 6pt`). Start is a small filled dot;
  end is a ringed dot.
- Transitions are orthogonal arrows labeled `event [guard] / action` (omit
  unneeded parts). Put the event closest to the state if space is tight.
- Self-loops curve above the state; route cycles around the outside.
- Orient along the dominant flow direction; rearrange before crossing edges.
- Accent the error state or happy completion — typically one state.

**Budget:** ≤9 states, ≤12 transitions.  
**Anti-patterns:** more transitions than states × 2 (likely two machines);
unlabeled transitions; every state a different color.

### ER / data model

**Best for:** domain models and entity relationships.

- Each entity is a card-like node: header with entity name; body with fields
  in mono; mark PK with `#` and FK with `→`. Use one row height scale.
- Relationship lines connect entity nodes; put cardinality (`1`, `N`, `0..1`,
  `1..*`) near each end, and an optional relationship label at the midpoint.
- Cluster related entities so most links are short and straight; avoid drawing
  an arrow for every FK in a large model.
- Accent the aggregate root or central entity.

**Budget:** ≤8 entities.  
**Anti-patterns:** mixing conceptual ER with physical SQL schema; inconsistent
cardinality notation; tangled cross-canvas relations.

### Layer stack

**Best for:** OSI, abstraction layers, memory hierarchy, tech stacks.

- Full-width horizontal bands stacked vertically, same width and aligned
  origins. Typical 4–6 layers.
- Each band: index tag on the left (`L3`, `07`, `APPLICATION`), layer name,
  and optional short note on the right.
- Alternate subtle `paper`/`zone-fill` or use hairline rules; pick one and hold
  it.
- Accent one focal layer (the bottleneck or the layer under discussion).

**Budget:** ≤6 layers.  
**Anti-patterns:** non-hierarchical rows; arbitrary height changes; every layer
a different fill.

### Nested containment

**Best for:** scope boundaries, trust zones, folder nesting, blast radius.

- 3–5 rounded containers nested with consistent inset; or use
  `nested-ring()` from the template.
- Label each level at the top-left in mono uppercase on a paper-colored mask
  over the ring border; optional short cue top-right.
- Stroke hierarchy: outer rings faint, progressing to `muted`/`ink`; accent only
  the innermost focal level.
- Do not put unrelated sibling content inside the rings.

**Budget:** ≤6 nesting levels.  
**Anti-patterns:** irregular padding; multiple accented levels; a level with no
label.

### Tree / hierarchy

**Best for:** taxonomy, file trees, decision breakdowns, block decomposition.

- Root at top (or left), children fanning below/right. Use fletcher nodes on a
  grid and orthogonal parent→child edges.
- Prefer elbow-style shared buses with explicit waypoints rather than diagonal
  edges. Keep one parent→one child path unambiguous.
- Use at most two node widths; leaf treatment can be slightly thinner stroke.
- Accent one node — root or critical leaf, not both.
- For traceable block decomposition (stable IDs, per-block ports), read
  [semantic-patterns.md § Traceable block decomposition](semantic-patterns.md#8-traceable-block-decomposition).

**Budget:** depth ≤4 (root + 3 tiers), ≤5 children per level.  
**Anti-patterns:** skipped levels; 5+ levels on one figure; diagonal lines.

### Dependency graph

**Best for:** modules, services, tasks, or questions where fan-in and cycles
matter.

- Rank nodes into layers (topological order when acyclic) and align them on the
  grid; place dependencies between ranks.
- Use arrows for direction; label edge meaning if more than "depends on".
- Allow at most one cycle, and route it around the outside; if the graph is
  acyclic, use at most 4 ranks and keep fan-in readable.
- For problem-investigation decomposition, read
  [semantic-patterns.md § Problem-investigation decomposition](semantic-patterns.md#10-problem-investigation-decomposition).

**Budget:** ≤9 nodes, ≤14 edges, ≤4 ranks, ≤1 cycle.  
**Anti-patterns:** arc-diagram skip heights in a ranked graph; edge bundles
sharing one stroke; cycles drawn as tangled local loops.

### Deployment

**Best for:** where software runs — zones, hosts, artifacts, replicas, ports.

- Draw environment/network boundary zones (≤3) with labeled headers; place
  hosts/runtime nodes inside; annotate artifacts, versions, and replica counts
  as short mono sublabels.
- Use `external`/zone fills for managed or out-of-boundary services; `focal`
  for the component under discussion.
- Show only load-bearing paths (ingress, egress, privileged access); mark
  forbidden paths explicitly and stop them at the boundary.

**Budget:** ≤3 zones, ≤6 nodes, ≤8 paths, ≤9 artifacts.  
**Anti-patterns:** mixing architecture call graph with deployment details;
unlabeled replicas/ports; every managed service accented.

### UML class / database schema

**Best for:** class structure or physical table schema.

- Use card-like nodes with a header band and rows, sharing one hairline style.
- UML class: one combined attribute/operation string per line; reserve accent
  for the focal class being implemented/extended. Budget ≤7 classes, ≤8
  relationships, ≤5 members per compartment.
- DB schema: `schema.table` header, column name left, SQL type right, mark FK
  columns and anchor connectors to rows when the link is column-level. Budget
  ≤5 tables, ≤8 shown columns per table, ≤6 FKs.
- Omit empty compartments instead of drawing empty boxes.

**Anti-patterns:** mixing entity-level ER with physical schema; every class
colored; tiny 5pt column text.

### Process / swimlane

**Best for:** multi-actor workflows with stage handoffs.

- Columns for stages, rows/lanes for owners; lane headers in zone style.
- Show one primary handoff per stage transition; label payloads/decisions
  briefly.
- Use numbered stage headers if order is otherwise ambiguous; keep 1 focal
  step.
- For repeated semantic slots (Question / Input / Governance / Output), read
  [semantic-patterns.md § Stage framework with semantic slots](semantic-patterns.md#2-stage-framework-with-semantic-slots).

**Budget:** ≤5 lanes, ≤6 stages, ≤12 flows.  
**Anti-patterns:** lanes that are really stages; each stage inventing its own
layout; stage order confused with ownership.

### Steps / timeline

- Steps: numbered horizontal or vertical list of 5–7 stages, one focal stage,
  short explanations. Use grid/stack for rows; connectors only when the handoff
  carries information.
- Timeline: events positioned along one axis; ≤9 events, ≤8 spans, ≤6
  sub-events, ≤2 breaks; label dates/units consistently and do not equal-space
  unequal durations.

### Quantitative charts

For bar, line, scatter, heatmap, radar, and other data charts, prefer a table
or a purpose-built Typst plotting package (for example `cetz-plot` or `lilaq`)
over hand-placed fletcher nodes. Keep the same editorial rules: one accent
series, neutral ink/muted marks, no gridline clutter, direct labels where they
fit, and a clear zero/baseline. If a chart needs more than ~8 bars or many
series, a table or multiple small figures is usually clearer.
