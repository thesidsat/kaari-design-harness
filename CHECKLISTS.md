# Harness checklists

These are judgment prompts for makers, critics, and decision owners. They are not a shell
gate and do not replace inspection of the evidence or product.

## Process integrity

- [ ] `KAARI-RUN.yaml` contains all 19 canonical steps in order.
- [ ] Completed steps form a contiguous prefix, followed by the current step and pending work.
- [ ] The five living evidence files exist.
- [ ] Every required critic review has a fresh runtime task ID distinct from the maker and
  from earlier critic tasks.
- [ ] Review outcomes and open critical/major findings agree with progress.
- [ ] Direction, design-readiness, environment, and terminal decisions use the authority
  required by the mode active at that step.
- [ ] Final production begins only after the environment decision and is verified before
  step 17.
- [ ] The run does not claim production publishing or deployment.
- [ ] The progress record truthfully reflects the evidence and decisions.

## Discovery and research

- [ ] The problem, intended outcome, users, affected non-users, user goal, business goal,
  constraints, risk, jurisdiction, and decision owners are clear.
- [ ] Facts, assumptions, unknowns, constraints, and non-goals remain distinguishable.
- [ ] Research questions are tied to decisions.
- [ ] User, sector/domain, competitor, complete product-flow, visual, and interface-system
  research all ran.
- [ ] Consequential claims trace to dated, applicable sources with limitations visible.
- [ ] Pivotal claims are triangulated; high-stakes claims use current primary authority and
  qualified human review.
- [ ] Visual references include actual product observation and produce materially different
  rendered territories rather than copied compositions or prose-only moodboards.
- [ ] `awesome-design-md`, if used, supplied only relevant leads and was not treated as
  independent triangulation.
- [ ] A fresh critic challenged the synthesis before the direction decision.

## Design

- [ ] The UX model covers actors, objects, lifecycles, permissions, workflows, and handoffs.
- [ ] Interaction and information architecture arise from the product rather than a default shell.
- [ ] Project-specific annotated wireframes cover every promised surface: intended formats
  and sequences for static work, and the same critical workflow at wide/narrow layouts for
  interactive work.
- [ ] The interface-system specification is sourced and product-specific.
- [ ] A rendered specimen and representative high-fidelity output for every materially
  different promised class/channel make the system inspectable before final production.
- [ ] Components and states follow real tasks, data, semantics, errors, and recovery.
- [ ] Accessibility was reviewed independently and unresolved critical/major findings block progress.

For design readiness, the critic inspects the rendered work and answers:

- [ ] Does it fit the brief, users, constraints, and selected direction?
- [ ] Is the promised output demonstrated convincingly, with no placeholder standing in
  for the product's core value?
- [ ] Does it show credible benchmark-aware craft in hierarchy, composition/rhythm,
  typography, imagery/content, and channel fit while remaining specific and original?
- [ ] Is it free of visible defects?
- [ ] Does the composition or workflow remain coherent across intended formats and
  wide/narrow layouts where applicable?
- [ ] Are accessibility and trust handled credibly?

Any unchecked answer means `changes_required`, followed by maker revision and a fresh
critic recheck.

## Production and evaluation

- [ ] The handoff defines actual deliverables, channels/viewports, formats, assets, owners,
  production constraints, and only the technical contracts the work needs.
- [ ] The environment decision follows existing source/design/repository evidence or a
  comparison of viable greenfield options.
- [ ] Static outputs are inspected in their intended channel; interactive outputs cover
  critical behavior, meaningful states, errors, recovery, responsive behavior, and accessibility.
- [ ] Relevant export, render, channel-preview, build, behavior, performance/file-weight,
  and accessibility checks are reproducible.
- [ ] The critic inspects every actual deliverable, operates interactive work, and verifies
  corrected findings.
- [ ] User-facing surfaces contain no harness IDs, fixtures, state labs, or debug controls.
- [ ] Publishing/handoff/deployment planning covers approvals, access, source/export files,
  preview, analytics, support, withdrawal/rollback, and relevant operations without execution.

## Terminal decision

- [ ] Critical and major findings are resolved or handled by an allowed named-human decision.
- [ ] Human-gated mode records `ready`, `hold`, or `partial_rollout`; autonomous mode records
  only `non_production_only`.
- [ ] Any production use of autonomous work has named-human ratification of relevant earlier decisions.
- [ ] Production publishing and deployment remain outside Kaari.
