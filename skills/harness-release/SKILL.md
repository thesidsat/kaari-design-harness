---
name: harness-release
description: Prepare a work item or harness contribution for human release approval. Use after review and evaluation when changes may be shared, deployed, published, or promoted into a reusable pack.
---

# Harness Release

Release readiness is a decision supported by evidence, not an agent assertion.

## Check

- artifact and decision trace is complete;
- critical and major findings are resolved or explicitly accepted;
- domain claims are sourced and bounded;
- permissions, privacy, accessibility, and failure behavior are documented;
- examples are synthetic or consented;
- migration, rollback, incident, and support notes exist;
- documentation and changelog match the package;
- named human release owner records ready, hold, or partial rollout.

## Output

Write `evaluations/release-readiness.md` and stop for the named human's decision.
