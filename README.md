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
11. Interface-system specification, rendered specimen, and design-readiness decision
12. Component reasoning
13. State generation
14. Independent accessibility review
15. Engineering handoff
16. Implementation environment decision, then implementation and verification
17. Deployment planning
18. Independent review and evaluation
19. Human release decision or autonomous non-production terminal outcome

Step 10 requires distinct inspectable wide/narrow wireframes. Step 11 requires a sourced
interface-system specification and rendered specimen, then a named-human approval or
autonomous adversarial critic pass before component work proceeds. Source IDs, observation
IDs, exact artifact paths, source-digest-bound raster captures, rendered viewport inspections, core-pattern coverage, and the
generic-relabel challenge are binding evidence, not optional commentary.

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
  distinct territories.
- concrete interface-system references covering typography, grid, spacing/density,
  CTA/trust, forms/errors, disclosure, states, mobile IA, accessibility, and tokens.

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
REVIEW.md        assumption, accessibility, implementation, and release review
design/*         wide/narrow wireframes, interface-system specification and specimen
<product code>   the actual implementation and rerunnable checks
```

Copy the templates from `skills/kaari/assets/` and `skills/product-research/assets/`, then
start with the `kaari` skill. A build request never bypasses earlier steps; blocked steps
remain current and later steps remain pending.

## Install in Codex

Read [`AGENTS.md`](AGENTS.md), then make the five directories under `skills/` available as
project or user skills. Keep the two role files under `agents/` available for delegation.
See [`runtimes/codex/README.md`](runtimes/codex/README.md).

## Install in Claude Code

Run:

```sh
sh scripts/sync-runtimes.sh
```

This refreshes the managed `.claude/agents/` and `.claude/skills/` mirrors while preserving
unmanaged user files. See [`runtimes/claude/README.md`](runtimes/claude/README.md).

## Verify the package

```sh
sh scripts/check-package.sh
```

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
