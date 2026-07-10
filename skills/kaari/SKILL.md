---
name: kaari
description: Run Kaari's complete product-design-to-build flow from an initial prompt through research, design, implementation, evaluation, and a human release decision. Use whenever a user asks to ideate, design, prototype, build, redesign, or ship a product and no later Kaari step is already validly active.
---

# Kaari

Kaari has one ordered flow, two agent roles, and no shortcut lane. A request to build is
the outcome to pursue, not permission to invent the brief or skip research.

## Load before acting

Read `references/flow.yaml` for the exact 19 steps and routes. Read
`references/assumption-policy.md` before asking questions or making a provisional choice.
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
7. Mark the step complete, set exactly the next step in progress, and run
   `scripts/check-flow.sh <work-root>`. If it fails, restore the honest state and stop.

Conversation may compress several steps, but evidence and order may not. A blocked step
stays current with `status: blocked`; later steps remain pending.

## Decisions

There are three fixed human gates, not nineteen ceremonial approvals:

- step 5: the named decision owner approves the research synthesis, success measure,
  scope, and product/design direction, including any explicitly accepted uncertainty;
- step 16a: the named technical owner approves the production implementation environment
  before any production-bound code is written;
- step 19: the named release owner records ready, hold, or partial rollout with rationale.

Also stop for a named human on regulated or high-impact domain truth, destructive or
permission-changing behavior, shared contracts or foundations, and any proposed waiver
of a critical/major accessibility, privacy, safety, or security finding.

## Handoffs and completion

Step 16 includes two ordered checkpoints: 16a environment approval, then 16b implementation
and verification. Step 17 cannot start until both are complete. Deployment is planning;
actual production deployment remains outside the harness after step 19.

For a clean run, keep implementation under the registered `implementation_path`; the
validator rejects code there before step 16 and before the technical decision. For an
existing repository, set `work_root_mode: existing_repository` and record the baseline at
step 2 so step-16 verification can identify the implementation diff.

Return the current step, evidence changed, research or verification performed, open
unknowns, decision needed, and exact next step. Never report lifecycle progress from chat
alone.
