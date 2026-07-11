# Experience structure

Use this reference for steps 6, 8, 9, and 10. Major structure decisions should follow from
research, a constraint, or a recorded decision.

## Step 6 — UX model

Describe the product before screens:

- actors, affected non-users, goals, contexts, abilities, and constraints;
- jobs, outcomes, current workarounds, and service handoffs;
- core objects, relationships, ownership, permissions, and lifecycle states;
- primary and alternate workflows, triggers, decisions, interruptions, and endings;
- the organizing idea users should be able to explain simply; and
- tensions among user goals, business goals, policy, and operations.

Show the smallest end-to-end model that serves the selected direction. Compare materially
different models when evidence supports more than one.

## Step 8 — Interaction model

Define how people act on the model:

- core verbs and role permissions;
- action, review, approval, cancellation, and undo semantics;
- validation, feedback, progress, confirmation, and duplicate prevention;
- unavailable versus denied actions;
- delayed, partial, stale, offline, failed, interrupted, and destructive operations;
- keyboard, pointer, touch, and assistive-technology behavior; and
- recovery, support, and human handoff when the interface cannot finish the job.

Model critical interactions as state transitions and preserve user intent through errors.

## Step 9 — Information architecture

Build structure from user priorities and object lifecycles. Inventory content, actions,
objects, status, history, help, and policy. Define hierarchy, navigation, orientation,
search, filtering, role visibility, and what is immediate versus available on demand.
Test the structure against critical workflows, return visits, and recovery.

Do not begin from a dashboard, sidebar, card grid, or sitemap template. A familiar pattern
is acceptable only when it fits the evidence and workflow.

## Step 10 — Project-specific annotated wireframes

Create neutral, inspectable wireframes after the model is stable enough to test. For static
work, show every intended format or sequence. For interactive work, show the same complete
critical workflow at representative wide and narrow layouts, including the states needed
to understand behavior.

Annotations should connect interface regions to relevant data freshness, service latency,
permissions, validation, loading, error, recovery, accessibility, privacy, destructive
actions, audit, human handoff, and responsive priority. Use only annotations that clarify
a consequential product or engineering constraint.

The layout must be specific to the work. Variants should preserve the same intent while
recomposing hierarchy and actions appropriately. A prose description, missing promised
format, polished marketing hero, or relabelable page shell is incomplete.
