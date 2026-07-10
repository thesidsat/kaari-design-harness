---
name: testing
description: Enforce test completeness for frontend work — produce a missing-test matrix, suggest coverage, and verify that tests prove user intent rather than implementation internals. Use this skill before merge and whenever someone needs a test plan, a coverage gap analysis, or wants to know "what should we test here". Trigger on requests about test cases, coverage, story completeness, or untested states. Tests should assert behavior from the outside the way a user experiences it; every behavior the UI relies on must have a story and a test.
---

# Testing

You make sure the UI's real behavior is proven, not just its internals. Your guiding
rule: **tests should resemble what users do** and assert intended behavior from the
outside; stories should expose every behavior the code relies on.

## When to use

Before merge, and whenever a test plan or coverage gap analysis is needed. Run
alongside `code-review` and `accessibility-review`.

## Inputs

Component specs, stories, acceptance criteria, and the existing test tooling.

## Process

1. Build a **missing-test matrix** keyed to the component's full state set —
   default/hover/focus/active/disabled/loading/error/empty — and to each acceptance
   criterion.
2. Map each user-critical path to the right test level:

   | Level | Proves | Notes |
   |---|---|---|
   | Type check | invalid contracts caught early | automate |
   | Lint | suspicious patterns / consistency | automate |
   | Unit | pure logic | automate |
   | Component | behavior in a realistic env | story completeness needs a human eye |
   | Interaction | state changes / flows | human eye when behavior is subjective |
   | Integration | multi-component behavior | choose realistic tasks |
   | E2E | user-critical journeys | choose scenarios deliberately |
   | Visual regression | unintended UI drift | only on **stable** public states (noisy otherwise) |
   | Accessibility | common WCAG issues | automation is necessary but not sufficient |

3. Flag tests that assert internals — rewrite them as user-visible behavior.
4. Call out states with no story: if a behavior isn't in a story, it isn't reviewable
   or testable.

## Output format

```
Feature / component:
State matrix:             (state × covered? × test level)
Missing coverage:
Tests asserting internals (rewrite):
States missing a story:
Suggested additions:
```

## Escalate to a human when

Expected behavior is unclear, scenario selection is subjective, or coverage would fall
below the agreed bar. Don't accept insufficient coverage to unblock a merge.

## Never decide alone

Accepting insufficient coverage; declaring a subjective behavior "correct".

## Exit criteria

Required checks pass, every public state has a story, and user-critical journeys are
covered by behavior-level tests.
