---
name: harness-implementation-environment
description: Discover and record the project's framework, language, rendering model, styling, state, data, testing, package, repository, and compatibility constraints before implementation. Use after technical handoff and before generating code.
---

# Implementation Environment

Do not assume React, TypeScript, Tailwind, Next.js, or any other fashionable default.
Discover what the product and team actually require.

## Determine

- target surface: web, mobile, desktop, embedded, or multi-platform;
- existing product versus greenfield build;
- language and version: TypeScript/JavaScript, Dart, Swift, Kotlin, C#, or other;
- framework and version: React, Next.js, Angular, Vue/Nuxt, Svelte/SvelteKit, Flutter,
  React Native, native mobile, or the existing company stack;
- rendering and navigation: SPA, SSR, SSG, server components, native navigation, routing;
- styling and design-system implementation;
- state, forms, validation, data fetching, caching, and API conventions;
- package manager, monorepo/repository structure, linting, formatting, and code ownership;
- unit, component, integration, E2E, visual, and accessibility testing tools;
- browser/device support, localization, performance budgets, and compatibility constraints.

## Decision rules

Prefer the existing supported stack unless there is evidence that it cannot meet the
workflow. For greenfield work, compare viable options using team capability, product
requirements, accessibility, ecosystem maturity, hosting, performance, security,
maintenance, and migration cost.

Apply the gate matrix in
`../harness-orchestrator/references/control-plane.md`. Mode A may only record an evidenced
unchanged stack or a time-bounded, non-production greenfield choice. Changing an existing
stack always requires Mode B and named technical-owner approval. Every production-bound
choice requires a named human technical owner.

## Output

Write `artifacts/implementation-environment.md` with selected and rejected options,
versions, rationale, assumptions, constraints, ownership, and approval status. Attach a
gate record that passes the `implementation_environment_matrix` policy before code or an
implementation plan is generated.
