# Kaari Design Harness

Kaari is a provider-neutral product-design, production, and review harness made from
Markdown agents and skills. Its public architecture is intentionally small: **2 agents,
5 skills, and 19 mandatory ordered steps**.

## Architecture

- `product-maker` discovers, researches, designs, produces, and verifies.
- `product-critic` runs in a fresh task and independently challenges research, design,
  accessibility, the actual deliverables, and terminal evidence.

The five skills are `kaari`, `product-research`, `product-design`, `product-build`, and
`product-review`. The canonical routes live in
[`skills/kaari/references/flow.yaml`](skills/kaari/references/flow.yaml).

## Flow

1. Feature intent
2. Context memory
3. Research plan
4. Six-track research
5. Research synthesis and direction decision
6. UX model
7. Independent assumption challenge
8. Interaction model
9. Information architecture
10. Project-specific annotated wireframes
11. Product-specific interface system and design readiness
12. Component reasoning
13. State generation
14. Independent accessibility review
15. Production and engineering handoff
16. Environment decision, deliverable production, and verification
17. Publishing, handoff, or deployment planning
18. Independent deliverable evaluation
19. Human release decision or autonomous non-production outcome

Human-gated and explicitly authorized autonomous runs use the same sequence. Autonomous
work is limited to reversible low/medium-risk non-production scope and can never authorize
production.

## Operating contract

`KAARI-RUN.yaml` is a plain progress and decision record. The maker keeps the 19 steps in
order, launches a fresh critic task at every required review, resolves serious findings,
records the mode-specific decisions, waits for the environment decision before
final production, and never treats step 19 as authority to publish or deploy.

There is no run validator or shell quality gate. Evidence and direct independent review
decide whether work is complete.

## Research and design evidence

Research covers users, sector/domain, competitors, complete product flows, visual
benchmarks, and interface systems. Consequential claims remain dated and traceable;
pivotal claims are triangulated. Visual research uses relevant direct product observations
and references selected for the brief.

[`awesome-design-md`](skills/product-research/references/design-md-corpus.md) is an optional
discovery library, not a mandatory inventory and not independent triangulation by itself.

Step 5 presents materially different product and visual directions. Step 10 provides
inspectable annotated wireframes for every promised surface—wide/narrow for interactive
work and intended formats/sequences for static work. Step 11 provides a sourced
product-specific interface-system specification, rendered specimen, and representative
high-fidelity output for every materially different promised class/channel.

The critic applies six yes/no questions from the canonical `product-critic` role to the
actual rendered work: brief fit, demonstrated core value, product-specific visual intent,
benchmark-aware craft, intended-format coherence, and accessibility/trust. Any “no” means
`changes_required`; the maker revises and a fresh critic rechecks. There are no
self-reported quality scores or automated design heuristics.

## Run evidence

```text
KAARI-RUN.yaml   ordered progress, roles, reviews, findings, and decisions
PRODUCT.md       living product, design, production, technical, and operations record
RESEARCH.md      research questions, observations, synthesis, and options
SOURCES.yaml     source and claim register
REVIEW.md        independent findings, outcomes, and terminal evidence
<deliverables>   source/export files or code and rerunnable verification
```

Copy the templates from `skills/kaari/assets/` and `skills/product-research/assets/`, then
start with the `kaari` skill. A one-shot build request does not bypass discovery, research,
design, or review.

## Runtime setup

For Codex, install the two adapters under `runtimes/codex/agents/` as project agents. For
Claude Code, copy the canonical `agents/` and `skills/` into the matching project
`.claude/` directories. The checked-in `.claude/` directory demonstrates that layout.

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md),
[`docs/PRODUCT-DESIGN-FLOW.md`](docs/PRODUCT-DESIGN-FLOW.md), and
[`CHECKLISTS.md`](CHECKLISTS.md).

Runtime copies contain the same two agents and five skills; they are not additional
architecture or quality gates.

## Boundaries

Kaari does not certify legal, medical, financial, safety, privacy, security, or accessibility
compliance, and it does not publish or deploy production work. Production release remains
an external named-human action after step 19.

Licensed under Apache-2.0. See [`CONTRIBUTING.md`](CONTRIBUTING.md) and
[`SECURITY.md`](SECURITY.md).
