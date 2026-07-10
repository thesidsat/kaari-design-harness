# Kaari: Design Harness

Kaari is an open-source, reusable skills-and-agents harness for Codex, Claude Code, and other
Markdown-based agent runtimes.

This is not a Python library and it is not another UI generator. It is the thinking layer
before UI generation: a repeatable product-design operating system that helps agents
understand the product, challenge assumptions, model the complete experience, and hand
off production-ready reasoning.

## The complete flow

```text
Feature Intent
  → Context Memory
  → UX Model
  → Assumption Challenge
  → Interaction Model
  → Information Architecture
  → Project-Specific Annotated Wireframe
  → Design Language
  → Component Reasoning
  → State Matrix
  → Accessibility
  → Technical Handoff
  → Framework and Language Decision
  → Implementation Plan
  → Deployment Plan
  → Independent Review
  → Evaluation
  → Release Decision
```

The harness produces artifacts at every stage, so the next agent does not reconstruct
decisions from chat history.

## What it covers

- feature intent: problem, user jobs, pain points, business goals, metrics, and constraints;
- UX modeling: happy path, errors, empty, loading, success, failure, validation, offline,
  permission, and recovery states;
- assumption challenge: unnecessary steps, login, modal versus page, friction, and simpler options;
- interaction design: hover, focus, keyboard, touch, animation, undo, retry, and optimistic updates;
- information architecture: hierarchy, grouping, navigation, search, and progressive disclosure;
- project-specific wireframes: neutral black-and-white layouts with arrows connecting
  technical questions and constraints to the exact UI regions they affect;
- design language: mood, typography, spacing, density, radius, motion, and iconography;
- component reasoning: why a table, card, accordion, tab, wizard, or search is appropriate;
- accessibility: ARIA, keyboard flow, focus order, contrast, screen readers, reduced motion,
  touch targets, and cognitive load;
- engineering handoff: application structure, state machine, API contracts, events, analytics,
  flags, performance, privacy, and testing scenarios;
- implementation environment: existing or greenfield stack, React/Next.js, Angular,
  Vue/Nuxt, Svelte/SvelteKit, native/mobile alternatives, language and versions, styling,
  state/data tools, package manager, repository conventions, and testing stack;
- deployment: hosting provider, environments, CI/CD, secrets, domains, migrations,
  observability, rollout, smoke tests, rollback, incidents, and operational ownership;
- design review mode: independent critique, adversarial cases, user validation questions,
  and human approval gates;
- context memory: product vision, JTBD, IA, design system, brand language, constraints,
  APIs, decisions, analytics, feedback, and accessibility expectations.

## Repository shape

```text
AGENTS.md                         operating contract and end-to-end gates
agents/                           canonical reusable agent roles
skills/                           canonical reusable SKILL.md capabilities
.claude/agents/                   Claude Code agent mirror
.claude/skills/                   Claude Code skill mirror
runtimes/codex/                   Codex loading instructions
runtimes/claude/                  Claude Code loading instructions
templates/                        work-item, domain-pack, and design-system templates
schemas/                          artifact contract examples
examples/                         isolated, removable trial material
docs/                             flow, runtime, domain, governance, and contribution docs
scripts/sync-runtimes.sh          refresh Claude mirrors from canonical files
LICENSE                           Apache-2.0
```

## Use with Codex

1. Copy `AGENTS.md` into the project root or ask Codex to read it.
2. Copy `skills/` into `$CODEX_HOME/skills/` for reusable global skills, or keep them in
   the project for local use.
3. Keep `agents/` in the project and ask `harness-orchestrator` to select the right roles.
4. Store the work item's context, artifacts, decisions, reviews, and evaluations in the repo.

See [runtimes/codex/README.md](runtimes/codex/README.md).

## Use with Claude Code

The repository includes `.claude/skills/` and `.claude/agents/` mirrors. Copy `AGENTS.md`
into the project root, then start with the `harness-orchestrator` agent. If canonical files
change, run:

```bash
sh scripts/sync-runtimes.sh
```

See [runtimes/claude/README.md](runtimes/claude/README.md).

## Domain-agnostic by design

The core does not preload SaaS, finance, banking, insurance, healthcare, or dashboard
patterns. It discovers the product and domain first. Optional domain packs are loaded only
after discovery and remain isolated from the core. The insurance material under
`examples/` is a removable trial, not a default instruction.

## Company design systems

Companies can provide a Figma link/export, Storybook URL, tokens, component inventory,
CSS variables, screenshots, accessibility rules, documentation, or frontend components.
The harness records provenance and maps the system after workflow reasoning. It does not
turn a company system into a generic wireframe or silently approve a shared-system change.
See [docs/COMPANY-DESIGN-SYSTEM-IMPORT.md](docs/COMPANY-DESIGN-SYSTEM-IMPORT.md).

The harness does not ship one reusable blank wireframe. Each work item generates its own
neutral black-and-white annotated wireframe from the approved workflow, information
architecture, states, permissions, data sources, and technical constraints. This keeps
the wireframe specific to the product instead of becoming another generic dashboard.

## Start a work item

```bash
cp -R templates/work-item ./work-items/my-product
```

Then ask the orchestrator to run the flow and write artifacts under that work item. The
minimum first artifacts are `artifacts/feature-intent.md` and `context/context-record.yaml`.

## See Kaari applied

The isolated insurance example includes a complete responsive visual prototype generated
from the approved workflow, annotated constraints, design language, component reasoning,
state matrix, accessibility review, and evaluation:

[Open the Alder Claims Desk example](examples/insurance-internal-ops-v1/prototype/README.md)

![Alder Claims Desk completeness review](examples/insurance-internal-ops-v1/prototype/preview.png)

## Governance

This package is licensed under Apache-2.0. Read [CONTRIBUTING.md](CONTRIBUTING.md),
[SECURITY.md](SECURITY.md), and [CHECKLISTS.md](CHECKLISTS.md) before contributing.

## What this project will not claim

It is not an autonomous product manager, a compliance certification tool, a substitute
for domain experts, or a promise that one prompt safely generates production software.
It makes the reasoning, uncertainty, evidence, and human decisions inspectable.
