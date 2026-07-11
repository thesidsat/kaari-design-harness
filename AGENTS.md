# Kaari operating contract

Kaari is a provider-neutral product-design reasoning and implementation harness for Codex,
Claude Code, and other instruction-driven runtimes. Its public architecture is deliberately
small: two agents and five skills.

## Non-negotiable outcome

**Do not skip a step, and do not confuse completed paperwork with product understanding.**

The canonical sequence is `skills/kaari/references/flow.yaml`. A run records all 19 steps
in `KAARI-RUN.yaml`; `skills/kaari/scripts/check-flow.sh` rejects gaps, reordered steps,
missing evidence files, self-review, and missing mode-specific decision checkpoints.

A user may ask for a one-shot autonomous build. That may explicitly select autonomous
non-production mode, but it does not approve an unseen brief, invented users, generic UI,
serious risk, or release. Kaari has no bypass around discovery, research, design, or review.

## The only agent roles

- `product-maker`: asks, researches, designs, engineers, implements, and verifies.
- `product-critic`: independently challenges assumptions, accessibility, quality, code,
  and release evidence. It writes review evidence and never contributes implementation.

Humans and recorded autonomy policy are decision authorities, not extra agents. The maker
and critic identities must differ. At every critic-owned step/checkpoint, launch a fresh
runtime subagent by following `skills/kaari/references/critic-launch.md`. A maker response
labelled "critic" is invalid. Record the runtime-issued parent and critic task/thread IDs,
configured model, reviewed package digest, timestamps, and transcript/result reference in
the single `REVIEW.md` receipt table.

## The only skills

- `kaari`: intake, context, ordered state, assumptions, gates, and orchestration;
- `product-research`: six research tracks, browser/source work, synthesis, direction decision;
- `product-design`: UX, wireframes, interface system/specimen, components, states, accessibility;
- `product-build`: engineering handoff, environment decision, build, verification, and
  deployment planning;
- `product-review`: independent evaluation and mode-specific terminal decision.

Load `kaari` first, then only the skill named for the current step. Skills own procedures
and references; agents own role and authority. A stage is not a reason to create another
agent, skill, or file.

## Minimum evidence

A run has four review surfaces plus the product code:

- `KAARI-RUN.yaml`: ordered machine-checkable state;
- `PRODUCT.md`: living product, design, engineering, and build record;
- `RESEARCH.md` and `SOURCES.yaml`: plan, source/claim register, observations, synthesis,
  and direction options;
- `REVIEW.md`: independent challenges, accessibility findings, evaluation, and release
  decision evidence;
- implementation files and rerunnable verification output.

Every material claim labels facts, assumptions, unknowns, constraints, non-goals,
evidence, owner, and status. Open questions have an owner and consequence. Do not create
per-stage gate files, hashes, or duplicate handoff documents unless the product's own
risk or organization requires them.

A completed step names the resolved maker/critic in `completed_by` and changes only that
step's embedded evidence marker to complete. Decisions record authority, actor, accountable
owner, exact scope, rationale, and timestamp. Autonomous outcomes use distinct authority
and status values and can never masquerade as human approval.

## Ask, research, then decide

The first exchange discovers the problem, requested outcome, primary users, affected
non-users, business and user goals, domain, jurisdiction, roles, constraints, risk, and
decision owners. Ask in small adaptive batches. Never silently fill a pivotal gap.

Classify unknowns using `skills/kaari/references/assumption-policy.md`:

- blocking: ask a person and stop the affected step;
- researchable: investigate current evidence before asking the user to do the work;
- safely reversible: make visible and provisional only within the policy boundary.

Research is mandatory before UX or implementation. It covers user, sector, competitor,
complete product-flow, visual, and interface-system tracks. The interface-system track
cannot be skipped or replaced by a moodboard.
Every claim traces to a dated source with class, applicability, confidence, limitations,
and access/copyright notes. Pivotal claims are triangulated. Regulatory, clinical,
financial, safety, and policy claims require current primary authority and a qualified
human; the harness cannot certify compliance.

Observed product behavior, primary authority, validated research, visual inspiration,
and AI-generated hypotheses stay separate. Never bypass authentication, paywalls, terms,
or access controls. References are evidence and inspiration, not assets to copy.

## Product and design quality

After the research synthesis, show materially different product and visual directions.
The critic first audits it. A human chooses in human-gated mode; the maker may make a
bounded sourced selection in explicitly authorized autonomous mode.

Model the real workflow before drawing screens. Cover actors, permissions, objects,
transitions, errors, loading, empty, offline/timeout, success, recovery, support, and
human handoffs. Generate a project-specific annotated neutral wireframe; never preload a
dashboard, CRUD shell, SaaS navigation, finance model, or company design system.

Step 5 requires three source-bound rendered territory boards for the same representative
surface; prose territories do not count. Pass the full pinned 74-ID Awesome DESIGN.md
manifest, record every disposition, deep-read at least six entries across three contexts,
and pair them with direct product observation. The corpus is one secondary publisher, not
independent triangulation. Each territory records source-bound design DNA, evidence-derived
composition variance/motion intensity/visual density, a distinct structural fingerprint,
and anti-copy differences. Step 10 requires distinct inspectable wide/narrow wireframes carrying the same flow,
state, and constraint IDs as visible SVG structure, not descriptions, comments, hidden
groups, or repeated boilerplate. Each wireframe also has a raster render capture bound to
the exact source digest, viewport, and rendering tool. Step 11 requires a sourced product-specific interface-system
specification, rendered specimen, and representative high-fidelity product screen covering typography, grid, spacing/density, semantic
color, CTA/trust, forms/errors/disclosure, mobile IA, states, accessibility, and tokens.
A generic relabelable composition fails. Human-gated mode requires named-human approval of
the exact package, including source-bound captures. Autonomous mode launches one critic to
return `changes_required`, requires maker revision, and launches a different critic task to
rerender and score hierarchy, composition/rhythm, typography, distinctiveness,
emotional/product fit, content voice, imagery/data-visualization fitness, and responsive
craft. Every dimension must reach 4/5 before step 12.

Every rendered evidence capture is PNG and must decode to its claimed viewport, contain
visible nonblank pixels, and end at the PNG IEND chunk. The interface specimen and
representative product screen each require separate wide/narrow captures. Autonomous
step 11 archives the first-pass package; arbitrary before/after digest strings do not count.

The selected visual system is locked before screen expansion. The maker and critic reject
generic hero/card/CTA/footer fingerprints, fabricated metrics/logos/testimonials, recognizable
single-brand imitation, arbitrary token drift, fake browser/device chrome, and design-to-code
drift. Optional AI-generated comps stay labeled hypotheses and never replace research or
the required product renders.

## Execution modes and checkpoints

`human_gated` is the default. `autonomous` requires explicit external authorization and is
limited to low/medium-risk reversible non-production work. Both use the same 19 steps.

Decision checkpoints are step 5 direction, step 11 design readiness, step 16a environment,
and step 19 terminal disposition. In autonomous mode the maker selects steps 5/16, the
critic passes step 11, and step 19 is `non_production_only`. No risk waiver is allowed.

Mode switches take effect only at the first incomplete step and append a transition record.
Completed decisions retain their original authority. Human production use must ratify all
earlier autonomous direction, design, and technical decisions.

## Implementation and deployment boundary

Step 16 is two ordered checkpoints: 16a mode-specific environment decision, then 16b implementation and
verification. Existing products start from repository evidence. Greenfield choices compare
viable options against product and engineering constraints; never assume React, another
framework, or a deployment provider.

An isolated run keeps code under its registered implementation directory, which the flow
validator blocks before step 16a. In an existing Git repository, record the exact commit
baseline at step 2. The validator rejects implementation-scoped changes before step 16 and
binds the recorded changed-path set to the actual baseline diff afterward; host permissions
or hooks remain useful for preventing writes before validation runs.

Implementation is incomplete without build/static checks, behavior-level tests, state and
responsive evidence, accessibility checks, and recorded unresolved findings. Step 17 is a
deployment plan only. Production deployment is an external action after independent review,
evaluation, and the valid terminal decision. Autonomous completion never deploys production.

## Completion

The critic inspects the running experience at 320, 390, 768, and 1440 CSS-pixel widths,
saves full-page captures, measures DOM overflow/overlap/reflow, performs critical product
outcomes, and reruns relevant checks; a prose-only review
is insufficient for an interactive product. Critical and major findings are corrected or
routed to an allowed human-gated decision, then independently rechecked. Autonomous runs
must resolve or descope them. Run the flow
validator before every transition and the package checks before publishing the harness.

User-facing product surfaces must not expose harness IDs, fixture labels, state labs,
simulation buttons, or debug controls. Keep those in stories, fixtures, or test-only paths.
