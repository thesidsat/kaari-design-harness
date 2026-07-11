---
name: product-design
description: Turn mode-selected product research into an evidence-led experience model, interaction model, information architecture, inspectable wide/narrow wireframes, product-specific interface system and specimen, component reasoning, states, and accessibility evidence. Use after step-5 research selection and before engineering handoff.
---

# Product Design

Design the product from approved evidence. Complete steps 6–14 in order; record each
step in the run's product record rather than creating process files merely to prove work
happened.

## Required inputs

- Approved research synthesis and source register
- At least three materially distinct design territories derived from independent references
- Valid mode-specific decision selecting the product direction and territory
- Completed interface-system research track and concrete core-pattern benchmarks
- Product context, constraints, success measure, roles, permissions, and critical workflows
- Existing product and design-system context, when applicable

If research is unresolved, the direction is unselected, or a critical product rule is
unknown, return to the owning step. Autonomous selection is allowed only under the run's
explicit non-production authority; neither mode may turn an assumption into a fact.

## Ownership

The `product-maker` owns steps 6 and 8–13. The independent `product-critic` owns step 7
and step 14. The maker supplies inspectable work; the critic reviews the work against the
same research and context, records findings, and does not silently repair or approve its
own review.

## Mandatory sequence

1. **Step 6 — UX model.** Define users, jobs, objects, relationships, workflows, service
   handoffs, and the product's organizing idea. Read
   [experience-structure.md](references/experience-structure.md).
2. **Step 7 — Assumption challenge.** Have the critic independently test the model,
   evidence, exclusions, and counter-hypotheses. Read
   [assumption-challenge.md](references/assumption-challenge.md). Resolve blocking findings.
3. **Step 8 — Interaction model.** Define the product's verbs, action semantics, feedback,
   validation, permissions, latency, recovery, and destructive behavior. Continue with
   [experience-structure.md](references/experience-structure.md).
4. **Step 9 — Information architecture.** Organize content and navigation around the
   approved user model and real object lifecycles, not a familiar app shell. Continue with
   [experience-structure.md](references/experience-structure.md).
5. **Step 10 — Annotated wireframe.** Produce distinct inspectable wide and narrow
   SVG artifacts covering the same critical flows, meaningful states, and visibly attached
   constraint IDs, then capture each render with its source digest, viewport, and tool.
   Descriptions, comments, hidden groups, or generic relabels do not count. Continue with
   [experience-structure.md](references/experience-structure.md).
6. **Step 11 — Interface system and design readiness.** Translate the selected territory
   and concrete benchmarks into a sourced specification, rendered specimen, and a
   representative high-fidelity product screen with bound wide/narrow captures. Human-gated
   runs require named-human approval of the exact package; autonomous runs require the
   first fresh critic to return location-specific changes, followed by maker revision and a
   second fresh critic that renders the exact viewports, inspects the specimen and product
   screen, challenges generic relabelling and core patterns, scores quality, and rechecks
   findings. Read
   [visual-and-component-reasoning.md](references/visual-and-component-reasoning.md) and
   [structural-quality.md](references/structural-quality.md).
7. **Step 12 — Component reasoning.** Derive component boundaries and variants from tasks,
   data, semantics, and states rather than assembling a generic kit. Continue with
   [visual-and-component-reasoning.md](references/visual-and-component-reasoning.md).
8. **Step 13 — State generation.** Define realistic fixtures and transitions for all
   meaningful states. Continue with
   [visual-and-component-reasoning.md](references/visual-and-component-reasoning.md).
9. **Step 14 — Accessibility.** Have the critic independently audit the designed
   experience and responsive behavior. Read
   [accessibility-review.md](references/accessibility-review.md). Resolve blocking findings.

Do not combine, reorder, or mark a step complete from prose alone. Step 10 requires actual
artifacts; step 11 requires the specification, rendered specimen, representative product
screen, and decision evidence. A step closes only when
its required evidence is inspectable and linked to the selected research, constraint, or
recorded decision that supports it.

## Working rules

- Separate observed evidence, decisions, assumptions, and open questions.
- Cite the finding or constraint behind every consequential design decision.
- Route material choices through the authority active for that decision checkpoint.
- Never default to a dashboard, sidebar, card grid, CRUD table, or fashionable visual style.
- Record the evidence-derived composition variance, motion intensity, visual density, and
  structural fingerprint before high-fidelity design; lock the selected visual system
  before expanding screens.
- Never fabricate proof or expose fake browser/device chrome, test fixtures, annotation
  IDs, or QA controls as product content.
- Design the complete critical flow, including failure, recovery, permissions, support,
  loading, empty, success, and constrained-device behavior.
- Use existing design systems only after the workflow and information architecture are
  understood. Map them to the product; do not let them dictate the product model.
- Revise after each critic pass. Autonomous runs cannot waive critical/major findings;
  human-gated risk acceptance must be exact, scoped, and allowed by policy.

## Exit evidence

Engineering handoff may begin only when the record contains completed UX, interaction,
IA, two wireframes, interface-system specification and specimen, representative screen, component and state
decisions, mode-specific design readiness, accessibility evidence, resolved findings, and
trace links. Material step-12–14 divergence from the approved/passed package reopens step 11.
