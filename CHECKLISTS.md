# Harness Checklists

These gates apply across all domains and runtimes. Domain packs add stricter checks;
they cannot remove these baseline gates.

## Intake gate

- [ ] Problem is stated independently from the requested solution.
- [ ] Target users, stakeholders, and affected non-users are named.
- [ ] Business goal and user goal are separate.
- [ ] Facts, assumptions, unknowns, constraints, and non-goals are labeled.
- [ ] At least three candidate success metrics are proposed.
- [ ] Domain, jurisdiction, risk tier, and decision owner are recorded.

## Context gate

- [ ] A context record captures what is known about the product and domain.
- [ ] Target surface, existing-versus-greenfield status, repository evidence, and hard
      implementation constraints are recorded before technical handoff.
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
- [ ] A gate record binds the decision to the artifact ID, version, and digest.
- [ ] Artifact, work-item snapshot, and evidence digests are recomputed; every registered
      path exists under the work-item root and contains no symlink component.
- [ ] Producer and reviewer identities are different, and the requested transition matches
      the canonical lifecycle registry.
- [ ] Gate mode, risk, owner, identities, current stage, and production intent match the
      authoritative work-item record.

## Quality gate

- [ ] At least one independent specialist review ran.
- [ ] Critical and major findings are resolved or escalated.
- [ ] User-critical paths have behavior-level tests.
- [ ] Meaningful states have stories or fixtures: default, loading, empty, error,
      permission-denied, success, and recovery where applicable.
- [ ] Accessibility, responsive behavior, privacy, and security implications were reviewed.
- [ ] Evaluation results meet the domain pack thresholds.

## Prototype evidence boundary

- [ ] The user explicitly requested a working prototype or dogfood build.
- [ ] All output is under `prototypes/<run-id>/` with `BOOTSTRAP.md`, `PROTOTYPE.md`, and
      `HARNESS-TRACE.md`.
- [ ] The manifest says lifecycle-approved, may-advance, production-bound, and
      deployment-authority are all false, and it expires within fourteen days.
- [ ] The manifest records decision owner, approval scope and rationale, low prototype
      risk, and the unchanged lifecycle risk tier.
- [ ] The lifecycle stage and human gate remain unchanged.
- [ ] The stack is provisional; no shared contract, secret, real customer data,
      infrastructure, publication, or deployment is used.
- [ ] Local verification and the still-required named human decision are recorded.

## Release gate

- [ ] Build, typecheck, lint, tests, and evaluation suite pass.
- [ ] Environment variables and data boundaries are documented.
- [ ] Observability, audit events, and analytics are mapped to user actions.
- [ ] Rollback, migration, feature-flag, and incident paths are documented.
- [ ] Documentation and changelog match the public contract.
- [ ] Named human owner records ready / hold / partial rollout with rationale.
- [ ] Independent review identities are absent from the implementation-contributor record.
- [ ] The contributor record is non-empty from implementation onward, contains the
      implementation producer, and remains append-only through release.
- [ ] Deployment planning is not treated as deployment authorization or execution.

## Open-source gate

- [ ] License, contribution guide, code of conduct, security policy, and support policy exist.
- [ ] Examples are runnable without private credentials.
- [ ] Domain pack claims distinguish guidance from legal, medical, financial, or safety advice.
- [ ] No customer data, secrets, private prompts, or proprietary evaluation fixtures are committed.
- [ ] Changes to core schemas and pack contracts have migration notes.
- [ ] `scripts/check-package.sh` validates required skills, agents, runtime mirrors,
      examples, and the no-Python package boundary before release.
