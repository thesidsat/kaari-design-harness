# Kaari Design Harness

Kaari is a product-design research, reasoning, implementation, and review harness made of
Markdown agents and skills. It works with Codex, Claude Code, and other runtimes that can
load the same files.

The architecture is intentionally small: **2 agents, 5 skills, 19 mandatory steps**.
It replaces specialist-agent ceremony with deeper research, inspectable product decisions,
actual implementation evidence, and an independent critic.

## Two agents

- `product-maker` discovers, researches, designs, builds, and verifies.
- `product-critic` independently challenges assumptions, accessibility, implementation,
  and release evidence.

Runs may be human-gated or explicitly autonomous for bounded non-production work. Both
retain all evidence and all 19 steps.

## Five skills

- `kaari` — flow, intake, context, assumptions, modes, state, and checkpoints;
- `product-research` — six research tracks, browser/source suite, synthesis, and options;
- `product-design` — UX, wireframes, interface system/specimen, components, states, accessibility;
- `product-build` — engineering handoff, environment decision, implementation,
  verification, and deployment planning;
- `product-review` — independent evaluation and mode-specific terminal decision.

The canonical routes live in
[`skills/kaari/references/flow.yaml`](skills/kaari/references/flow.yaml). Skills keep their
`SKILL.md` entry point compact and load detailed methods from `references/` only when the
current step needs them.

## Complete flow

1. Feature intent
2. Context memory
3. Research plan
4. User, sector, competitor, product-flow, visual, and interface-system research
5. Research synthesis and mode-specific direction decision
6. UX model
7. Independent assumption challenge
8. Interaction model
9. Information architecture
10. Project-specific annotated wireframe
11. Interface-system specification, rendered specimen, representative product screen, and design-readiness decision
12. Component reasoning
13. State generation
14. Independent accessibility review
15. Engineering handoff
16. Implementation environment decision, then implementation and verification
17. Deployment planning
18. Independent review and evaluation
19. Human release decision or autonomous non-production terminal outcome

Step 5 requires three source-bound rendered territory boards. Step 10 requires distinct
inspectable wide/narrow wireframes. Step 11 requires a sourced interface-system
specification, rendered specimen, and representative high-fidelity product screen, then a
named-human approval or an autonomous critic → maker revision → fresh critic pass before
component work proceeds. Source IDs, observation
IDs, exact artifact paths, decoded PNG captures at the claimed dimensions, rendered viewport inspections, core-pattern coverage, and the
generic-relabel challenge are binding evidence, not optional commentary.

The critic also runs a negative structural-quality sweep: generic hero/card/CTA/footer
fingerprints, single-brand imitation, fabricated proof, token improvisation, fake chrome,
and design-to-code drift are blocking findings even when aggregate quality scores are high.

Step 16 has two ordered checkpoints because a build harness cannot jump from choosing a
framework to planning deployment: 16a is the technical-owner environment decision; 16b is
the actual build and its evidence.

`skills/kaari/scripts/check-flow.sh` rejects a run that reorders or skips steps, completes
a later step before an earlier one, leaves a completed step on untouched template evidence,
uses the wrong identity or authority, omits research or critic evidence, lacks concrete
wireframes/interface-system artifacts, writes early code, or claims implementation without
visible working structure, state coverage, responsive/accessibility evidence, and verification.

## Research before design

The research skill runs six tracks:

- users and their work;
- sector, domain, jurisdiction, policy, and operating context;
- direct, indirect, substitute, and analogous products;
- complete observed product flows, including permissions, failure, recovery, support,
  offline, and service handoffs;
- visual references from multiple independent sources, synthesized into at least three
  distinct rendered territories for the same representative surface;
- concrete interface-system references covering typography, grid, spacing/density,
  CTA/trust, forms/errors, disclosure, states, mobile IA, accessibility, and tokens.

Visual research receives the complete pinned 74-ID
[`awesome-design-md` manifest](skills/product-research/references/design-md-corpus.md), not
a hidden familiar-brand shortlist. Every ID gets a disposition; at least six entries across
three contexts are deep-read and digest-registered. Because the collection has one
publisher, selected leads must be checked against direct live-product observations. Each
territory records comparable design DNA, evidence-derived composition variance/motion
intensity/visual density, a different structural fingerprint, and explicit anti-copy
recomposition. See [third-party design references](docs/THIRD-PARTY-DESIGN-REFERENCES.md)
for the pinned Awesome DESIGN.md, Hallmark, and Taste Skill boundaries.

Deep reads must match the pinned ID/path/URL and upstream SHA-256 manifest, retain a local
fetch receipt, and bind the separately observed underlying product through source and
observation IDs. Every territory that selects a deep read must carry those same underlying
product IDs; an unrelated direct reference cannot satisfy the mapping.

The interface-system track cannot be skipped and requires three independent references
plus concrete wide/narrow/state observations. Every claim has a dated source, class,
applicability, confidence, limitations, and access/copyright notes. Direction resolves by
the active mode only after independent research critique.

## Minimal run evidence

Kaari does not require one file per stage. A run uses:

```text
KAARI-RUN.yaml   ordered state, mode history, and decision authority
PRODUCT.md       living product, design, engineering, and build record
RESEARCH.md      research plan, observations, synthesis, options
SOURCES.yaml     claim-level source and product/design observation register
REVIEW.md        critic receipts, assumption, accessibility, implementation, and release review
design/*         territory boards, wireframes, interface-system specimen, representative screens, captures
research/*       locally hashable design-source fetch receipts and research support evidence
<product code>   the actual implementation and rerunnable checks
```

Copy the templates from `skills/kaari/assets/` and `skills/product-research/assets/`, then
start with the `kaari` skill. A build request never bypasses earlier steps; blocked steps
remain current and later steps remain pending.

## Install in Codex

Read [`AGENTS.md`](AGENTS.md), then make the five directories under `skills/` available as
project or user skills. Install the two project custom-agent adapters from
`runtimes/codex/agents/` into `.codex/agents/`; the critic remains one logical role.
See [`runtimes/codex/README.md`](runtimes/codex/README.md).

## Install in Claude Code

Run:

```sh
sh scripts/sync-runtimes.sh
```

This refreshes the managed `.claude/agents/` and `.claude/skills/` mirrors while preserving
unmanaged user files. The Claude critic is configured for Opus and can be guaranteed with
`@agent-product-critic`. See [`runtimes/claude/README.md`](runtimes/claude/README.md).

## Verify the package

```sh
sh scripts/check-package.sh
```

Decoded image evidence uses the bundled dependency-free checker and requires Node.js 18+.
PNG is the portable capture contract; the validator checks dimensions, decoded pixels,
visibility, and trailing bytes rather than trusting extensions or filenames.

The package remains dependency-free and contains no Python implementation. Shell helpers
only validate routing, state order, and runtime mirrors; the substantive work lives in the
agents, skills, research, product, code, and independent review.

Existing flow-v2 work should follow [`docs/MIGRATION-v2-to-v3.md`](docs/MIGRATION-v2-to-v3.md).

## Example

The insurance example is isolated trial material, not default context or trusted domain
guidance. It includes a responsive prototype for visual inspection:

[Open the Alder Claims Desk example](examples/insurance-internal-ops-v1/prototype/README.md)

![Alder Claims Desk completeness review](examples/insurance-internal-ops-v1/prototype/preview.png)

## Boundaries

Kaari does not certify legal, medical, financial, safety, privacy, security, or accessibility
compliance, and it does not deploy production systems. Autonomous mode cannot waive serious
risk or authorize production. Mode switches preserve history and require human ratification
before autonomous work supports production release.

Licensed under Apache-2.0. See [`CONTRIBUTING.md`](CONTRIBUTING.md),
[`SECURITY.md`](SECURITY.md), and [`CHECKLISTS.md`](CHECKLISTS.md).
