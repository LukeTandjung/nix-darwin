# Semantic patterns

Semantic patterns describe **what a system does**; visual types describe **how
information is arranged**. Choose one primary pattern when behavior, state,
enforcement, risk, or dependency is load-bearing, then use its nearest type in
[type-guide.md](type-guide.md) for layout grammar.

Use one primary pattern per figure. A second pattern may supply at most one
supporting primitive; if both need full treatment, split into overview + detail.
Labels and outcomes must be complete in the static frame. The stricter of the
pattern budget and visual-type budget applies.

---

## Routing table

| The reader must understand… | Semantic pattern | Nearest visual type |
|---|---|---|
| Many arrivals competing for finite service capacity | **Fan-in queue / bottleneck** | Data flow |
| Repeated questions, inputs, controls, outputs across stages | **Stage framework with semantic slots** | Process |
| Loose conversation or input becoming a durable structured record | **Unstructured input → structured artifact** | Data flow |
| Why two policy decisions differ and where they first diverge | **Paired policy-evaluation traces** | Flowchart |
| Which routes cross a trust boundary and which are blocked | **Secure paved road** | Architecture |
| Which controls apply at each enforcement surface | **Governance / control catalog** | Layer stack |
| How defenses reduce risk and what risk remains | **Compensating security layers** | Layer stack |
| Which sub-elements a system decomposes into, each independently traceable | **Traceable block decomposition** | Tree |
| One subject progressing through phases, waits, retries, cancellation, outcomes | **Lifecycle phase map** | State machine |
| Investigation questions with shared information dependencies and one integration decision | **Problem-investigation decomposition** | Dependency graph |

---

## 1. Fan-in queue / bottleneck

**Triggers:** Several producers converge on one reviewer, service, gate, or
constrained resource; arrival rate, queue depth, wait, capacity, or backpressure
is the story.

**Required primitives:** distinct sources; fanned ingress; an ordered queue
with visible slots and count; capacity/service-rate label; one constrained
service point; admitted and deferred/rejected outcomes. Label units (`8/hour`,
`3 slots`), not "high".

**Budget:** ≤5 sources, ≤5 queue slots, one bottleneck, two outcomes, ≤9 nodes.

**Typst note:** queue as a `store` box with small slot boxes inside or as a row
of narrow boxes; make the constrained service visibly smaller or label it, not
just tinted.

**Anti-patterns:** equal-width pipeline hiding contention; arrows merged before
they can be traced; capacity implied only by box size; red alone meaning
overloaded.

**Nearest type:** Data flow; use Process when service stages dominate over
sources.

---

## 2. Stage framework with semantic slots

**Triggers:** A lifecycle or operating model repeats the same semantic
questions across stages, commonly Question, Input, Governance, Output.
Cross-stage comparability matters more than message timing.

**Required primitives:** ordered stage headers; a consistent slot grid; explicit
empty/not-applicable slots; stage-to-stage handoff; stable slot labels; one
primary output per stage. Preserve slot order in every stage.

**Budget:** 3–6 stages, 3–4 slot kinds, ≤20 populated cells, ≤2 lines per cell.

**Typst note:** use `grid`/`table` inside the zettel or a fletcher grid of
cards; render empty slots explicitly as `—` or `Not applicable`.

**Anti-patterns:** each stage inventing a different internal layout; slot
meaning encoded by position with no labels; dozens of fake-precision cells;
shrinking text to hold one canvas.

**Nearest type:** Process; use Swimlane only when rows are owners.

---

## 3. Unstructured input → structured artifact

**Triggers:** Dialogue, notes, prompts, or a rambling request are elicited,
normalized, and written into a durable brief, ticket, record, or schema.

**Required primitives:** source utterance(s); clarifying questions; extracted
field/value pairs; named transformation; durable artifact boundary; provenance
links from representative statements to fields; missing/unknown state.

**Budget:** ≤4 exchanges, ≤6 artifact fields, one transformation, ≤3 provenance
links.

**Typst note:** show a short representative excerpt beside a card-style artifact
node; annotate unknown fields with `?` or `unknown` rather than omitting them.

**Anti-patterns:** "AI magic" sparkle between two boxes; artifact drawn as
another chat bubble; fields appearing without sources; inventing certainty for
missing facts.

**Nearest type:** Data flow; use Process when elicitation has several ordered
gates.

---

## 4. Paired policy-evaluation traces

**Triggers:** Two similar requests reach different outcomes; the reader needs
rule-by-rule `PASS`, `FAIL`, `SKIPPED`, or `NOT REACHED` state and the first
divergence.

**Required primitives:** same ordered rules on both traces; explicit status text
plus symbol/shape; differing inputs; final outcomes; labeled first-divergence
marker; distinguish `SKIPPED` (applicable flow bypassed) from `NOT REACHED`
(evaluation stopped earlier).

**Budget:** exactly 2 traces, 3–6 rules, one first divergence, ≤12 status cells,
one outcome per trace.

**Typst note:** two aligned columns/rows of status cards; use text + shape/dash
for status, never color dots alone.

**Anti-patterns:** comparing independently ordered flows; green/red dots without
words; treating skipped and not-reached as synonyms; highlighting every
difference.

**Nearest type:** Flowchart; use Sequence only when messages and timing between
actors are also load-bearing.

---

## 5. Secure paved road

**Triggers:** A supported architecture creates a bounded route from
intake/build to deployment; trust boundaries, privileged moments, permitted and
forbidden ingress, and approved versus blocked deploy paths are the point.

**Required primitives:** labeled trust boundaries; actors and identities;
permitted ingress with positive text label; forbidden ingress terminating at
the boundary; approved deployment path; blocked bypass path; privileged gate;
isolated runtime; audit destination. Use line style and stop symbols in addition
to color.

**Budget:** ≤3 trust zones, ≤8 components, ≤10 paths, ≤2 forbidden paths, one
privileged gate.

**Typst note:** use `nested-ring` or zone nodes for boundaries; forbidden paths
end with a terminal marker before the boundary, not across it.

**Anti-patterns:** dashed box called "security" with no route semantics;
forbidden arrow crossing into the protected zone; secrets/identity implied but
unlabeled; a blocked bypass visually rejoining the approved route.

**Nearest type:** Architecture.

---

## 6. Governance / control catalog

**Triggers:** A control inventory must be understood by where it is enforced —
authoring, workspace, merge/CI, deploy/runtime, or another named surface.

**Required primitives:** enforcement-surface groups; named controls;
enforcement actor (`code`, `platform`, `human`); timing (`write`, `merge`,
`deploy`, `run`); bypassability or exception route; coverage/gap notation.

**Budget:** 3–5 surfaces, 3–7 controls per surface, ≤24 controls total, ≤3
attributes per control.

**Typst note:** a grid/table of surfaces with control rows often beats a free
graph; use a layer-stack figure only when the enforcement order is the point.

**Anti-patterns:** 35 tiny pills; grouping by vague themes instead of
enforcement point; mixing aspirations with enforced controls; missing gaps.

**Nearest type:** Layer stack; use DP security matrix when role permissions, not
enforcement surfaces, dominate.

---

## 7. Compensating security layers

**Triggers:** No layer is perfect; each defense covers a failure left by the
previous layer, and residual risk must visibly narrow, transfer, or remain.

**Required primitives:** ordered threat/risk input; named defensive layers; each
layer's mitigation; explicit limitation or escape; residual-risk carrier between
layers; final residual risk and consequence/response. Use labels or decreasing
measures, never area alone.

**Budget:** 3–5 layers, one primary risk thread, ≤2 mitigations per layer, one
final residual-risk statement.

**Typst note:** vertical stack of layer bands with a side annotation track for
residual risk; label escape paths explicitly rather than relying on gaps.

**Anti-patterns:** implying the final layer makes risk zero; equal opaque slabs
with no propagation; audit drawn as prevention; shrinking shapes without numeric
or verbal meaning.

**Nearest type:** Layer stack; use Nested when containment boundaries, not
ordered compensation, carry the meaning.

---

## 8. Traceable block decomposition

**Triggers:** A system must decompose into addressable, individually citable
sub-elements, each with a stable identifier, parent, inputs/outputs, and code
link — structure, not process.

**Required primitives:** stable dotted ID per block shown as a compact tag chip
inside the node; noun-phrase block name; parent-child tree elbows; at most one
short inbound and one short outbound port label where they fit; the complete
block record lives in a sidecar registry/table, not in decorative prose.

**Budget:** tree budget applies — depth ≤4, ≤5 per level, ≤9 nodes overview.
Split into linked diagrams per subsystem when larger.

**Typst note:** node label = ID tag + noun-phrase name + optional one port line;
use a side table or caption for full I/O, constraints, and code links.

**Anti-patterns:** IDEF0-style four-sided ICOM boxes; input/output arrows
between siblings (use Dependency graph); verb-phrase block names; IDs not
mirrored in the registry; pretending the diagram is the full record.

**Nearest type:** Tree.

---

## 9. Lifecycle phase map

**Triggers:** One subject advances through named phases, with waits, retries,
cancellation, recovery, and terminal outcomes as important as the happy path.

**Required primitives:** left-to-right primary phase rail; 4–5 ordered phases;
separate interruption/recovery band for waits/retries; separate terminal-outcome
band; labeled transitions; distinct terminal boxes for cancellation and failure
when both can occur.

**Budget:** 4–5 primary phases, ≤2 wait/recovery states, ≤2 terminal states,
≤9 states, ≤10 transitions.

**Typst note:** three horizontal bands (primary / interruption / terminal) on a
fletcher grid; keep wait/retry states off the primary rail.

**Anti-patterns:** actor lifelines disguised as phases; every implementation
guard included; cancellation and failure collapsed into one color-only state;
retry loop with no labeled re-entry point.

**Nearest type:** State machine; use Sequence when actor messages/timing carry
the story.

---

## 10. Problem-investigation decomposition

**Triggers:** A problem is agreed at a high level but not yet researchable; the
reader needs investigation questions, shared/converging information
dependencies, and one integration question that decides the next evidence or
test. The dominant relationship is investigation dependency, not structure.

**Required primitives:** one visible normalized problem statement; 3–6
investigation questions with stable IDs; typed dependency arrows meaning
"findings needed by"; at least one question consuming findings from multiple
predecessors; one focal integration question; visible known/unknown
information annotations.

**Budget:** ≤6 investigation questions + one integration question, ≤9
dependency edges, ≤4 rank layers, no cycles, one focal integration node.

**Typst note:** DAG laid out in ranked columns/rows; use a short "Known" /
"Unknown" callout block beside the figure rather than stuffing prose into nodes.

**Anti-patterns:** one-parent hierarchy with no shared dependency (use Tree);
claiming exhaustive coverage without evidence; solution options disguised as
questions; unlabeled ambiguous links; cycles presented as investigation order.

**Nearest type:** Dependency graph; use Tree directly for strict one-parent
decomposition.

---

## Composition rules

- A semantic pattern may specialize status, boundary, queue, or propagation
  primitives; the chosen visual type still owns page axis, connector grammar,
  spacing, and type-specific limits.
- Use stable text for states and outcomes. Color, line style, and position
  reinforce meaning but never carry it alone.
- If the pattern and type both need its full grammar, split overview + detail.
- Keep every final outcome and guard visible in the static figure; there is no
  animation fallback in a zettel.
