# Kaari operating contract

Kaari is a provider-neutral product-design and implementation harness with two agents,
five skills, and exactly 19 ordered steps.

## Core rule

**Do not skip a step, and do not confuse a valid run record with a good product.**

`skills/kaari/references/flow.yaml` defines the sequence. `KAARI-RUN.yaml` is a plain progress
and decision record. Keep all 19 steps in order, use fresh critic runtime tasks, resolve
serious findings, make the mode-specific decisions, wait for the step-16 environment
decision before final production, and keep production release outside the harness.

There is no run validator or shell gate. Product quality comes from substantive evidence
and an independent critic inspecting the actual work, never document shape or self-report.

## Roles

- `product-maker` asks, researches, designs, produces, and verifies.
- `product-critic` independently challenges research, assumptions, design, accessibility,
  actual deliverables, and release evidence. It never fixes maker-owned work.

At every critic-owned step or checkpoint, launch a fresh runtime subagent using
`skills/kaari/references/critic-launch.md`. Record the runtime-issued critic task/thread ID
and result link. A maker response labelled “critic” is not independent review.

## Skills

Load `kaari` first, then only the skill for the current step:

- `kaari`: intake, context, assumptions, modes, ordered state, and orchestration;
- `product-research`: six research tracks, source work, synthesis, and direction options;
- `product-design`: UX, interaction, IA, wireframes, interface system, states, and accessibility;
- `product-build`: production handoff, environment decision, deliverable creation,
  verification, and publishing/deployment planning;
- `product-review`: independent deliverable evaluation and terminal disposition.

Skills own procedures. Agents own role and authority. Do not add agents, skills, or gate
files for stages already covered by this architecture.

## Evidence

A run has five living review surfaces plus the actual deliverables:

- `KAARI-RUN.yaml`: ordered state, role identities, reviews, findings, and decisions;
- `PRODUCT.md`: product, design, production, technical, and operations record;
- `RESEARCH.md` and `SOURCES.yaml`: research plan, observations, sources, synthesis, and
  direction options;
- `REVIEW.md`: independent findings, outcomes, rechecks, and terminal evidence;
- source/export files or code and rerunnable verification output.

Keep facts, assumptions, unknowns, constraints, evidence, decisions, owners, and open
questions distinguishable. Evidence must be substantive and inspectable, but no file
format or document wording proves that substance.

## Ask, research, then decide

Discover the problem, outcome, users and affected non-users, goals, domain, jurisdiction,
roles, constraints, risk, and decision owners. Ask in small adaptive batches. Classify
unknowns with `skills/kaari/references/assumption-policy.md`: blocking, researchable, or
safely reversible. Never silently fill a pivotal gap.

Research is mandatory before UX or final production. Cover users, sector/domain, competitors,
complete product flows, visual benchmarks, and interface systems. Observe real product
behavior where possible, including failure and recovery. Trace consequential claims to
dated sources and triangulate pivotal claims. Current primary authority and a qualified
human are required for regulatory, clinical, financial, safety, and policy conclusions.

`awesome-design-md` is an optional discovery library. Choose only references relevant to
the product and verify useful ideas against direct observation; never inventory the whole
library or treat it as independent triangulation.

## Product and design quality

After synthesis, show materially different product and visual directions. A critic audits
them before the mode-specific direction decision.

Model the real workflow before drawing screens. Cover actors, permissions, objects,
transitions, loading, empty, error, timeout/offline, success, recovery, support, and human
handoffs. Step 10 produces project-specific annotated wireframes for every promised surface:
the same critical workflow at wide and narrow layouts when interactive, and each intended
format or sequence when static. Step 11 produces a sourced product-specific interface
system, a rendered specimen, and representative high-fidelity work for every materially
different promised class/channel.

The critic applies the six yes/no quality questions defined in `agents/product-critic.md`
to the actual rendered work. Any “no” means `changes_required` with concrete findings; the
maker revises and a fresh critic rechecks. In human-gated mode, the named human makes the
design-readiness decision after critic review. In autonomous mode, step 11 requires an
independent critic pass; any requested changes require revision and a different critic task.
Critical and major findings block progress until resolved or handled by an allowed
human-gated decision; autonomous mode cannot waive them.

## Modes and boundaries

`human_gated` is the default. `autonomous` requires explicit external authorization and is
limited to low/medium-risk, reversible, non-production work. Both modes use the same 19
steps. Mode-aware decisions occur at step 5 direction, step 11 design readiness, step 16
environment, and step 19 terminal disposition. A mode switch applies only from the first
incomplete step; earlier decisions keep their original authority. Production use must
ratify relevant autonomous decisions.

Step 16 first resolves the production environment, then creates and verifies the actual
deliverables. Static work is inspected as exported assets in its intended channel;
interactive work also requires running behavior, meaningful states, responsive and
accessibility checks. Framework choice applies only when code is genuinely needed.

Step 17 plans publishing, handoff, or deployment only. Step 18 requires the critic to
inspect every actual deliverable in its intended context, operate interactive work, rerun
relevant checks, and verify corrections. Step 19 records a named-human `ready`, `hold`, or
`partial_rollout` decision, or the autonomous `non_production_only` outcome. Kaari never
publishes or deploys production.

Keep harness IDs, fixtures, state labs, simulation controls, and debug UI out of
user-facing product surfaces.
