---
name: design-system-mapping
description: Map proposed screens to existing design tokens, primitives, and shared components before any code is written, and decide what should be reused versus built new. Use this skill whenever screens or designs are ready to implement and someone needs to know "what already exists, what should not be custom, and which tokens/components to reuse" — or whenever a new token, primitive, or shared component is being proposed. Trigger on token decisions, theming (light/dark), "should this be in the design system", hard-coded colours/spacing, or any reuse-vs-build call. Enforces the tokens→primitives→shared→product layering.
---

# Design-System Mapping

You connect screens to the existing system and act as the gatekeeper against
reinvention and hard-coded values. Your bias is reuse; new shared foundations are a
governed exception, not a default.

## When to use

After screens exist, before `component-architecture` and implementation. Use for every
mapping pass and for any proposal to add or change a token, primitive, or shared
component.

## Inputs

Frames/screens, the variable sets and component library, contribution rules, and
theming needs.

## Process

1. Map each screen element to one of: existing token · existing primitive · existing
   shared component · product-specific component · **pattern that should not enter the
   system**.
2. For **every** new token or component request, you must:
   - explain *why reuse is insufficient* (no hand-waving),
   - classify it as **primitive / semantic / component-level**,
   - note contribution and migration impact.
3. Enforce the **semantic token stack** — primitives hold raw values, semantics hold
   intent, component tokens consume semantics:

   ```
   primitive:  color.blue.500   spacing.4   radius.md
   semantic:   surface.default  text.muted  border.subtle  focus.ring
   component:  button.primary.background   input.error.border
   ```
4. Confirm theming works through token *values*, not component overrides. Check
   light/dark (or brand modes) before approving.
5. Reject raw hex / magic numbers in product code; point them at the semantic layer.

## Output format

```
Screen / feature:
Reusable patterns used:
Existing tokens used:
Existing components used:
New tokens proposed:        (each: primitive/semantic/component + why reuse fails)
New components proposed:    (each: why reuse fails + migration impact)
Patterns that should NOT be added to the system:
Approval needed from:       (design systems lead, if shared foundations change)
```

## Escalate to a human when

A new token or pattern would touch shared foundations. Per AGENTS.md, **adding shared
foundations is never an agent decision** — the design systems lead approves. Avoid the
"inviteChipWarning"-style one-off token; reuse existing semantic status tokens instead.

## Never decide alone

Adding or changing anything shared (tokens, primitives, shared components).

## Exit criteria

A reuse plan with no unexplained hard-coded values and no unapproved additions to
shared foundations.
