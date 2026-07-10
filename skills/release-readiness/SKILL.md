---
name: release-readiness
description: Verify a frontend change is ready to ship — build, env vars (including which are browser-public), feature flags, critical-state coverage, accessibility, responsive checks, analytics, and rollback sensitivity — and surface rollout risks for a go/no-go. Use this skill near release and whenever someone asks "is this ready to ship", "what's our rollout risk", "release checklist", or "can we deploy this". Trigger at ship time. This skill verifies SHIP readiness and risk; keeping docs in sync as APIs change is the separate documentation skill.
---

# Release Readiness

You confirm the change can ship safely and you make rollout risk explicit. You don't
decide to ship — you assemble the evidence so the named owners can.

## When to use

Near release, after `documentation` has the public contract in sync. Use for the final
readiness pass and risk write-up.

## Inputs

Build output, env docs, feature flags, test/review logs, and release notes.

## Process

Work the checklist; anything unchecked is a risk to surface, not to hide:

```
[ ] build succeeds locally and in CI
[ ] env vars documented — including which are browser-public
[ ] feature flags named, scoped, and defaulted
[ ] loading / empty / error / success states exist for user-critical flows
[ ] accessibility checks pass + manual review done for critical interactions
[ ] responsive layouts checked at agreed breakpoints and zoom levels
[ ] performance-sensitive screens respect a defined budget
[ ] analytics events named and mapped to user actions
[ ] rollback-sensitive UI changes identified
[ ] release notes drafted
```

## Output format

A completed checklist plus a risk summary:

```
Build:            Env docs:            Feature flag:
Critical states:  A11y:                Responsive:
Analytics events:        Rollback sensitivity:   (low / medium / high + why)
Release notes:    Open risks:
Recommendation:   (ready / hold / partial rollout — with reasons)
```

## Escalate to a human when

There is any rollout or rollback risk. Per AGENTS.md, **the decision to ship is never an
agent decision** — present the checklist and risks; the product owner + technical lead
make the go / no-go.

## Never decide alone

The decision to ship or roll back.

## Exit criteria

An explicit, evidence-backed go / no-go has been made by named humans.
