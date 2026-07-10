---
name: product-design
description: Turn approved product research and a human-selected direction into an evidence-led experience model, interaction model, information architecture, annotated wireframes, design language, component reasoning, state coverage, and accessibility evidence. Use after research synthesis is approved and before engineering handoff for new products, features, redesigns, or prototypes; also use when an existing design lacks traceability, meaningful states, responsive behavior, or independent design review.
---

# Product Design

Design the product from approved evidence. Complete steps 6–14 in order; record each
step in the run's product record rather than creating process files merely to prove work
happened.

## Required inputs

- Approved research synthesis and source register
- At least three materially distinct design territories derived from independent references
- Named human decision selecting the product direction and territory
- Product context, constraints, success measure, roles, permissions, and critical workflows
- Existing product and design-system context, when applicable

If research is unapproved, the direction is unselected, or a critical product rule is
unknown, stop and return to the owning step. Never let an agent choose product direction
or turn an assumption into a fact.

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
5. **Step 10 — Annotated wireframe.** Produce a project-specific neutral wireframe for
   critical workflows and states. Continue with
   [experience-structure.md](references/experience-structure.md).
6. **Step 11 — Design language.** Translate the selected territory into a coherent,
   accessible visual and behavioral system. Read
   [visual-and-component-reasoning.md](references/visual-and-component-reasoning.md).
7. **Step 12 — Component reasoning.** Derive component boundaries and variants from tasks,
   data, semantics, and states rather than assembling a generic kit. Continue with
   [visual-and-component-reasoning.md](references/visual-and-component-reasoning.md).
8. **Step 13 — State generation.** Define realistic fixtures and transitions for all
   meaningful states. Continue with
   [visual-and-component-reasoning.md](references/visual-and-component-reasoning.md).
9. **Step 14 — Accessibility.** Have the critic independently audit the designed
   experience and responsive behavior. Read
   [accessibility-review.md](references/accessibility-review.md). Resolve blocking findings.

Do not combine, reorder, or mark a step complete from prose alone. A step closes only when
its required evidence is inspectable and linked to the approved research, constraint, or
human decision that supports it.

## Working rules

- Separate observed evidence, decisions, assumptions, and open questions.
- Cite the finding or constraint behind every consequential design decision.
- Ask the human when multiple choices materially change scope, risk, or product direction.
- Never default to a dashboard, sidebar, card grid, CRUD table, or fashionable visual style.
- Design the complete critical flow, including failure, recovery, permissions, support,
  loading, empty, success, and constrained-device behavior.
- Use existing design systems only after the workflow and information architecture are
  understood. Map them to the product; do not let them dictate the product model.
- Revise after each critic pass. Critical and major findings block engineering handoff
  unless a named human explicitly accepts the risk with rationale.

## Exit evidence

Engineering handoff may begin only when the product record contains the completed UX,
interaction, IA, wireframe, design-language, component, and state decisions; both critic
reviews; responsive and accessibility evidence; resolved or accepted findings; and trace
links from research through design decisions.
