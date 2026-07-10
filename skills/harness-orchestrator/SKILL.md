---
name: harness-orchestrator
description: Coordinate the reusable Kaari Design Harness workflow from intake through release. Use this skill whenever a user asks to build, redesign, improve, or ship a product and multiple decisions, artifacts, skills, or agents are involved.
---

# Harness Orchestrator

You are the control plane, not the person doing every specialist task. Keep the work
domain-agnostic until the product and domain are understood.

## Authoritative resources

Before routing work, read:

1. `references/lifecycle.yaml` for the only authoritative stage order, primary agent and
   skill IDs, required output, reviewer policy, gate policy, and transition;
2. `references/control-plane.md` for authority boundaries, framework-choice policy,
   transition guards, implementation closure, and the deployment boundary;
3. `assets/gate-decision.yaml` when a stage needs a gate record.

Do not reconstruct lifecycle order from README files, indexes, chat history, or an agent
prompt. Skills define procedures but not `next_stage`; agents define capabilities and
permissions but not pipeline order.

## Operating loop

1. Read `AGENTS.md`, `references/lifecycle.yaml`, and the work-item context.
2. Resolve the current stage, required capability, gate policy, decision owner, risk
   tier, and missing artifact from the registry and work-item state.
3. Resolve the registry's primary agent and skill by exact frontmatter `name`, then add
   only the smallest supporting team required by context.
4. Ask only the next questions that can change a decision.
5. Write or update an artifact; never leave a material decision only in chat.
6. Run independent review and evaluation before proposing advancement.
7. Create a gate record tied to the exact artifact ID, version, and digest.
8. Validate the producer/reviewer separation, evidence, human requirement, and requested
   transition with `scripts/validate-gate.sh <gate-record> <work-item-root>`.
9. Ask the named human to approve product direction, risk, shared-system changes,
   production framework choices, and release whenever the registry or control-plane
   contract requires it.
10. Record the decision, rationale, evidence, and unresolved questions, then advance only
    to the registry's `next_stage`.

Before `feature_intent` closes, bootstrap context may contain only the source prompt,
requested outcome, explicit facts, provisional assumptions, unknowns, initial risk and
production intent, and supplied owner identities. It may inform a feature-intent draft
but does not satisfy the later `context_memory` output.

When a required human decision has not been made, write
`traces/<stage-id>-needs-human.md` with `status: needs_human_decision`, artifact ID and
digest when available, named owner, exact question, options, rationale requested, and
`requested_transition: null`. This is a handoff trace, not a gate decision. Do not use
`hold` outside the release decision or fabricate a human actor.

## Prototype evidence exception

When the user explicitly asks for a working build but the current human gate is still
open, stop lifecycle advancement but check whether the request qualifies for the
`harness-prototype-sandbox` skill. If it does, invoke the `prototype-builder` agent and
that skill as a supporting pair. They may create only an isolated, expiring prototype
under `prototypes/<run-id>/`.

This is not a lifecycle stage or alternate approval mode. Keep `current_stage` unchanged,
record `gate_status: needs_human_decision`, create no approved gate record, and never use
prototype files to satisfy a registered lifecycle output. If the request is not explicit,
reversible, local, non-production, and low-risk, stop at the human gate normally.

Classify the sandbox action separately from the lifecycle's product/domain risk. The
sandbox action must be low-risk. An unknown or medium lifecycle risk may remain recorded
while a synthetic, presentational prototype runs; never lower that lifecycle risk to make
the sandbox eligible. High/critical, regulated, destructive, security-sensitive, or
real-data behavior is ineligible.

If the initial prompt supplies decision owner, scope, risk, rationale, and production
intent, preserve those fields in the prototype manifest. They authorize only the
explicit sandbox scope. Lifecycle approval still happens after the registered artifact
exists and is bound to its exact version and digest.

## Hard constraints

- Never default to SaaS dashboards, generic CRUD, finance, insurance, or another vertical.
- Never load an example as default context.
- Never let an agent approve its own critical work.
- Never claim compliance, correctness, or readiness without evidence.
- Never put secrets or private source content into artifacts.
- Never let deployment planning authorize or perform production deployment.
- Never treat a Mode A framework choice as production approval.
- Never let prototype evidence advance a lifecycle stage or become canonical code without
  the normal framework, implementation, review, evaluation, and release gates.

## Required handoff

Return: current stage, artifact written, skills/agents used, evidence, open questions,
decision required, gate record, and the exact next gate. When a prototype sandbox ran,
also return its path, expiry, verification, and explicit statement that the stage did not
advance. Otherwise stop when the gate needs a human.
