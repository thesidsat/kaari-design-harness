# Harness checklists

These gates apply across all domains and runtimes. Domain-specific references add stricter
checks; they cannot remove these baselines.

## Flow integrity gate

- [ ] `KAARI-RUN.yaml` contains all 19 canonical steps in order.
- [ ] Exactly the first incomplete step is active; no later step is complete.
- [ ] The evidence file for every completed step has its matching completed section marker
  and `completed_by` is the canonical maker/critic identity.
- [ ] `product-maker` and `product-critic` are distinct identities.
- [ ] Execution mode, revision, authority source, scope, ceiling, and effective step are recorded.
- [ ] A mode switch is prospective and preserves completed decision authority.
- [ ] `skills/kaari/scripts/check-flow.sh <work-root>` passes.

## Intake gate

- [ ] Problem is stated independently from the requested solution.
- [ ] Target users, stakeholders, and affected non-users are named.
- [ ] Business goal and user goal are separate.
- [ ] Facts, assumptions, unknowns, constraints, and non-goals are labeled.
- [ ] At least three candidate success metrics are proposed.
- [ ] Domain, jurisdiction, risk tier, and decision owner are recorded.

## Context gate

- [ ] A context record captures what is known about the product and domain.
- [ ] A domain pack is selected and versioned only when one is needed or explicitly requested.
- [ ] User roles, permissions, terminology, lifecycle states, and critical objects are known.
- [ ] Applicable regulations, policies, safety constraints, and data sensitivity are listed.
- [ ] Unknown or disputed rules are routed to a domain steward.
- [ ] Missing domain context is visible; no generic fallback conceals it.

## Artifact gate

- [ ] Artifact uses the canonical schema or template.
- [ ] Inputs, outputs, owner, reviewer, status, and evidence are present.
- [ ] Trace links connect requirements → decisions → implementation → tests.
- [ ] Open questions are explicit and assigned.
- [ ] Version and provenance are recorded.

## Research gate

- [ ] Discovery unknowns are converted into research questions tied to decisions.
- [ ] Research depth, jurisdiction, date horizon, methods, owners, and stop conditions are set.
- [ ] User, sector, competitor, product-flow, visual, and interface-system tracks ran.
- [ ] Every claim traces to a source register with date, class, applicability, confidence,
  limitations, and access/copyright notes.
- [ ] Primary evidence, validated research, observed product references, visual inspiration,
  and AI-generated material remain separate.
- [ ] Pivotal claims are triangulated; regulatory, safety, clinical, and policy claims use
  current primary authority and qualified human review.
- [ ] Competitors include direct, indirect, substitute, and analogous approaches; complete
  flows include errors, recovery, support, permissions, and offline/service handoffs.
- [ ] Visual references span multiple independent sources and yield at least three distinct
  territories instead of one copied or generic-AI composition.
- [ ] Interface-system research uses at least three independent sources and records concrete
  wide/narrow/state evidence for typography, grid, spacing/density, mobile IA, forms/errors,
  disclosure/FAQ, trust/proof, accessibility, and token relationships.
- [ ] Contradictions, negative evidence, stale sources, and inaccessible areas are visible.
- [ ] The step-5 decision has valid mode-specific authority, actor, scope, rationale, and evidence.

## Quality gate

- [ ] At least one independent specialist review ran.
- [ ] Distinct inspectable wide and narrow SVG wireframes visibly cover shared flow/state IDs
  and numbered constraints; descriptions, comments, hidden groups, and zero-size geometry do not count.
- [ ] Wide and narrow raster captures bind the exact SVG digest, viewport, and render tool.
- [ ] A sourced interface-system specification has the required concrete sections, stable
  rule/pattern/decision IDs, and a visible responsive HTML specimen plus source-bound raster
  capture covering the core patterns.
- [ ] Human-gated design readiness names the exact package, or autonomous mode has an
  adversarial critic render/relabel/core-pattern pass with no open critical/major findings.
- [ ] Critical and major findings are resolved or escalated.
- [ ] User-critical paths have behavior-level tests.
- [ ] Meaningful states have stories or fixtures: default, loading, empty, error,
  permission-denied, success, and recovery where applicable.
- [ ] Accessibility, responsive behavior, privacy, and security implications were reviewed.
- [ ] Evaluation results meet the domain pack thresholds.

## Release gate

- [ ] Build, typecheck, lint, tests, and evaluation suite pass.
- [ ] The implementation entry is visible working UI, and verification/evaluation bind the
  required behavior/state IDs, viewports, accessibility evidence, commands, and finding recheck.
- [ ] Environment variables and data boundaries are documented.
- [ ] Observability, audit events, and analytics are mapped to user actions.
- [ ] Rollback, migration, feature-flag, and incident paths are documented.
- [ ] Documentation and changelog match the public contract.
- [ ] Human-gated mode records ready / hold / partial rollout, or autonomous mode records
  only `non_production_only`.
- [ ] Production release after autonomous work ratifies its research, design, and technical decisions.

## Open-source gate

- [ ] License, contribution guide, code of conduct, security policy, and support policy exist.
- [ ] Examples are runnable without private credentials.
- [ ] Domain pack claims distinguish guidance from legal, medical, financial, or safety advice.
- [ ] No customer data, secrets, private prompts, or proprietary evaluation fixtures are committed.
- [ ] Changes to core schemas and pack contracts have migration notes.
- [ ] `scripts/check-package.sh` validates required skills, agents, runtime mirrors,
  examples, and the no-Python package boundary before release.
