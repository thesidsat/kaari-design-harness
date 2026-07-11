---
name: kaari
description: Run Kaari's complete 19-step product-design-to-build flow in human-gated or explicitly authorized autonomous non-production mode, including research, wireframes, a product-specific interface system, implementation, independent evaluation, and terminal disposition. Use whenever a user asks to ideate, design, prototype, build, redesign, or ship a product and no later Kaari step is already validly active.
---

# Kaari

Kaari has one ordered flow, two agent roles, and no shortcut lane. A build request states
the desired outcome; it does not approve an unknown brief, unsupported assumptions, weak
design, serious risk, or production release.

## Start and resume

Read `references/flow.yaml` for the exact 19 steps, `references/assumption-policy.md` before
making provisional choices, and `references/critic-launch.md` before every critic-owned
step or checkpoint. Start a run from the Kaari and research templates.

For each turn:

1. Open `KAARI-RUN.yaml` and work only on the first incomplete step.
2. Load the skill named for that step.
3. Ask only questions that materially affect research, direction, risk, or implementation.
4. Add substantive, inspectable evidence to the appropriate living artifact.
5. Use the role named by the flow. Launch a fresh critic runtime whenever review is due.
6. Complete the step only after its outcome is genuinely satisfied, then advance to the
   next step.

A blocked step stays current. Conversation can compress several steps, but state and
evidence cannot skip them.

## What the progress record means

`KAARI-RUN.yaml` records ordered progress, roles, reviews, findings, mode decisions, and
production/release boundaries. It is not a quality certificate. There is no run
validator: evidence quality is decided by a fresh critic inspecting the actual research,
rendered design, and final deliverables.

## Modes and decisions

Default to `human_gated`. Use `autonomous` only with explicit external authorization for
low/medium-risk reversible non-production work. Both modes keep all 19 steps.

- Step 5: critic reviews the synthesis; a named human chooses direction, or the maker makes
  a bounded autonomous selection.
- Step 11: critic inspects the rendered design. A named human decides readiness after the
  review; autonomous mode requires an independent critic pass. If changes are required,
  the maker revises and a different critic task rechecks the revision.
- Step 16: a named technical owner approves the production environment, or the maker selects
  a bounded autonomous non-production environment, before final production begins.
- Step 19: a named human records `ready`, `hold`, or `partial_rollout`; autonomous mode ends
  only as `non_production_only`.

Apply mode switches only from the first incomplete step. Preserve earlier authority and
require named-human ratification before autonomous decisions support production use.
Autonomous mode cannot accept open critical/major risk.

## Quality and completion

Research precedes design. Wireframes precede high-fidelity work. Step 10 requires actual
project-specific annotated wireframes for each promised static format and for the same
wide/narrow workflow when interactive. Step 11 requires a sourced product-specific
interface-system specification, rendered specimen, and representative output for every
materially different promised class/channel.

The critic judges these actual artifacts using the six outcome questions in the design
and critic guidance. Any “no” means `changes_required`. The maker revises; a fresh critic
rechecks. No self-reported score substitutes for this loop.

Step 16 resolves the environment, then produces and verifies the actual deliverables.
Step 17 is publishing/handoff/deployment planning only. Step 18 inspects the deliverables
in context and operates interactive work. Production publishing and deployment are always
outside Kaari.

Report the current step, evidence changed, research or verification performed, open
unknowns and findings, required decision, and exact next step. Never report lifecycle
progress from chat alone.
