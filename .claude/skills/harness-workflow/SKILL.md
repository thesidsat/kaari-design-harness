---
name: harness-workflow
description: Design a domain-specific workflow and information architecture from evidence. Use when the product involves cases, documents, approvals, handoffs, exceptions, or more than one user role.
---

# Harness Workflow

Model the real work before drawing screens.

## Cover

- actors and permissions;
- entry conditions and required inputs;
- states and transitions;
- happy path, missing data, conflict, timeout, denial, recovery, and manual fallback;
- evidence shown at the moment of decision;
- human approval boundaries;
- audit events and notification responsibilities.

Do not hide uncertainty inside a generic table or dashboard. Generate a neutral
black-and-white wireframe specifically for the current work item after its workflow and
information architecture are understood. Use arrows or numbered annotations to connect
data, API, permission, latency, validation, accessibility, privacy, failure, recovery,
and human-approval questions to the UI regions they affect. Do not reuse a blank generic
wireframe. This artifact explains structure and technical constraints; it is not the
final design system.

## Output

Write `artifacts/flow-spec.md`, `artifacts/information-architecture.md`,
`artifacts/technical-constraints.md`, and a project-specific
`artifacts/technical-constraints-wireframe.svg`. Link every important choice back to
context or a decision.
