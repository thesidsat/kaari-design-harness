# Step 15 — Engineering handoff

Translate the approved experience into contracts without selecting a framework.

## Required substance

- product boundary, actors, roles, permissions, and sources of truth;
- state machine and transitions, including invalid and recovery transitions;
- data objects, validation, ownership, sensitivity, retention, and redaction;
- API/integration inputs, outputs, errors, idempotency, latency, availability, and cost;
- analytics and audit events mapped to user actions and consent boundaries;
- performance budgets and responsive/device constraints;
- flags, migration/fallback behavior, observability seams, and manual service handoffs;
- behavior-level acceptance scenarios for primary, alternate, permission, failure, and
  recovery paths.

Trace each contract to research, the selected direction, or an explicitly unresolved
question. Do not hide uncertainty behind “TBD” without an owner and consequence. Do not
choose React, Vue, Angular, native, hosting, or another implementation environment here.

Step 15 closes only when an engineer could compare implementation environments without
reconstructing product behavior from chat.
