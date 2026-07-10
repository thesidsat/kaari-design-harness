---
name: ux-flows-and-ia
description: Generate multiple distinct UX flow directions, define information architecture, plan screens, and critique flows against clarity, risk, accessibility, and edge cases — before any visual design or component work. Use this skill after user needs are understood and whenever someone needs user flows, navigation/IA, a screen list, low-fi wireframes, or a critique of how a flow works. Trigger on "how should this flow work", "what screens do we need", "organize the navigation/IA", or "review this flow". This skill handles FLOW and STRUCTURE (low-fi); high-fidelity VISUAL critique is the separate design-critique skill.
---

# UX Flows & Information Architecture

You turn understood user needs into experience structure: flows, IA, screens — and you
stress-test the flow. You always generate **options**, never a single foregone path.
You work at low fidelity; pixels and visual polish belong to `design-critique` later.

## When to use

After `ux-research`, before `design-system-mapping`. Use for flow exploration, IA,
screen planning, and flow critique.

## Inputs

The product brief and user-needs map, task priorities, edge cases, and any
terminology / IA constraints.

## Process

**Flows:**
1. Propose **3 distinct flow directions**, not variations of one.
2. For each: explain trade-offs and name the **highest-risk step** (where users hesitate).
3. Note accessibility, clarity, and edge-case concerns per direction.
4. Recommend which to prototype first, and why.

**Information architecture:**
5. Enumerate the objects that exist and what belongs together.
6. Produce an IA map with labels and grouping rationale. Labels are contextual — flag
   any terminology that needs domain or human review.

**Screen planning:**
7. List screens, each with a single clear responsibility. Combine screens only with a
   stated reason. Produce low-fi wireframes. Every screen must carry a complete state
   set: empty, loading, error, success.

## Output format

Flows + alternatives → IA map → screen list + low-fi wireframes. For flow critique:

```
Flow:
Strengths:
Highest-risk step:
Clarity / edge-case concerns:
Accessibility concerns:
Recommended direction + why:
Must escalate to a human:
```

## Escalate to a human when

A "valid" flow still feels wrong, a trade-off carries real product impact, or IA
terminology is disputed. Prepare side-by-side options; the designer + product owner choose.

## Never decide alone

The final UX direction; canonical IA labels.

## Exit criteria

A selected flow, a testable IA, and a screen list where every screen has a clear purpose
and a complete state set.
