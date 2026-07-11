# Product design reasoning flow

`skills/kaari/references/flow.yaml` defines Kaari's exact 19-step sequence. Every step is
mandatory, even when several fit in one conversation. `KAARI-RUN.yaml` is the plain progress
record; evidence and independent review determine whether a step is actually complete.

## 1. Feature intent

Understand the problem before the requested solution: users and affected non-users, user
and business goals, constraints, success, non-goals, domain, jurisdiction, risk, owners,
facts, assumptions, and unknowns.

## 2. Context memory

Build the living context: product, roles, permissions, language, objects and lifecycles,
current workflow, brand and design system, repository evidence, policy, data sensitivity,
feedback, analytics, accessibility, and disputed rules.

## 3. Research plan

Turn unknowns into decision-linked questions. Set depth, methods, six tracks, jurisdiction,
date horizon, evidence needs, stop conditions, and inaccessible areas.

## 4. Six-track research

Research users, sector/domain, competitors and substitutes, complete product flows, visual
benchmarks, and interface systems. Observe real behavior including permissions, errors,
recovery, support, offline/timeout, and service handoffs. Keep claims dated and traceable;
triangulate pivotal claims.

`awesome-design-md` may supply relevant leads, but it is optional and never a mandatory
inventory or independent triangulation by itself.

## 5. Research synthesis and direction

Separate facts, interpretations, implications, recommendations, contradictions, and
unknowns. Present materially different product approaches and three distinct rendered
visual territories for the same representative product surface. Connect each territory to
relevant benchmark observations and explain how it differs without copying.

A fresh critic reviews the synthesis. A named human chooses in human-gated mode; the maker
may make a bounded selection in authorized autonomous non-production mode.

## 6. UX model

Define actors, jobs, objects, relationships, lifecycle states, workflows, handoffs, and the
product's organizing idea before screens.

## 7. Assumption challenge

A fresh critic tests evidence, counter-hypotheses, exclusions, permissions, risky defaults,
simpler models, and failure conditions. Resolve critical and major findings before step 8.

## 8. Interaction model

Define user verbs, state transitions, validation, feedback, input modes, latency,
permissions, destructive actions, undo, interruption, and recovery.

## 9. Information architecture

Organize content, actions, navigation, hierarchy, disclosure, search, and role visibility
from user priorities and object lifecycles rather than a generic shell.

## 10. Project-specific annotated wireframes

Create inspectable wireframes showing the same complete critical workflow at wide and
narrow layouts. Connect relevant interface regions to data, permission, latency, validation,
accessibility, privacy, failure, recovery, responsive priority, and human handoff constraints.

## 11. Product-specific interface system and design readiness

Translate the selected direction and actual interface benchmarks into a sourced
specification, rendered specimen, and representative high-fidelity work for every
materially different promised class/channel. Show static work in its intended formats and
interactive work at wide/narrow layouts. Cover hierarchy, typography,
layout, spacing, color roles, imagery, content voice, actions, trust, forms, errors,
disclosure, states, accessibility, responsive behavior, and implementation mapping.

The fresh critic applies the six yes/no questions in `agents/product-critic.md` to the
actual rendered work. Any “no” means `changes_required`. Human-gated mode then uses the
named human's readiness decision. Autonomous mode requires an independent critic pass; any
requested correction leads to a real maker revision and a different critic task recheck.

## 12. Component reasoning

Derive component boundaries, variants, semantics, data and state contracts, and reuse from
actual tasks. Explain why each component exists and where existing foundations do not fit.

## 13. State generation

Create realistic meaningful states and transitions: loading, empty, error,
permission-denied, success, recovery, and relevant interrupted, partial, stale, offline,
timeout, conflict, long-content, localization, and constrained-layout behavior.

## 14. Accessibility

A fresh critic reviews semantics, keyboard and focus, announcements, labels, contrast,
non-color cues, motion, zoom/reflow, touch, cognitive load, responsive changes, trust, and
runtime checks still required. Serious findings block handoff.

## 15. Production and engineering handoff

Define the deliverables, channels/viewports, formats, content and asset ownership, production
constraints, acceptance evidence, and only the data, interaction, integration, permission,
privacy, performance, failure, and recovery contracts the selected surfaces require.

## 16. Environment, production, and verification

First inspect existing versus greenfield context, compare viable authoring/export or
code/runtime environments, and resolve the mode-specific decision. Then produce the actual
static assets, interactive prototype, or both. Verify each in its intended channel or
viewport, including content, crop, legibility, behavior where interactive, accessibility,
and fidelity to the passed design. An environment choice alone is incomplete.

## 17. Publishing, handoff, or deployment planning

Plan owners, approvals, accounts/access, source and export handoff, captions/alt text,
schedule, preview, analytics, support, withdrawal/rollback, and relevant runtime operations.
Do not publish or deploy production.

## 18. Independent review and evaluation

A fresh critic inspects every actual deliverable in its intended context, operates
interactive work, reruns relevant checks, answers the six quality questions, and verifies
corrections. Open critical or major findings block completion.

## 19. Terminal decision

The critic prepares the evidence. Human-gated mode records `ready`, `hold`, or
`partial_rollout`. Autonomous mode records only `non_production_only`. Production publishing
and deployment remain outside Kaari.
