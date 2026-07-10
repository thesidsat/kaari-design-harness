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

Humans remain the product, technical, risk, and release decision owners.

## Five skills

- `kaari` — flow, intake, context, assumptions, state, and human gates;
- `product-research` — research plan, browser/source suite, synthesis, and direction options;
- `product-design` — UX model through accessibility;
- `product-build` — engineering handoff, environment approval, implementation,
  verification, and deployment planning;
- `product-review` — independent evaluation and release decision preparation.

The canonical routes live in
[`skills/kaari/references/flow.yaml`](skills/kaari/references/flow.yaml). Skills keep their
`SKILL.md` entry point compact and load detailed methods from `references/` only when the
current step needs them.

## Complete flow

1. Feature intent
2. Context memory
3. Research plan
4. User, sector, competitor, product-flow, and visual research
5. Research synthesis and human direction gate
6. UX model
7. Independent assumption challenge
8. Interaction model
9. Information architecture
10. Project-specific annotated wireframe
11. Design language
12. Component reasoning
13. State generation
14. Independent accessibility review
15. Engineering handoff
16. Implementation environment approval, then implementation and verification
17. Deployment planning
18. Independent review and evaluation
19. Named-human release decision

Step 16 has two ordered checkpoints because a build harness cannot jump from choosing a
framework to planning deployment: 16a is the technical-owner environment decision; 16b is
the actual build and its evidence.

`skills/kaari/scripts/check-flow.sh` rejects a run that reorders or skips steps, completes
a later step before an earlier one, leaves a completed step on untouched template evidence,
uses the wrong maker/critic identity, self-approves a human gate, omits research or critic
evidence, writes early code in an isolated run, or claims implementation without files and
verification.

## Research before design

The research skill runs five tracks or records why one genuinely does not apply:

- users and their work;
- sector, domain, jurisdiction, policy, and operating context;
- direct, indirect, substitute, and analogous products;
- complete observed product flows, including permissions, failure, recovery, support,
  offline, and service handoffs;
- visual references from multiple independent sources, synthesized into at least three
  distinct territories.

Every claim has a dated source, class, applicability, confidence, limitations, and
access/copyright notes. Primary authority, validated research, observed product behavior,
visual inspiration, and AI-generated hypotheses stay separate. The named human selects
the product and visual direction at step 5; an agent cannot choose it merely to keep moving.

## Minimal run evidence

Kaari does not require one file per stage. A run uses:

```text
KAARI-RUN.yaml   ordered state and human gate results
PRODUCT.md       living product, design, engineering, and build record
RESEARCH.md      research plan, observations, synthesis, options
SOURCES.yaml     claim-level source and product/design observation register
REVIEW.md        assumption, accessibility, implementation, and release review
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

## Example

The insurance example is isolated trial material, not default context or trusted domain
guidance. It includes a responsive prototype for visual inspection:

[Open the Alder Claims Desk example](examples/insurance-internal-ops-v1/prototype/README.md)

![Alder Claims Desk completeness review](examples/insurance-internal-ops-v1/prototype/preview.png)

## Boundaries

Kaari does not certify legal, medical, financial, safety, privacy, security, or accessibility
compliance. It does not deploy production systems. It organizes evidence, exposes
uncertainty, builds only after the technical gate, and leaves consequential decisions to
named humans.

Licensed under Apache-2.0. See [`CONTRIBUTING.md`](CONTRIBUTING.md),
[`SECURITY.md`](SECURITY.md), and [`CHECKLISTS.md`](CHECKLISTS.md).
