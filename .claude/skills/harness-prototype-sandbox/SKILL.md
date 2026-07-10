---
name: harness-prototype-sandbox
description: Build a reversible, local, non-production product prototype as evidence when a user explicitly asks for a working experience but the canonical lifecycle is stopped at an unapproved human gate. Use for single-prompt dogfood runs, early concept testing, and throwaway learning builds; never use it to advance a lifecycle stage, approve a framework, or deploy.
---

# Harness Prototype Sandbox

Produce useful evidence without pretending that the product lifecycle advanced.

## Entry conditions

Use this skill only when all are true:

- the user explicitly asked to build, prototype, try, or dogfood a working experience;
- the current lifecycle gate remains unapproved;
- the work can stay local, reversible, isolated, and non-production;
- the sandbox action itself is classified low-risk without lowering the lifecycle's
  product/domain risk;
- the work uses no real customer data, secrets, destructive actions, regulated decisions,
  shared contracts, or production infrastructure.

Treat the user's explicit build request as authorization for the sandbox only. It is not
approval of feature intent, product direction, framework, implementation, or release.

## Sandbox boundary

1. Create every persistent prototype artifact under `prototypes/<run-id>/`. Temporary
   verification tooling may use the operating system's temporary directory and must be
   removed afterward. Do not write canonical lifecycle outputs under `artifacts/`,
   `reviews/`, `evaluations/`, or `decisions/`.
2. Keep `work-item.yaml.current_stage` unchanged. Do not create an approved gate record or
   request a lifecycle transition.
3. Prefer the simplest locally available stack. Record the choice as provisional; do not
   change the approved repository stack or shared packages.
4. Use synthetic data. Do not use credentials, paid services, production APIs, migrations,
   DNS, CI/CD, app stores, external publication, or deployment.
5. Make the prototype disposable. Default expiry is seven days and must never exceed
   fourteen days without fresh human authorization.
6. Verify locally with the smallest meaningful build, behavior, responsive, and
   accessibility checks. Record commands and results rather than claiming success.

## Required prototype manifest

First write `prototypes/<run-id>/BOOTSTRAP.md` containing the source prompt, requested
outcome, explicit facts, provisional assumptions, unknowns, intended user, initial risk,
production intent, lifecycle risk tier, and any supplied owner or approval metadata. This
bootstrap supports the prototype only and does not satisfy the lifecycle's
`context_memory` output.

Then write `prototypes/<run-id>/PROTOTYPE.md` before implementation with this metadata:

```yaml
status: prototype_evidence
lifecycle_stage_at_start: <current-stage>
gate_status: needs_human_decision
lifecycle_approved: false
may_advance_lifecycle: false
production_bound: false
authorizes_deployment: false
framework_status: provisional
authorization_basis: explicit_user_build_request
authorization_actor: <authenticated-user-or-conversation-user>
decision_owner: <named-human-or-unresolved>
authorization_scope: sandbox_only
authorization_rationale: <why-the-user-requested-a-build>
prototype_risk_tier: low
lifecycle_risk_tier: <unknown|low|medium|high|critical>
created_at: <RFC3339-UTC>
expires_at: <RFC3339-UTC-within-fourteen-days>
```

Below the metadata, record the source prompt, intended learning, facts, provisional
assumptions, unknowns, chosen stack, sandbox path, and forbidden uses. Add a visible
`Prototype evidence — not production` marker in the experience when someone could mistake
the output for a releasable product.

## Build loop

1. Derive only the minimum provisional product and UX assumptions required to render a
   coherent experience; label each assumption.
2. Create two materially different directions when the choice affects the learning goal,
   then select one provisionally and record why.
3. Implement the smallest end-to-end experience that can answer the learning question.
4. Cover meaningful default, loading, empty, error, focus, responsive, and reduced-motion
   behavior where applicable.
5. Run local verification and write `prototypes/<run-id>/HARNESS-TRACE.md` with agents and
   skills used, assumptions, files changed, commands, results, friction, unresolved risks,
   and the still-required human decision.

## Exit and promotion

Return the prototype path, learning evidence, verification, expiry, blocked lifecycle
gate, and named decision needed. Never move prototype code into canonical implementation
or describe it as approved. After the normal gates close, treat the prototype as untrusted
input: re-evaluate framework choice, rewrite or adopt deliberately, and generate fresh
implementation evidence.
