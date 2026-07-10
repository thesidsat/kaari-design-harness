---
name: product-research
description: Plan and run decision-led product research across user, sector, competitor, complete product-flow, and visual-reference tracks; maintain claim-level source provenance; synthesize distinct product and visual directions; and stop for a named human decision. Use after product intake and context are recorded, before UX modeling, visual design, prototyping, framework selection, or implementation, and whenever a product prompt needs current market, precedent, behavior, or design-reference evidence rather than assumptions.
---

# Product Research

Run lifecycle steps 3–5 in order. These are mandatory steps, not optional services.

## Required inputs

Require the current intake/context record, decision owner, domain and jurisdiction,
risk tier, known constraints, and the decisions this research must inform. If any
missing input would materially change the plan, stop and ask only for that input.
Never silently fill it.

## Step 3 — Plan

1. Read [research-plan.md](references/research-plan.md).
2. Turn discovery unknowns into questions tied to named decisions.
3. Set depth, jurisdiction, date horizon, methods, owners, track coverage, and stop
   conditions before collecting evidence.
4. Start `RESEARCH.md` from [RESEARCH.md](assets/RESEARCH.md) and complete its plan.

The plan must be reviewable before research begins. Do not browse aimlessly or set a
source-count target as a substitute for answering a decision.

## Step 4 — Execute every track

1. Read [research-tracks.md](references/research-tracks.md) and run the user, sector,
   competitor, complete product-flow, and visual tracks.
2. Before web or browser work, read
   [browser-source-protocol.md](references/browser-source-protocol.md). For product or
   design references, also read
   [design-reference-browser.md](references/design-reference-browser.md) and the lenses
   relevant to the research question:
   [workflow](references/design-lens-workflow.md),
   [structure and content](references/design-lens-structure-content.md),
   [visual language](references/design-lens-visual-language.md), and
   [accessibility and resilience](references/design-lens-accessibility-resilience.md).
3. Maintain `SOURCES.yaml` from [SOURCES.yaml](assets/SOURCES.yaml) while working;
   do not reconstruct provenance afterwards.
4. Give every track an outcome. `not_applicable` is allowed only with evidence, a
   rationale, and acceptance by the step-5 decision owner. `not_run` blocks the gate.
5. Update each `kaari-track` marker from `pending` only after its observations and source
   links exist; set the source-register status to complete only when claims resolve to
   substantive source and observation records.
6. Run `scripts/check-sources.sh <work-root>/SOURCES.yaml`; a failing register blocks
   synthesis approval.

Do not fabricate interviews, usage, screenshots, product access, or expert review.
Label interpretation as interpretation. Treat inaccessible or contradictory evidence
as findings, not inconveniences to hide.

## Step 5 — Synthesize and stop

1. Read [synthesis-and-human-gate.md](references/synthesis-and-human-gate.md).
2. Complete the synthesis and decision sections of `RESEARCH.md`.
3. Connect each conclusion to claim and source IDs. Keep facts, interpretations,
   implications, recommendations, contradictions, and unknowns distinct.
4. Present materially different product approaches where a product choice exists and
   at least three distinct visual territories drawn from multiple independent sources.
   Mark each territory complete only after its own evidence, rules, risks, and anti-copy
   boundary are written.
5. Have `product-critic` independently review source discipline, track completeness,
   pivotal claims, contradictions, complete flows, and territory distinctness in
   `REVIEW.md`; revise until `research_critic_review: passed`.
6. Ask the named human owner to record `approved`, `changes_requested`, or `hold`, with
   scope and rationale. Record any explicitly accepted safe, reversible uncertainty.

Do not choose a direction on the human's behalf. Do not begin UX modeling, visual
design, prototyping, stack selection, or implementation until this gate is `approved`.

## Completion contract

Research is complete only when `RESEARCH.md`, `SOURCES.yaml`, all five track
dispositions, three visual territories, unresolved evidence limits, and named human
decision exist. The next step must consume these files without recovering decisions
from chat history.
