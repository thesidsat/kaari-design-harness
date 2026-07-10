---
name: product-research
description: Plan and run decision-led product research across user, sector, competitor, complete product-flow, visual-reference, and concrete interface-system tracks; maintain claim-level source provenance; synthesize distinct directions; and resolve the step-5 checkpoint through the active execution mode. Use after product intake/context and before UX modeling, visual design, prototyping, framework selection, or implementation.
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
   competitor, complete product-flow, visual, and interface-system tracks.
2. Before web or browser work, read
   [browser-source-protocol.md](references/browser-source-protocol.md). For product or
   design references, also read
   [design-reference-browser.md](references/design-reference-browser.md) and the lenses
   relevant to the research question:
   [workflow](references/design-lens-workflow.md),
   [structure and content](references/design-lens-structure-content.md),
   [visual language](references/design-lens-visual-language.md),
   [accessibility and resilience](references/design-lens-accessibility-resilience.md), and
   [interface system](references/design-lens-interface-system.md).
3. Maintain `SOURCES.yaml` from [SOURCES.yaml](assets/SOURCES.yaml) while working;
   do not reconstruct provenance afterwards.
4. Give every track an outcome. The interface-system track must be `complete`; it cannot be
   replaced by visual territories or marked not applicable. Other `not_applicable` outcomes
   require evidence, rationale, and acceptance by the step-5 decision owner.
5. Update each `kaari-track` marker from `pending` only after its observations and source
   links exist; set the source-register status to complete only when claims resolve to
   substantive source and observation records.
6. Run `scripts/check-sources.sh <work-root>/SOURCES.yaml`; a failing register blocks
   synthesis decision.

Source locators must use explicit HTTP(S), DOI, URN, file, or relative-path forms. Record
ISO access dates and an ISO publication date or concrete version. A present-but-fabricated
locator or date string is not evidence.

Do not fabricate interviews, usage, screenshots, product access, or expert review.
Label interpretation as interpretation. Treat inaccessible or contradictory evidence
as findings, not inconveniences to hide.

## Step 5 — Synthesize and decide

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
6. Resolve the checkpoint by mode. In `human_gated`, ask the named owner for the recorded
   decision. In `autonomous`, the maker records a bounded non-production selection after
   the critic pass. Never represent the latter as human approval.

Do not begin UX modeling until the valid mode-specific decision exists. Neither mode may
skip sources, interface benchmarks, three territories, contradictions, or critic review.

## Completion contract

Research is complete only when `RESEARCH.md`, `SOURCES.yaml`, all six track dispositions,
the concrete interface-system benchmarks, three visual territories, unresolved evidence
limits, critic pass, and mode-specific decision exist.
