# Harness checklists

These gates apply across all domains and runtimes. Domain-specific references add stricter
checks; they cannot remove these baselines.

## Flow integrity gate

- [ ] `KAARI-RUN.yaml` contains all 19 canonical steps in order.
- [ ] Exactly the first incomplete step is active; no later step is complete.
- [ ] The evidence file for every completed step has its matching completed section marker
  and `completed_by` is the canonical maker/critic identity.
- [ ] `product-maker` and `product-critic` are distinct identities.
- [ ] Every critic checkpoint has a fresh runtime receipt with distinct agent/task ID,
  validator-computed input digest, configured model, ordered timestamps, local imported
  result, and hook/child-thread runtime verification.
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
  source-bound rendered territory boards instead of prose or one copied composition.
- [ ] The complete pinned 74-ID Awesome DESIGN.md manifest was passed and dispositioned;
  at least six entries across three contexts were deep-read, digest-registered, and treated
  as one secondary publisher rather than independent triangulation.
- [ ] Each territory binds direct observed-product evidence and records comparable design
  DNA, evidence-derived composition variance/motion intensity/visual density, a distinct
  structural fingerprint, and adopt/adapt/reject differences from every selected reference;
  every selected secondary corpus entry carries its mapped underlying source and observation.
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
- [ ] PNG evidence decodes to the claimed dimensions, has visible nonblank pixels, contains
  no trailing bytes, and is pixel-distinct wherever materially different output is claimed.
- [ ] A sourced interface-system specification has the required concrete sections, stable
  rule/pattern/decision IDs, and a visible responsive HTML specimen plus source-bound raster
  capture covering the core patterns.
- [ ] A representative high-fidelity product screen is rendered wide and narrow; it is not
  a component gallery, debug lab, or renamed generic card grid.
- [ ] The selected palette/type/spacing/grid/shape/icon/imagery/motion/component system is
  locked before screen expansion; proof integrity and fake-chrome checks are recorded.
- [ ] Interface-system specimen and representative product evidence each have separate
  decoded wide/narrow captures; autonomous mode preserves a hashable first-pass archive.
- [ ] Human-gated design readiness names the exact package, or autonomous mode has an
  initial critic `changes_required`, a maker revision, and a fresh critic recheck with all
  eight visual-quality dimensions at 4/5 or better.
- [ ] Critic receipts bind computed input digests to exact nonempty outcomes, findings, and
  runtime transcript references; first-pass completion precedes recheck start and decisions
  cannot predate their required critic evidence.
- [ ] Critical and major findings are resolved or escalated.
- [ ] User-critical paths have behavior-level tests.
- [ ] Meaningful states have stories or fixtures: default, loading, empty, error,
  permission-denied, success, and recovery where applicable.
- [ ] Accessibility, responsive behavior, privacy, and security implications were reviewed.
- [ ] Browser evaluation includes full-page captures and DOM overflow/overlap/reflow checks
  at 320, 390, 768, and 1440 CSS-pixel widths, plus performed critical outcomes.
- [ ] Product UI contains no visible harness IDs, fixture labels, state labs, or QA controls.
- [ ] The critic's negative sweep found no unresolved generic structural fingerprint,
  single-brand imitation, fabricated proof, arbitrary token drift, fake chrome, or
  design-to-code drift.
- [ ] Evaluation results meet the domain pack thresholds.

## Release gate

- [ ] Build, typecheck, lint, tests, and evaluation suite pass.
- [ ] The implementation entry is visible working UI, and verification/evaluation bind the
  required behavior/state IDs, viewports, accessibility evidence, commands, and finding recheck.
- [ ] Implementation verification compares structure, typography, spacing/density,
  component language, section rhythm, tokens, and responsive recomposition to the exact
  approved step-11 package; material design drift is resolved or reopens design readiness.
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
