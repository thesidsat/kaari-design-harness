# Visual and Component Reasoning

Use this reference for steps 11–13. Begin only after resolved research contains at least
three materially distinct visual territories, the complete interface-system benchmark,
and a valid mode-specific direction selection. If no selection exists, return to step 5.

## Step 11 — Product-specific interface system

Turn the selected territory and interface-system benchmark into a concrete product system
rather than a collage or list of adjectives:

- state the experience qualities and the research evidence behind them;
- map reference characteristics without copying a source's composition, trade dress, or assets;
- define hierarchy, typography, spacing, density, color roles, shape, imagery, iconography,
  motion, tone, and data presentation as a coherent system;
- explain how the language handles urgency, trust, focus, comprehension, and brand meaning;
- define wide, narrow, zoomed, reduced-motion, high-contrast, and long-content behavior; and
- specify CTA hierarchy, trust/proof, forms, validation/errors, disclosure/FAQ, mobile IA,
  meaningful states, tokens, and implementation mapping; and
- distinguish semantic rules from provisional values and from an imported design system;
- bind every selected reference to its research DNA, then state the direction's evidence-
  derived composition variance, motion intensity, visual density, structural fingerprint,
  and explicit differences from each input reference; and
- lock the chosen palette/type/spacing/shape/icon/imagery/motion/component system before
  expanding screens; record any later deviation as design drift.

Avoid generic claims such as "clean", "modern", or "premium" unless each becomes an
observable rule and is justified by the selected territory. Generated imagery and visual
references remain inspiration evidence, not licensed production assets.

Read [structural-quality.md](structural-quality.md). Reject fabricated proof, recognizable
single-brand imitation, generic hero/card/CTA fingerprints, token improvisation, and fake
product chrome. Optional AI-generated comps must remain labeled hypotheses and cannot
replace direct evidence or the required wide/narrow product renders.

Create a non-empty interface-system artifact with explicit sections for evidence and
benchmark, typography, responsive layout/grid, spacing/density, color and semantics,
imagery/iconography, components/patterns, forms/errors/disclosure, states/feedback,
accessibility, tokens/implementation mapping, and rejected alternatives.

Completion evidence: the specification, rendered specimen, representative high-fidelity
product screen, and wide/narrow raster captures bound to their source digests, exact
viewports, renderer/tool version, and capture timestamps; at least three registered interface-system source IDs;
selected-territory decision; evidence-to-rule mapping; concrete primitives and core
patterns; responsive/state rules; and explicit departures from references. In autonomous
mode a fresh critic first returns `changes_required` with location-specific findings. After
maker revision, a different critic task renders the wireframes, specimen, and representative
screen at their recorded viewports, saves fresh digest-bound captures, runs the generic-
relabel challenge, audits core form/error/disclosure/trust/CTA/state patterns, and scores
hierarchy, composition/rhythm, typography, distinctiveness, emotional/product fit, content
voice, imagery/data-visualization fitness, and responsive craft at least 4/5.
In human-gated mode a named human must approve the exact package before step 12. Material
changes in steps 12–14 reopen this decision.

## Step 12 — Component reasoning

Derive components from repeated responsibilities in the approved workflows:

- identify the user task, semantic role, data contract, actions, and lifecycle of each unit;
- separate primitives, composites, workflow-specific assemblies, and page structure;
- define variants only when behavior or meaning differs, not to encode arbitrary styling;
- specify content constraints, permissions, focus behavior, validation, latency, and errors;
- prefer existing accessible foundations when they fit the required semantics;
- record where an existing design system cannot support the product model; and
- avoid building a shared primitive from a single product-specific example.

A component inventory is not evidence of good architecture. Show why each boundary makes
the workflow easier to understand, test, reuse, or change.

Completion evidence: responsibility map, component boundaries, contracts, variants,
design-system mapping, and product-specific exceptions.

## Step 13 — State generation

Create realistic states and transitions for every user-critical component and workflow:

- default, loading, empty, error, permission-denied, success, and recovery where applicable;
- validation, destructive confirmation, cancelled, interrupted, partial, stale, offline,
  delayed, duplicate, and conflicting-update states where relevant;
- first-time, returning, high-volume, long-content, localization, and constrained-viewport cases;
- realistic fixtures that reveal wrapping, overflow, hierarchy, and data-quality problems; and
- entry conditions, available actions, announcements, focus destination, persistence, and
  exit conditions for each state.

Do not manufacture every possible state mechanically. Include a state when users can
encounter it or when omitting it hides a consequential implementation decision.

Completion evidence: state/transition matrix, realistic fixtures or stories, responsive
examples, and trace links to workflow, permission, data, and failure requirements.
