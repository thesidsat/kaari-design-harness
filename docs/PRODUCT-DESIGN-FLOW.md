# Product design reasoning flow

This is Kaari's complete reusable flow. The executable source is
`skills/kaari/references/flow.yaml`; this document explains the substance expected at each
step. Every step remains mandatory even when several are completed in one conversation.

## 1. Feature intent

Understand the problem before the requested solution: user and business goals, users and
affected non-users, pain, constraints, candidate success measures, non-goals, domain,
jurisdiction, risk, owners, facts, assumptions, and unknowns.

## 2. Context memory

Build the living context: product, roles, permissions, terminology, objects/lifecycles,
current workflow, design system, brand, repository/stack evidence, policy, sensitive data,
feedback, analytics, accessibility, and disputed rules.

## 3. Research plan

Turn unknowns into research questions tied to decisions. Set depth, methods, tracks,
jurisdiction, date horizon, owners, evidence standards, stop conditions, and inaccessible
areas before collecting sources.

## 4. User, sector, competitive, product-flow, visual, and interface-system research

Run all six tracks. Interface-system research is mandatory and benchmarks typography,
layout/grid, spacing/density, responsive/mobile IA, forms/errors, disclosure/FAQ, trust,
states, accessibility, and token relationships. Register every claim and observation.
Competitor work covers direct, indirect,
substitute, and analogous approaches. Product-flow observation covers errors, permissions,
recovery, support, offline, and service handoffs—not only marketing screens. Visual work
uses multiple sources and the local design-reference lenses.

## 5. Research synthesis and direction decision

Separate facts, interpretations, implications, recommendations, contradictions, and
unknowns. Produce materially different product approaches and at least three distinct
visual territories. Human-gated mode uses the named owner. Explicit autonomous mode lets
the maker make a bounded non-production selection after the critic review.

## 6. UX model

Define actors, jobs, canonical objects, relationships, lifecycle states, workflows,
handoffs, and the product's organizing idea before defining screens.

## 7. Assumption challenge

An independent critic tests evidence, counter-hypotheses, exclusions, risky defaults,
permissions, simpler alternatives, and failure conditions. Critical and major findings
must be resolved before step 8.

## 8. Interaction model

Define user verbs, state transitions, validation, feedback, input modes, latency,
permissions, destructive actions, undo, retry, interruption, and recovery.

## 9. Information architecture

Organize content, actions, navigation, search, hierarchy, progressive disclosure, and
role-aware visibility from user priorities and object lifecycles—not from a generic shell.

## 10. Project-specific annotated wireframe

Produce separate inspectable wide/narrow artifacts carrying the same stable flow and state
IDs. Numbered
annotations connect UI regions to data, API, permission, latency, validation,
accessibility, privacy, failure, recovery, and human-decision constraints.

## 11. Product-specific interface system and design readiness

Translate the selected territory and interface benchmark into a sourced specification and
rendered specimen covering hierarchy, typography, grid, spacing/density, semantic color,
imagery, CTA/trust, forms/errors/disclosure, mobile IA, states, accessibility, tokens, and
rejected alternatives. Human-gated mode approves the exact package; autonomous mode
requires an adversarial critic pass before step 12.

## 12. Component reasoning

Derive boundaries, variants, composition, semantics, state/API contracts, and reuse from
actual tasks and data. Explain why each component exists and why rejected patterns do not
fit. Shared foundations require evidence and a named human decision.

## 13. State generation

Create realistic fixtures and transitions for default, loading, empty, error,
permission-denied, success, recovery, and relevant offline, timeout, conflict, partial,
stale, long-content, localization, and constrained-viewport states.

## 14. Accessibility

The critic independently reviews semantics, keyboard/focus, announcements, labels,
contrast, non-color cues, motion, zoom/reflow, touch, cognitive load, responsive changes,
and later runtime checks. Serious findings block handoff unless an allowed human-gated
decision accepts the exact risk. Autonomous mode must resolve or descope them. Material
design divergence reopens step 11.

## 15. Engineering handoff

Define system/data boundaries, state machine, APIs, permissions, privacy, events,
analytics/audit, performance, failures, fallbacks, flags, observability seams, and
behavior-level acceptance scenarios without choosing a framework.

## 16. Framework, language, implementation environment, and build

16a inspects existing versus greenfield context, compares viable environments, and resolves
the mode-specific technical decision. 16b then implements bounded vertical slices and
records build, static, behavior, state, browser/device, responsive, accessibility, and
performance verification. Environment documentation alone does not complete the step.

## 17. Deployment planning

Plan hosting/runtime, environments, CI/CD, secrets/configuration, domains, migrations,
backups, observability, smoke tests, flags, rollout, rollback, incident response, support,
and owners. Planning is not production deployment authority.

## 18. Review and evaluation

The independent critic traces intent through sources, decisions, design, code, tests, and
operations; runs the product; inspects complete states and viewports; reruns relevant
checks; and verifies corrections to severity-ranked findings.

## 19. Terminal decision

The critic prepares the evidence. Human-gated mode records ready, hold, or partial rollout.
Autonomous mode records only `non_production_only`. Actual deployment remains outside.
