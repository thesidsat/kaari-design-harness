# Product Design Reasoning Reference

This document explains selected lifecycle capabilities. It is intentionally
non-authoritative and does not define completeness, ordering, gates, or transitions. The
only executable lifecycle contract is
`skills/harness-orchestrator/references/lifecycle.yaml`; its interpretation is defined in
`skills/harness-orchestrator/references/control-plane.md`.

## Feature intent

Understand the problem before the solution: primary goal, user jobs, pain points,
business goals, constraints, success metrics, product/domain, and non-goals.

## Prototype evidence outside the lifecycle

When the user explicitly requests a working dogfood build before a human gate closes,
the prototype-builder agent and prototype-sandbox skill may create an isolated,
non-production experience under `prototypes/`. This produces learning evidence only: the
current stage stays unchanged, the stack remains provisional, the build expires, and the
normal framework, implementation, review, evaluation, and release gates still apply.

## Context memory

Maintain a living record of product vision, users/JTBD, current navigation and IA, domain
vocabulary, design system, brand language, technical constraints, APIs/data models,
previous decisions, analytics, user feedback, and accessibility expectations.

## UX model

Model the happy path and every meaningful alternate path: loading, empty, error, success,
validation, offline, permission denied, timeout, conflict, recovery, undo, and manual
fallback.

## Assumption challenge

Ask whether the feature needs to exist, whether steps can be removed, whether login is
necessary, whether a modal is appropriate, whether the user can recover, and what evidence
supports the decision. Produce real alternatives.

## Interaction model

Specify hover, focus, keyboard, touch, long press, animation, reduced motion, optimistic
updates, validation, undo, retry, interruption, and feedback. Define behavior before pixels.

## Information architecture

Define hierarchy, importance, grouping, navigation, entry points, search/filtering,
progressive disclosure, and permission-aware visibility. Explain why each choice matches
the user's mental model.

## Project-specific annotated wireframe

Generate a neutral black-and-white wireframe from the approved workflow and information
architecture. Use arrows or numbered callouts to connect technical questions—data source,
permissions, latency, validation, failure, accessibility, privacy, and human approval—to
the exact UI region they affect. Do not start from a reusable generic dashboard template.
The work item owns its wireframe because its constraints determine the structure.

## Design language

Choose or map mood, typography, spacing, density, radius, motion, iconography, and tone.
If a company system exists, map to it. If not, label the direction provisional. Never
confuse the neutral black-and-white wireframe with the design system.

## Component reasoning

Explain why a card, table, accordion, tabs, wizard, search, or another pattern supports
the job. Define component API, ownership, composition, responsive behavior, and states.

## State generation

For each important component and flow, cover default, hover, focus, disabled, loading,
empty, success, failure, validation, offline, permission denied, and recovery.

## Accessibility

Specify semantics, ARIA, keyboard order, focus management, contrast, screen-reader copy,
reduced motion, touch target size, zoom/reflow, and cognitive load.

## Engineering handoff

Produce structure, state machine, API contracts, events, analytics, feature flags,
performance notes, privacy boundaries, integration assumptions, and behavior-level tests.

## Framework, language, and implementation environment

Ask whether the product is existing or greenfield. Record the selected language,
framework and versions—such as React/Next.js, Angular, Vue/Nuxt, Svelte/SvelteKit,
Flutter, React Native, or native mobile—plus rendering, routing, styling, state/data,
package, repository, testing, browser/device, localization, and performance choices.
Compare options when necessary; do not default to React. Follow the control-plane matrix:
production choices and changes to an existing stack require the named technical owner;
Mode A can only record an evidenced unchanged stack or a time-bounded prototype choice.

## Deployment planning

Record the hosting/runtime provider, environments, CI/CD, secrets, domains, TLS, storage,
data migrations, backups, health checks, observability, smoke tests, feature flags,
phased rollout, rollback, incident response, support, and post-release validation. Keep
the plan provider-neutral until company constraints are understood. This capability plans;
it does not deploy or authorize production deployment.

## Review and evaluation

Critique cognitive load, unnecessary steps, design-system fit, missing edge cases,
accessibility, domain leakage, false certainty, and implementation risk. Use synthetic or
consented fixtures and record reviewer corrections as regression cases.

## Release decision

A named human records ready, hold, or partial rollout with rationale. Agents prepare
evidence; they do not approve product direction, high-impact behavior, or release.
