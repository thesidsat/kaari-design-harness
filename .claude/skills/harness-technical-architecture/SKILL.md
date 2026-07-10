---
name: harness-technical-architecture
description: Translate a reviewed workflow into a provider-neutral technical plan, constraints, data boundaries, and failure behavior. Use before implementation or when technical feasibility changes the product choice.
---

# Harness Technical Architecture

Explain how the workflow can work without pretending that a model, connector, or API is
reliable by default.

## Cover

- system boundaries and source of truth;
- data classification, retention, and redaction;
- identity, roles, permissions, and audit events;
- API and integration assumptions;
- latency, availability, and cost constraints;
- model uncertainty and human fallback;
- migration, rollback, observability, and test seams.

## Output

Write `artifacts/architecture.md` and `artifacts/technical-constraints.md`. Separate
known constraints, assumptions, unresolved decisions, and recommended experiments.
