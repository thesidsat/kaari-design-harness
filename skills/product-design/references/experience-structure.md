# Experience Structure

Use this reference for steps 6, 8, 9, and 10. Treat the selected research as input, not
decoration: every major structure decision needs a finding, constraint, or recorded decision
behind it.

## Step 6 — UX model

Describe the product before describing screens:

- actors, affected non-users, goals, contexts, abilities, and constraints;
- jobs and outcomes, including current workarounds and service handoffs;
- canonical objects, relationships, ownership, permissions, and lifecycle states;
- primary and secondary workflows, triggers, decisions, interruptions, and endings;
- the organizing idea users should be able to explain in one sentence; and
- conflicts between user goals, business goals, policy, and operational reality.

Show the smallest end-to-end model that serves the selected direction. Where the evidence
supports more than one materially different model, compare two or three models against the
research and route the choice through the active decision authority. Do not silently collapse the options.

Completion evidence: a model of actors, objects, lifecycles, and end-to-end workflows;
trace links to research; rejected alternatives with reasons; and visible unknowns.

## Step 8 — Interaction model

Define how people act on the model:

- core verbs and which roles may perform them;
- direct, staged, conversational, batch, or system-initiated actions and why each fits;
- selection, creation, editing, review, approval, cancellation, and undo semantics;
- validation timing, feedback, progress, confirmation, and prevention of duplicate actions;
- permission boundaries and how hidden, unavailable, and denied actions differ;
- optimistic, delayed, partial, stale, offline, and failed operations;
- destructive or high-impact actions, including preview, confirmation, recovery, and audit;
- keyboard, pointer, touch, assistive-technology, and constrained-attention use; and
- transitions to people, support, or offline service when the interface cannot finish the job.

Model critical interactions as state transitions, not a list of screens. Preserve user
intent across errors and interruptions.

Completion evidence: interaction principles, action/state transitions, permission and
recovery behavior, and rationale linked to the UX model.

## Step 9 — Information architecture

Build the structure from user priorities and object lifecycles:

- inventory content, actions, objects, statuses, help, policy, and history;
- group and label them using language validated in research;
- define hierarchy, navigation, orientation, search, filtering, and cross-linking;
- show which content changes by role, permission, lifecycle state, and device;
- rank what must be visible, available on demand, or deliberately absent; and
- test the structure against each critical workflow, including return visits and recovery.

Do not begin with a sidebar, tab bar, dashboard, or sitemap template. A familiar shell is
acceptable only when the evidence supports it and alternatives were considered.

Completion evidence: content model, hierarchy and navigation map, task-to-location check,
terminology decisions, role visibility, and unresolved findability risks.

## Step 10 — Project-specific annotated wireframe

Create a neutral black-and-white wireframe after the UX, interaction, and IA decisions are
stable enough to test. It is a reasoning surface, not final visual design.

Show the complete critical workflow at representative wide and narrow viewports. Include
the states needed to understand behavior; do not show only a polished default. Use numbered
annotations to connect interface regions to:

- data source and freshness;
- API or service dependency and latency;
- role and permission rule;
- validation and error prevention;
- loading, empty, error, partial, stale, and recovery behavior;
- accessibility semantics, reading/focus order, and alternate input;
- privacy, security, or sensitive-data treatment;
- destructive, approval, audit, or human-handoff behavior; and
- responsive priority, reflow, overflow, and content preservation.

The layout must be specific to the product's work. Reject a wireframe that could be
relabelled for an unrelated product without structural change.

Completion evidence: separate non-empty wide and narrow wireframe artifacts, linked
critical-flow frames, numbered constraint annotations, meaningful default/failure/recovery
states, responsive continuity, and questions the wireframe exposed. A prose description,
single viewport, polished hero, or generic page skeleton does not complete step 10.
