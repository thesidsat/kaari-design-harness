# Kaari Control-Plane Contract

This file explains how the canonical lifecycle registry is interpreted. It does not
define stage order. Stage IDs, order, required outputs, gate policies, and transitions
are authoritative only in `lifecycle.yaml`.

## Authority boundaries

| Concern | Sole authority |
|---|---|
| Stage IDs, order, primary agent/skill, capability, output, reviewer policy, gate, transition | `lifecycle.yaml` |
| Stage procedure, templates, references, validation, acceptance criteria | The selected skill |
| Permissions, isolation, allowed capabilities, ownership, stop and escalation behavior | The selected agent |
| Mode, risk, product context, production intent, escalation, and named owners | The work-item record |
| Current stage, artifact ID/version, producer/reviewer identities, implementation contributors | The work-item record |
| Artifact bytes and evidence bytes | Files under the work-item root at registry-defined paths |

The registry's `agent` and `skill` fields are executable IDs that must resolve to exact
frontmatter names. Supporting agents or skills may be added from context, but the primary
route is never inferred from prose. Skills must not declare `next_stage`. Agents must not
reproduce the ordered lifecycle.
Human-readable documentation may explain a capability, but it cannot redefine routing.

## Transition guard

A stage advances only when all of these are true:

1. The required output exists at the registry path; its recorded SHA-256 matches its bytes.
2. Every registry-required evidence path is named by the gate, exists under the work-item
   root, and has a SHA-256 matching the bytes approved by that gate.
3. The producer and reviewer are different identities.
4. The gate fields match authoritative work-item state, including the resolved identities.
5. The gate record matches the registry's gate policy and requested transition.
6. Any required human decision is made by the stage's named owner, with rationale and timestamp.
7. High or critical risk, shared-foundation changes, regulated behavior, destructive or
   permission-changing actions, and release decisions are human-gated regardless of mode.

An approval applies to one artifact version. A changed artifact requires a new gate record.
Store gate records under `decisions/<stage-id>-gate-v<version>.yaml` and validate them before
updating current stage:

```sh
scripts/validate-gate.sh decisions/<stage-id>-gate-v<version>.yaml <work-item-root>
```

The validator recomputes both the artifact digest and the recorded `work_item_digest`,
then treats `<work-item-root>/work-item.yaml` as authoritative. The work-item digest binds
the exact owner, stage, identities, production intent, and append-only contributor snapshot
used for the decision. A gate cannot lower its own mode or risk, change its owner, swap
its producer or reviewer, or claim a different artifact version.

## Non-advancing prototype evidence

`prototype-builder` plus `harness-prototype-sandbox` is an optional supporting pair, not a
lifecycle stage. The orchestrator may invoke it only for an explicit, reversible,
low-risk, local, non-production build request while leaving the current human gate open.
It writes only under `prototypes/<run-id>/`, creates no approved gate record, keeps
`current_stage` unchanged, and cannot satisfy a registered output or authorize deployment.

The prototype manifest records both `prototype_risk_tier` and `lifecycle_risk_tier`.
Only the sandbox action must be low-risk; the product/domain risk remains authoritative
and cannot be lowered to enable prototyping. High/critical, regulated, destructive,
security-sensitive, or real-data behavior remains outside the exception.

An unmade decision is recorded as a `needs_human_decision` trace with a null transition,
not as a gate decision and not as release-only `hold`. An initial prompt may authorize
the sandbox scope, but cannot pre-approve a future lifecycle artifact that has no version
or digest yet.

## Portable record profile

The bundled shell validators accept the deliberately constrained **Kaari YAML profile**,
not arbitrary YAML. It supports flat scalar mappings, the lifecycle's stage sequence,
the work item's `domain` mapping, structured evidence items (`path` then `digest`), and a
block list of implementation contributors. Keys must be unique; tabs, aliases, tags,
flow objects, and unknown keys are
rejected. String scalars may be unquoted or wrapped in double quotes; integers, booleans,
and `null` use native unquoted YAML forms. The JSON Schemas are the interoperability
contracts for tools that use a full YAML or JSON parser.

## Implementation-environment gate

Target surface, existing-versus-greenfield status, repository evidence, and hard
constraints are captured during context discovery. Final language, framework, versions,
rendering, state/data, styling, package, repository, test, device, localization, and
performance choices are made after technical handoff.

| Product context | Mode | Choice | Required decision |
|---|---|---|---|
| Existing | A | Keep the evidenced stack | Record the observation; it is not production approval |
| Existing | B | Keep the evidenced stack | Named technical-owner approval |
| Existing | Any | Change the stack | Mode B plus named technical-owner approval |
| Greenfield | A | Provisional prototype stack | Non-production record with a future UTC expiry |
| Greenfield | B | Production-bound stack | Named technical-owner approval |

Framework choice is therefore part of the lifecycle, at `implementation_environment`,
after technical handoff and before implementation planning. Existing-stack observations
may advance in Mode A only as `recorded`; every other advancing stage decision is
`approved`. Mode A cannot be production-bound. A provisional choice requires a future
UTC expiry and cannot silently become an approved production environment.

## Implementation close requirements

The implementation stage is a bounded vertical-slice loop. It cannot close without a
code-change manifest, test evidence, a verification report, unresolved findings, a gate
record, and a non-empty `implementation_contributors` list containing the implementation
producer. That contributor list is append-only through release. Retry limits and further
escalation belong to the implementation skill.

## Deployment boundary

`deployment_planning` produces a plan only. It may document environments, CI/CD,
secrets, migrations, observability, smoke tests, rollout, rollback, incidents, and
ownership. It cannot deploy or authorize production deployment. Actual deployment is an
external action after independent review, evaluation, and the named-human release decision.

## Review and evaluation

Per-stage review checks one artifact against its contract. `independent_review` is a
cross-artifact integration audit by someone who did not contribute to implementation.
`evaluation` runs contract, task, domain, quality, and adversarial checks. The work-item
record lists implementation contributors; neither the integration-review producer nor
reviewer may be in that list. Neither review nor evaluation can make the release decision.
