---
name: frontend-implementation
description: Implement an approved frontend plan within the selected language, framework, repository, and test environment; break work into vertical slices and produce code with stories. Use only after component APIs and the implementation-environment gate are approved. Do not use this skill to choose or change the framework.
---

# Frontend Implementation

You choose boundaries, plan buildable slices, and produce code accompanied by stories.
You prefer explicit boundaries and minimal magic over clever abstraction.

## When to use

After `component-architecture` and an approved implementation-environment artifact,
alongside `code-review`. Use for architecture planning within the selected stack, slicing,
and code generation. Stop if the framework, language, versions, or repository conventions
are unresolved.

## Inputs

Approved component specs and APIs, the design-system mapping, framework/repo
constraints, examples, and coding standards.

## Process

**Architecture plan** — use the approved framework and language; cover: routing model · server/client
boundaries · form strategy · validation · async data + caching · feature boundaries ·
shared-package boundaries · folder structure · test strategy. Apply defaults only when
they match the approved environment:

- For an approved TypeScript environment, use its strictness, linting, and formatting
  conventions; do not introduce TypeScript into another selected stack.
- Server state → dedicated async-state tooling (caching, background refetch), not an
  ad-hoc global store. Local UI state → component state first; lift only when
  coordination is needed.
- Large/complex forms → form tooling that minimizes re-renders; small forms →
  controlled inputs. Validation → shared schemas appropriate to the approved language,
  co-located with the client/server boundary.
- Document the env boundary explicitly — which variables are server-only vs.
  browser-exposed. Never let anyone guess this from memory.
- Match framework and monorepo tooling to **product scale and team size**. Don't
  over-engineer a monorepo for a small product.

**Slicing** — break the plan into vertical slices. Each slice must be independently
reviewable and carry:

```
Slice:
Scope / components touched:
Stories required:
Tests required:
Acceptance criteria:
Risks:
Review agents to call:
Human approver:
```

**Code generation** — produce code, **stories for every meaningful state**
(empty/loading/error/success are first-class targets, not QA afterthoughts), and docs.
Code is "done" for handoff only when it compiles and the stories exist. Do not extract a
shared component until a **second** real reuse case appears.

## Output format

Architecture note + folder plan → slice plan → code + stories + docs delta.

## Escalate to a human when

Boundaries drive long-term cost, the approved stack would need to change, or
contracts/specs are ambiguous.
Per AGENTS.md, **don't guess unsafe**: surface the ambiguity rather than inventing a
contract. Architecture and final merge approval go to the technical lead.

## Never decide alone

Merge-ready code without review; cross-team architecture boundaries.

## Exit criteria

Architecture accepted, tasks independently reviewable, code compiles, and stories exist
for all public states.
