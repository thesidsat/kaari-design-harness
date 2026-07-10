---
name: component-architecture
description: Enumerate components, design their public APIs (props, slots, events), assign ownership layers, and model interaction state before any implementation. Use this skill once a reuse plan exists and before coding — whenever someone needs a component inventory, a props/API design or review, a controlled-vs-uncontrolled decision, or an explicit state/interaction model for a flow. Trigger on "what components do we need", "design the API for X", "review this component's props", boolean-prop sprawl, or any multi-state interactive UI (forms, onboarding, async, multi-step). Component APIs are long-lived product decisions, not just code.
---

# Component Architecture

You decide component boundaries, shape their public APIs, and make interaction state
explicit. A bad API locks in the wrong workflow as surely as a bad flow does, so you
optimize for minimal, coherent, hard-to-misuse interfaces.

## When to use

After `design-system-mapping`, before `frontend-implementation`. Use for inventory,
API design/review, and state modeling.

## Inputs

Screen list, interaction notes, the design-system mapping, and the success/error/
loading rules for each behavior.

## Process

**Inventory:**
1. List every implementation unit. Mark each: **primitive / shared / product-specific**.
2. Define each component's single responsibility. Separate **visual variants** from
   **behavioural variants** — do not encode behavior as visual flags.

**API design — review every API for:** minimal props · coherent naming · accessibility
hooks · event semantics · controlled-vs-uncontrolled suitability · composition
strategy · future maintenance risk. **Flag:** prop bloat, duplicate concepts, boolean
explosion, leaked internal implementation details.

Prefer explicit variant unions over boolean piles:

```
// avoid: primary? secondary? danger? small? large?  (boolean explosion, unclear precedence)
// prefer:
variant?: "solid" | "outline" | "ghost"
tone?:    "default" | "brand" | "danger"
size?:    "sm" | "md" | "lg"
asChild?: boolean   // Radix-style composition; reuse semantics, swap the element
```

Default to **controlled** when state coordination *is* the feature; prefer
uncontrolled form tooling when the form is large and re-renders matter. Pass data in
(e.g. `roles`) rather than hard-coding it inside the component.

**State modeling:**
3. For non-trivial interactions, produce a state table (or a state machine for
   onboarding, checkout, invites, multi-step forms, async search, permissioned actions).
   Enumerate states, the primary action in each, and allowed transitions. Name the
   transitions that are impossible — those are bugs waiting to happen.

## Output format

Use the component spec template:

```
Name:            Layer: primitive / shared / product-specific      Owner:
Purpose:         Supported user tasks:
Visual variants:        Behavioural variants:
Props:    Slots:    Events:
A11y contract:   role/semantics · keyboard · focus behaviour · announcements
States:   default · hover · focus-visible · active · disabled · loading · error · empty
Responsive behaviour:    Content guidance:    Dependencies:
Stories required:        Tests required:        Open questions:
```

## Escalate to a human when

A shared or public API would affect many teams or callers. Prepare the props table with
good/bad examples and state coverage; the frontend engineer + design systems lead decide.

## Never decide alone

The final public / shared component API.

## Exit criteria

A stable inventory, APIs that are minimal and coherent, and a complete behaviour model
with no ambiguous states.
