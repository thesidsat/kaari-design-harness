# Product Design Reasoning Flow

This is the harness's complete reusable flow. Each stage consumes prior artifacts and
produces an artifact for the next stage.

## 1. Feature intent

Understand the problem before the solution: primary goal, user jobs, pain points,
business goals, constraints, success metrics, product/domain, and non-goals.

## 2. Context memory

Maintain a living record of product vision, users/JTBD, current navigation and IA, domain
vocabulary, design system, brand language, technical constraints, APIs/data models,
previous decisions, analytics, user feedback, and accessibility expectations.

## 3. UX model

Model the happy path and every meaningful alternate path: loading, empty, error, success,
validation, offline, permission denied, timeout, conflict, recovery, undo, and manual
fallback.

## 4. Assumption challenge

Ask whether the feature needs to exist, whether steps can be removed, whether login is
necessary, whether a modal is appropriate, whether the user can recover, and what evidence
supports the decision. Produce real alternatives.

## 5. Interaction model

Specify hover, focus, keyboard, touch, long press, animation, reduced motion, optimistic
updates, validation, undo, retry, interruption, and feedback. Define behavior before pixels.

## 6. Information architecture

Define hierarchy, importance, grouping, navigation, entry points, search/filtering,
progressive disclosure, and permission-aware visibility. Explain why each choice matches
the user's mental model.

## 7. Project-specific annotated wireframe

Generate a neutral black-and-white wireframe from the approved workflow and information
architecture. Use arrows or numbered callouts to connect technical questions—data source,
permissions, latency, validation, failure, accessibility, privacy, and human approval—to
the exact UI region they affect. Do not start from a reusable generic dashboard template.
The work item owns its wireframe because its constraints determine the structure.

## 8. Design language

Choose or map mood, typography, spacing, density, radius, motion, iconography, and tone.
If a company system exists, map to it. If not, label the direction provisional. Never
confuse the neutral black-and-white wireframe with the design system.

## 9. Component reasoning

Explain why a card, table, accordion, tabs, wizard, search, or another pattern supports
the job. Define component API, ownership, composition, responsive behavior, and states.

## 10. State generation

For each important component and flow, cover default, hover, focus, disabled, loading,
empty, success, failure, validation, offline, permission denied, and recovery.

## 11. Accessibility

Specify semantics, ARIA, keyboard order, focus management, contrast, screen-reader copy,
reduced motion, touch target size, zoom/reflow, and cognitive load.

## 12. Engineering handoff

Produce structure, state machine, API contracts, events, analytics, feature flags,
performance notes, privacy boundaries, integration assumptions, and behavior-level tests.

## 13. Framework, language, and implementation environment

Ask whether the product is existing or greenfield. Record the selected language,
framework and versions—such as React/Next.js, Angular, Vue/Nuxt, Svelte/SvelteKit,
Flutter, React Native, or native mobile—plus rendering, routing, styling, state/data,
package, repository, testing, browser/device, localization, and performance choices.
Compare options when necessary; do not default to React. A technical owner approves.

## 14. Deployment planning

Record the hosting/runtime provider, environments, CI/CD, secrets, domains, TLS, storage,
data migrations, backups, health checks, observability, smoke tests, feature flags,
phased rollout, rollback, incident response, support, and post-release validation. Keep
the plan provider-neutral until company constraints are understood.

## 15. Review and evaluation

Critique cognitive load, unnecessary steps, design-system fit, missing edge cases,
accessibility, domain leakage, false certainty, and implementation risk. Use synthetic or
consented fixtures and record reviewer corrections as regression cases.

## 16. Release decision

A named human records ready, hold, or partial rollout with rationale. Agents prepare
evidence; they do not approve product direction, high-impact behavior, or release.
