---
name: kaari
description: Run Kaari's complete 19-step product-design-to-build flow in human-gated or explicitly authorized autonomous non-production mode, including research, concrete wireframes and interface systems, implementation, evaluation, and a scoped terminal decision. Use whenever a user asks to ideate, design, prototype, build, redesign, or ship a product and no later Kaari step is already validly active.
---

# Kaari

Kaari has one ordered flow, two agent roles, and no shortcut lane. A request to build is
the outcome to pursue, not permission to invent the brief or skip research.

## Load before acting

Read `references/flow.yaml` for the exact 19 steps and routes. Read
`references/assumption-policy.md` before asking questions or making a provisional choice.
Read `references/critic-launch.md` before every critic-owned step or checkpoint.
When starting a run, copy `assets/KAARI-RUN.yaml`, `assets/PRODUCT.md`, and
`assets/REVIEW.md` into the work root; the research skill supplies `RESEARCH.md` and
`SOURCES.yaml`.

## Operating loop

1. Open `KAARI-RUN.yaml` and work only on its first non-complete step.
2. Load the skill named for that step in `references/flow.yaml`.
3. Ask only questions whose answers change research, direction, risk, or implementation.
4. Produce substantive evidence in the registered living artifact. Do not create a gate
   file or a new artifact merely to prove that a conversation occurred. Replace the
   guidance inside that step's `kaari-content` boundary, remove its placeholder marker,
   and add enough new evidence for another person to review.
5. Have the role named by the flow perform its work. Change that step's embedded
   `kaari-step` marker to `complete` and set `completed_by` to the matching resolved
   maker/critic identity only after the evidence is reviewable.
6. `product-maker` owns production;
   `product-critic` owns independent challenge and writes only to `REVIEW.md`.
7. A critic name in a file is not independence. Launch a fresh runtime subagent, lock the
   validator-computed reviewed package digest, import its result at a local REVIEW anchor,
   and record its runtime-issued task/thread identity plus hook/child-thread verification
   in the critic receipt before accepting critic evidence.
8. Mark the step complete, set exactly the next step in progress, and run
   `scripts/check-flow.sh <work-root>`. If it fails, restore the honest state and stop.

Conversation may compress several steps, but evidence and order may not. A blocked step
stays current with `status: blocked`; later steps remain pending.

## Execution modes and decisions

Default to `human_gated`. Use `autonomous` only after an explicit external authorization
record exists. Autonomous mode is low/medium-risk, reversible, and non-production; it
delegates bounded selection, not facts, risk acceptance, compliance, release, or skipped
evidence.

Both modes keep the same 19 steps and four decision checkpoints:

- step 5: human selects direction, or the maker makes a sourced autonomous selection after
  the independent research critique;
- step 11: human approves the exact wireframe/interface-system/high-fidelity package, or
  a critic reviews the first pass, the maker revises it, and a fresh critic passes the
  revised package in autonomous mode;
- step 16a: human selects the technical environment, or the maker selects the bounded
  non-production environment in autonomous mode;
- step 19: human records ready, hold, or partial rollout; autonomous mode terminates as
  `non_production_only` after the critic's evaluation.

Switch modes only from the first incomplete step. Increment the mode revision, append the
transition record, and preserve every completed decision's original authority. Switching
to production-bound human mode requires explicit ratification of earlier autonomous
direction, design-readiness, and technical decisions. A switch never completes, removes,
or silently reinterprets a lifecycle step.

Autonomous mode cannot accept a critical/major accessibility, privacy, safety, security,
or assumption risk. Resolve or descope it, or switch to a named human. High/critical domain
work, destructive/permission-changing behavior, shared foundations, and authoritative
domain truth remain human-gated.

## Handoffs and completion

Step 16 includes two ordered checkpoints: 16a mode-specific environment decision, then 16b implementation
and verification. Step 17 cannot start until both are complete. Deployment is planning;
actual production deployment remains outside the harness after step 19.

For a clean run, keep implementation under the registered `implementation_path`; the
validator rejects code there before step 16 and before the technical decision. For an
existing repository, set `work_root_mode: existing_repository` and record the baseline at
step 2 so step-16 verification can identify the implementation diff.

Return the current step, evidence changed, research or verification performed, open
unknowns, decision needed, and exact next step. Never report lifecycle progress from chat
alone.
