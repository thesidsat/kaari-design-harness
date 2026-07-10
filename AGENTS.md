# Kaari operating contract

Kaari is a provider-neutral product-design reasoning and implementation harness for Codex,
Claude Code, and other instruction-driven runtimes. Its public architecture is deliberately
small: two agents and five skills.

## Non-negotiable outcome

**Do not skip a step, and do not confuse completed paperwork with product understanding.**

The canonical sequence is `skills/kaari/references/flow.yaml`. A run records all 19 steps
in `KAARI-RUN.yaml`; `skills/kaari/scripts/check-flow.sh` rejects gaps, reordered steps,
missing evidence files, self-review, and missing fixed human gates.

A user may ask for a one-shot build. That sets the desired outcome, but it does not approve
an unseen brief, invented users, a generic dashboard, a framework, or release. Kaari has no
prototype bypass around discovery, research, design, or review.

## The only agent roles

- `product-maker`: asks, researches, designs, engineers, implements, and verifies.
- `product-critic`: independently challenges assumptions, accessibility, quality, code,
  and release evidence. It writes review evidence and never contributes implementation.

Humans are decision owners, not a third agent. The maker and critic identities must differ.

## The only skills

- `kaari`: intake, context, ordered state, assumptions, gates, and orchestration;
- `product-research`: research plan, browser/source work, synthesis, direction gate;
- `product-design`: UX through accessibility;
- `product-build`: engineering handoff, environment approval, build, verification, and
  deployment planning;
- `product-review`: independent evaluation and human release decision preparation.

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
step's embedded evidence marker to complete. Fixed human decisions point to owner, scope,
rationale, and timestamp in the living artifact; a maker or critic identity cannot stand
in for the human owner.

## Ask, research, then decide

The first exchange discovers the problem, requested outcome, primary users, affected
non-users, business and user goals, domain, jurisdiction, roles, constraints, risk, and
decision owners. Ask in small adaptive batches. Never silently fill a pivotal gap.

Classify unknowns using `skills/kaari/references/assumption-policy.md`:

- blocking: ask a person and stop the affected step;
- researchable: investigate current evidence before asking the user to do the work;
- safely reversible: make visible and provisional only within the policy boundary.

Research is mandatory before UX or implementation. It covers user, sector, competitor,
complete product-flow, and visual tracks, or records why a track truly does not apply.
Every claim traces to a dated source with class, applicability, confidence, limitations,
and access/copyright notes. Pivotal claims are triangulated. Regulatory, clinical,
financial, safety, and policy claims require current primary authority and a qualified
human; the harness cannot certify compliance.

Observed product behavior, primary authority, validated research, visual inspiration,
and AI-generated hypotheses stay separate. Never bypass authentication, paywalls, terms,
or access controls. References are evidence and inspiration, not assets to copy.

## Product and design quality

After the research synthesis, show materially different product and visual directions.
The critic first audits that synthesis; the named human then chooses at step 5. The agent
does not select a direction “provisionally” to keep moving.

Model the real workflow before drawing screens. Cover actors, permissions, objects,
transitions, errors, loading, empty, offline/timeout, success, recovery, support, and
human handoffs. Generate a project-specific annotated neutral wireframe; never preload a
dashboard, CRUD shell, SaaS navigation, finance model, or company design system.

Design language must derive from the approved research territory and product context.
Component choices require a user and information rationale. Every meaningful state has a
story/fixture and behavior-level acceptance check. Accessibility and responsive behavior
are requirements, not finishing polish.

## Human gates

There are three fixed human gates:

1. Step 5 — product direction, scope, success measure, and accepted uncertainty.
2. Step 16a — language, framework, versions, and production implementation environment,
   before production-bound code.
3. Step 19 — ready, hold, or partial rollout with rationale.

Also stop for regulated or high-impact domain truth, destructive or permission-changing
behavior, shared contracts/foundations, and any proposed waiver of a critical or major
accessibility, privacy, safety, or security finding.

## Implementation and deployment boundary

Step 16 is two ordered checkpoints: 16a environment approval, then 16b implementation and
verification. Existing products start from repository evidence. Greenfield choices compare
viable options against product and engineering constraints; never assume React, another
framework, or a deployment provider.

An isolated run keeps code under its registered implementation directory, which the flow
validator blocks before step 16a. In an existing repository, record the baseline at step 2
and require the host runtime, VCS permissions, or a hook to prevent pre-gate code mutation;
the portable Markdown harness can verify the later diff but cannot intercept every editor.

Implementation is incomplete without build/static checks, behavior-level tests, state and
responsive evidence, accessibility checks, and recorded unresolved findings. Step 17 is a
deployment plan only. Production deployment is an external action after independent review,
evaluation, and the named human release decision.

## Completion

The critic inspects the running experience and reruns relevant checks; a prose-only review
is insufficient for an interactive product. Critical and major findings are corrected or
routed to an allowed named-human decision, then independently rechecked. Run the flow
validator before every transition and the package checks before publishing the harness.
