# Technical Handoff — Claims Completeness Prototype

## Structure

- `prototype/index.html` — semantic application shell, dialogs, and synthetic case data.
- `prototype/styles.css` — provisional tokens, layout, responsive states, and focus styles.
- `prototype/app.js` — case selection, search/filtering, tabs, source preview, finding
  resolution, and explicit next-action confirmation.

## State model

```text
case selected → evidence inspected → finding opened → reviewer disposition saved
                                               ↘ next action edited → confirmed
```

Impossible transition: a suggested external request cannot become confirmed without the
confirmation dialog and reviewer acknowledgement.

## Data and permissions

The prototype uses synthetic fixture data only. Production must enforce authorization on
the server, preserve source provenance per extracted fact, redact sensitive fields, and
write append-only audit events for finding and action decisions.

## Events to implement in production

- `case.opened`
- `evidence.source_opened`
- `finding.disposition_saved`
- `case.referred`
- `next_action.edited`
- `next_action.confirmed`

Each event requires case ID, actor, timestamp, source/evidence links where applicable,
and a reason. Analytics must not include document contents or sensitive personal data.

## Prototype acceptance criteria

1. Reviewer can identify missing, conflicting, and unreadable information.
2. Reviewer can open supporting evidence without losing context.
3. Reviewer can confirm/edit/dismiss a finding.
4. An outward request is clearly advisory until explicitly confirmed.
5. Keyboard focus is visible and dialogs return focus to their trigger.
6. Layout remains usable at desktop and tablet widths.
