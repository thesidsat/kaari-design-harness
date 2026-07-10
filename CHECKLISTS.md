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

## Quality gate

- [ ] At least one independent specialist review ran.
- [ ] Critical and major findings are resolved or escalated.
- [ ] User-critical paths have behavior-level tests.
- [ ] Meaningful states have stories or fixtures: default, loading, empty, error,
      permission-denied, success, and recovery where applicable.
- [ ] Accessibility, responsive behavior, privacy, and security implications were reviewed.
- [ ] Evaluation results meet the domain pack thresholds.

## Release gate

- [ ] Build, typecheck, lint, tests, and evaluation suite pass.
- [ ] Environment variables and data boundaries are documented.
- [ ] Observability, audit events, and analytics are mapped to user actions.
- [ ] Rollback, migration, feature-flag, and incident paths are documented.
- [ ] Documentation and changelog match the public contract.
- [ ] Named human owner records ready / hold / partial rollout with rationale.

## Open-source gate

- [ ] License, contribution guide, code of conduct, security policy, and support policy exist.
- [ ] Examples are runnable without private credentials.
- [ ] Domain pack claims distinguish guidance from legal, medical, financial, or safety advice.
- [ ] No customer data, secrets, private prompts, or proprietary evaluation fixtures are committed.
- [ ] Changes to core schemas and pack contracts have migration notes.
- [ ] `scripts/check-package.sh` validates required skills, agents, runtime mirrors,
      examples, and the no-Python package boundary before release.
