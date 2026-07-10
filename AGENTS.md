# Kaari: Design Harness Operating Contract

This repository is the source of truth for a reusable product-design reasoning harness
made of Markdown skills, Markdown agents, contracts, templates, and examples. It is
designed to work in Codex, Claude Code, and other instruction-driven runtimes.

## The non-negotiable rule

**Nothing advances to the next stage without a reviewable artifact.**

Artifacts are inspectable files with an owner, status, evidence, assumptions, open
questions, and review history. A chat response, an unstated assumption, or a polished
screen is not an artifact.

## What this harness is and is not

The core harness owns the workflow, contracts, orchestration, review gates, provenance,
and evaluation instructions. It does not pretend that every product is a SaaS dashboard
and it does not require a Python runtime.

The core is **domain-agnostic by default**. In the first exchanges, the model should
discover the product, users, domain, constraints, and risk from the founder's answers.
It must not preload a finance, healthcare, or SaaS worldview before discovery. Versioned
**domain packs** are optional overlays loaded only after a domain is identified or the
user explicitly requests one. A domain pack specializes the work; it must never replace
discovery or force the product into a vertical template.

Company design systems follow the same boundary: they are product context imported for
mapping after workflow discovery. They must not change the neutral wireframe notation,
be promoted into the harness core, or silently override accessibility and API review.

## Pipeline

Run these stages in order. Small work may compress stages, but it must still emit the
required artifacts.

```
Feature Intent → Context Memory → UX Model → Assumption Challenge → Interaction Model →
Information Architecture → Project-Specific Annotated Wireframe → Design Language →
Component Reasoning → State Matrix →
Accessibility → Technical Handoff → Framework/Language Decision → Implementation Plan →
Deployment Plan → Review → Evaluation → Release
```

The original design-to-code stages remain available inside the experience and build
portion of this pipeline. This wider pipeline adds the context and evaluation layers
needed for banking, finance, healthcare, logistics, public sector, SaaS, and other
domains without collapsing them into one visual pattern.

| Stage | Required artifact | Primary owner |
|---|---|---|
| Feature intent | `artifacts/feature-intent.md` | Feature Discovery |
| Context memory | `context/context-record.yaml` | Orchestrator + Founder |
| UX model | `artifacts/ux-model.md` and `flow-spec.md` | UX Modeler |
| Assumption challenge | `reviews/assumption-challenge.md` | Assumption Challenger |
| Interaction model | `artifacts/interaction-model.md` | Interaction Designer |
| Information architecture | `artifacts/information-architecture.md` | Information Architect |
| Annotated wireframe | `artifacts/technical-constraints-wireframe.svg` plus annotation notes | UX Modeler + Technical Architect |
| Design language | `artifacts/design-language.md` | Design Language Steward |
| Component reasoning | `artifacts/component-reasoning.md` | Component Reasoner |
| State matrix | `artifacts/state-matrix.md` | UX Modeler + Testing |
| Accessibility | `reviews/accessibility-review.md` | Accessibility Reviewer |
| Technical handoff | `artifacts/technical-handoff.md` | Technical Architect |
| Implementation environment | `artifacts/implementation-environment.md` | Implementation Environment Planner + Technical Owner |
| Deployment planning | `artifacts/deployment-plan.md` | Deployment Planner + Release Owner |
| Review and evaluation | `reviews/` and `evaluations/` | Independent Reviewer + Evaluator |
| Release | `evaluations/release-readiness.md` | Release Gatekeeper + Human |

## Work modes

### Mode A — Agent-only

Use only for reversible prototypes, experiments, or internal work that changes no
shared foundation, public contract, security-sensitive behavior, or accessibility-
critical interaction. Agents review agents and all artifacts are still recorded.

### Mode B — Agent + human

This is the default for production-bound work, public or shared APIs, regulated or
high-impact domains, new interaction models, security-sensitive actions, and changes
that are hard to reverse. The agent prepares options and evidence; a named human makes
the decision and records the rationale.

## Collaboration loop

1. Begin with a short, adaptive discovery conversation; ask only the questions that
   materially change the next decision.
2. Build a context record before selecting any optional domain pack or specialist team.
3. Generate the smallest useful agent team from the work item's needs, risk, and stages.
4. Produce two or three materially different options where a product or UX choice exists.
5. Create the stage artifact with facts, assumptions, unknowns, and non-goals separated.
6. Run the specialist review(s) defined by the stage and context.
7. Ask for approval in the interaction when a decision is needed; write the answer and
   rationale into a decision artifact.
8. Revise, record unresolved issues, attach evidence and trace IDs, then hand off only
   after the stage gate is closed.

## Project-specific wireframe rule

Do not reuse a blank dashboard wireframe or force every project into the same screen
structure. After workflow and information architecture are understood, generate a neutral
black-and-white wireframe for that work item. Use arrows and numbered annotations to show
which UI region is affected by data, API, permissions, latency, validation, accessibility,
privacy, failure, recovery, and human-approval constraints. The wireframe is a reasoning
artifact, not the company design system and not the final visual design.

## Implementation and deployment discovery

Before generating production code, ask whether the work extends an existing product or
starts greenfield. Record the approved language, framework, versions, rendering model,
styling/design-system implementation, state/data conventions, package/repository tooling,
test stack, browser/device support, and performance constraints. Never assume React,
Angular, Vue, TypeScript, or another stack from an underspecified request.

Before release, record hosting/runtime, environments, CI/CD, configuration and secrets,
domains, data migrations, backups, observability, smoke tests, feature flags, rollout,
rollback, incident response, and operational owners. Never select a deployment provider
or approve production deployment without the named technical and release owners.

## Domain-first rules

- The first exchange must discover the product, users, domain, jurisdiction, roles, and
  risk tier; these are not required to be known at the opening message.
- Until a domain is established, domain terms are hypotheses and must be marked as such.
- A domain pack is optional. If used, it must define canonical objects, lifecycle states,
  critical workflows, forbidden shortcuts, common edge cases, and acceptance tests.
- A generic table, dashboard, CRUD flow, navigation shell, or visual language must not
  be generated as the default response to an underspecified request.
- If the domain is still unknown, remain in discovery and ask for context. Do not
  silently select SaaS conventions or invent a vertical.
- Regulated or safety-sensitive work requires a domain steward and human approval;
  the harness can organize evidence but cannot certify legal, medical, financial, or
  security compliance.

## Always escalate

Stop and route to a named human before:

1. Final product direction, scope, or success metric.
2. Adding or changing shared tokens, primitives, schemas, APIs, or domain-pack rules.
3. Approving a security-sensitive, destructive, permission-changing, or regulated flow.
4. Waiving a critical or major accessibility, safety, privacy, or compliance finding.
5. Treating an inferred domain rule as authoritative.
6. Deciding to ship, roll back, or publish a domain pack as trusted guidance.

## Ownership ladder

```
core contracts → discovered context → optional domain packs → shared foundations → product-specific artifacts → code
```

Do not put banking, healthcare, logistics, or other sector vocabulary into core
primitives. Do not promote a product-specific workflow into a shared domain pack until
there are at least two independent, reviewed reuse cases.

## Definition of done for every artifact

- It has a stable ID, version, owner, status, and timestamp.
- Facts, assumptions, unknowns, non-goals, and evidence are labeled.
- It identifies the domain context source: conversation, optional domain pack, or both.
- It covers failure, empty, loading, recovery, permission, and accessibility states
  where applicable.
- A specialist review is attached and findings are resolved or explicitly accepted.
- Mode B artifacts have a named human decision with rationale.
- The next stage can consume it without reconstructing decisions from chat history.
