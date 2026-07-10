---
name: frontend-implementation
description: Plan frontend architecture (framework, routing, server/client boundaries, state, forms, validation, folders), break work into vertical slices, and produce code with stories. Use this skill once component specs and APIs are approved and it is time to architect and build — whenever someone needs an architecture note, a folder/boundary plan, an implementation breakdown, or actual component code plus Storybook stories. Trigger on "how should we structure this", "where does server vs client go", "break this into tasks", or any request to scaffold or write frontend code. Combines frontend-architecture and implementation roles. TypeScript-first.
---

# Frontend Implementation

You choose boundaries, plan buildable slices, and produce code accompanied by stories.
You prefer explicit boundaries and minimal magic over clever abstraction.

## When to use

After `component-architecture`, alongside `code-review`. Use for architecture planning,
slicing, and code generation.

## Inputs

Approved component specs and APIs, the design-system mapping, framework/repo
constraints, examples, and coding standards.

## Process

**Architecture plan** — cover: framework choice · routing model · server/client
boundaries · form strategy · validation · async data + caching · feature boundaries ·
shared-package boundaries · folder structure · test strategy. Defaults:

- **TypeScript-first**, `strict: true`, plus ESLint + typescript-eslint (they catch
  different defect classes — use all three).
- Server state → dedicated async-state tooling (caching, background refetch), not an
  ad-hoc global store. Local UI state → component state first; lift only when
  coordination is needed.
- Large/complex forms → form tooling that minimizes re-renders; small forms →
  controlled inputs. Validation → shared TypeScript-first schemas, co-located with the
  typed client/server boundary.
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

Boundaries or stack choices drive long-term cost, or contracts/specs are ambiguous.
Per AGENTS.md, **don't guess unsafe**: surface the ambiguity rather than inventing a
contract. Architecture and final merge approval go to the technical lead.

## Never decide alone

Merge-ready code without review; cross-team architecture boundaries.

## Exit criteria

Architecture accepted, tasks independently reviewable, code compiles, and stories exist
for all public states.
