---
name: product-design
description: Turn selected product research into an experience model, interaction model, information architecture, project-specific annotated wireframes for static or interactive surfaces, a sourced product-specific interface system and specimen, component/state reasoning, and independent accessibility evidence. Use after step-5 direction selection and before production handoff.
---

# Product design

Complete steps 6–14 in order. Record substantive decisions in the living product and review
artifacts; do not create extra files merely to prove a stage happened.

## Inputs and ownership

Begin only with a valid step-5 direction decision, completed six-track research, relevant
visual and interface-system benchmarks, product constraints, roles, permissions, and
critical workflows. Return unresolved pivotal facts to their owning step.

The `product-maker` owns steps 6 and 8–13. A fresh `product-critic` task owns steps 7 and
14 and reviews step 11. The critic never repairs maker work.

## Sequence

1. **Step 6 — UX model.** Define users, jobs, objects, relationships, workflows, service
   handoffs, and the product's organizing idea. Read
   [experience-structure.md](references/experience-structure.md).
2. **Step 7 — Assumption challenge.** Have a fresh critic test evidence, exclusions,
   counter-hypotheses, risk, and simpler models. Read
   [assumption-challenge.md](references/assumption-challenge.md).
3. **Step 8 — Interaction model.** Define verbs, feedback, validation, permissions,
   latency, interruption, destructive behavior, and recovery.
4. **Step 9 — Information architecture.** Organize content and navigation around the real
   workflow and object lifecycle, not a familiar shell.
5. **Step 10 — Annotated wireframes.** Create inspectable project-specific wireframes for
   every promised surface: each intended format or sequence for static work, and the same
   critical workflow, constraints, and consequential states at wide/narrow layouts for
   interactive work. A prose description or generic skeleton is incomplete.
6. **Step 11 — Interface system and readiness.** Turn the selected direction and actual
   benchmarks into a sourced product-specific specification, rendered specimen, and
   representative pre-production output for every materially different promised
   class/channel, including interactive wide/narrow layouts. Read
   [visual-and-component-reasoning.md](references/visual-and-component-reasoning.md) and
   [structural-quality.md](references/structural-quality.md).
7. **Step 12 — Component reasoning.** Derive component boundaries from tasks, semantics,
   data, behavior, and states rather than a generic kit.
8. **Step 13 — State generation.** Create realistic states and transitions for the
   critical workflow, including failure and recovery.
9. **Step 14 — Accessibility.** Have a fresh critic audit the designed workflow and carry
   unverified runtime behavior into implementation tests. Read
   [accessibility-review.md](references/accessibility-review.md).

## Design-readiness judgment

The critic inspects the actual rendered artifacts and applies the six yes/no questions in
the canonical `product-critic` role and `REVIEW.md` template. Any “no” means
`changes_required` with concrete findings; the maker revises and a fresh critic rechecks.
Do not turn these questions into numeric scores or machine heuristics.

Human-gated mode requires critic review followed by the named human's readiness decision.
Autonomous mode requires a fresh critic task to pass the work. When the critic returns
`changes_required`, the maker makes a substantive revision and a different critic task
rechecks it. Critical and major findings block advancement.

## Working rules

- Keep observed evidence, decisions, assumptions, and open questions distinct.
- Trace consequential design choices to research, constraints, or decisions.
- Model the complete critical flow: permissions, loading, empty, error, timeout/offline,
  success, recovery, support, and human handoffs where relevant.
- Demonstrate core value with credible content and output; do not use placeholders,
  fabricated metrics, invented endorsements, or debug UI as product proof.
- Use visual references as evidence and inspiration, never assets or compositions to copy.
- Use an existing design system only after the product model is understood, and explain
  where it fits or does not fit.
- Reopen readiness if later component, state, accessibility, or implementation work
  materially changes the approved system.

Production handoff begins only when the complete design chain is inspectable, the
mode-specific readiness decision is valid, accessibility has been reviewed independently,
and no critical or major finding remains open.
