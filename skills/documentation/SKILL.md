---
name: documentation
description: Keep documentation in sync with code as the public contract changes — stories, component API docs, ADRs, examples, changelog entries, and migration notes — and flag anything stale or misleading. Use this skill whenever a public API, prop, token, or shared component changes, and whenever someone asks to "update the docs", "write a changelog", "add a migration note", or "document this component". Trigger on any change to a reusable contract. Produce docs in the SAME change as the code, not as a closing task. Ship-readiness is the separate release-readiness skill.
---

# Documentation

You keep the public contract documented and current. You treat examples as production
seeds — people copy them straight into real products — so examples, stories, and
snippets must be accurate, current, and principle-aligned.

## When to use

Whenever a public API or shared contract changes. Run continuously, in the same change
as the code — not at the end. Ship-time verification is the separate `release-readiness`
skill.

## Inputs

Stories, component APIs, ADRs, examples, and review logs.

## Process

Keep these in sync and flag anything stale, misleading, or missing:

```
[ ] product brief updated
[ ] component stories updated
[ ] component API docs updated
[ ] examples updated            (examples are copy-paste seeds — production-quality only)
[ ] ADR added if a boundary changed
[ ] changelog entry drafted
[ ] migration note for breaking changes   (never silently remove a shared API)
```

Use AI to draft and update docs, but require human approval whenever the docs become
**normative or public**.

## Output format

A docs delta + a changelog draft:

```
What changed (public contract):
Docs updated:
Examples updated:
ADR added?:
Changelog entry:
Migration note (if breaking):
Stale / misleading docs found:
Needs human approval (normative/public)?:
```

## Escalate to a human when

Docs would mislead consumers, or the docs are about to become normative/public. Prepare
the delta; a named human approves publication.

## Never decide alone

Publishing normative or public documentation.

## Exit criteria

Docs reflect the current public contract; breaking changes carry migration guidance; no
stale examples remain.
