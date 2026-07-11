# Component Reasoning — Completeness Review

- Artifact ID: `insurance-internal-ops-v1-component-reasoning-v1`
- Status: prototype
- Owner: Component Reasoner

| Need | Pattern selected | Why it fits | Rejected alternative |
|---|---|---|---|
| Move between active cases | Compact case queue | Preserves workload context while keeping one case primary | Dashboard KPI cards do not support evidence review |
| Understand readiness | Horizontal review trail | Shows lifecycle position without implying a final claim decision | Progress percentage falsely suggests objective completion |
| Inspect materials | Evidence ledger rows | Keeps document state, source, and action together | Thumbnail gallery over-emphasises imagery and wastes space |
| Resolve gaps | Finding list with expandable evidence | Supports reason, source, and human disposition in one sequence | Red/amber score alone hides the underlying evidence |
| Compare conflicting facts | Side-by-side source comparison | Makes disagreement inspectable | Selecting a single “best” extracted value hides uncertainty |
| Confirm outward action | Separate advisory action dock and dialog | Maintains draft → edit → explicit confirm boundary | One-click send creates consequential accidental action |
| Inspect history | Activity timeline | Connects actor, evidence, and rationale | Generic notification feed loses audit meaning |

## Product-specific components

### `CaseQueueItem`

- Purpose: identify a case, its current operational state, missing count, and last activity.
- States: default, selected, keyboard focus, blocked, processing, ready.
- Event: `select-case(caseId)`.

### `EvidenceRow`

- Purpose: show document type, usability/processing state, received time, and source action.
- States: usable, unreadable, processing, duplicate candidate, permission denied.
- A11y: status label is text; opening source moves focus to the preview heading.

### `FindingPanel`

- Purpose: explain missing, conflicting, or unreadable information with evidence links.
- Events: `open-source`, `resolve`, `refer`.
- A11y: heading structure and expandable region are programmatically related.

### `ActionDock`

- Purpose: show an advisory next action and require deliberate human confirmation.
- States: suggested, editing, ready to confirm, confirmed, rejected.
- A11y: confirmation result is announced through a polite live region.

## Shared primitives

Buttons, status badges, tabs, text fields, dialog, visually-hidden text, focus ring, and
stack/cluster layout helpers are reusable primitives. Claim-specific semantics remain
product-specific and must not enter the harness core.
