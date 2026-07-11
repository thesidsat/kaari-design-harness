# State Matrix — Claims Completeness Workspace

| Area | Default | Loading | Empty | Error | Permission | Recovery / success |
|---|---|---|---|---|---|---|
| Case queue | prioritised cases | skeleton rows | “No cases match” | retry queue | restricted queue note | filters cleared or queue refreshed |
| Case header | identity and review state | case shell | not applicable | case unavailable | masked customer fields | refreshed timestamp |
| Policy context | policy summary | policy lookup | no reference supplied | source unavailable | field-level masking | manual source link |
| Evidence ledger | document rows | per-row processing | no evidence supplied | unreadable/unsupported | open disabled with reason | retry or manual classification |
| Findings | missing/conflict/unreadable | analysis pending | all required information present | checklist unavailable | finding source hidden | confirm, edit, dismiss, or refer |
| Source preview | document excerpt | preview loading | no preview | processing failure | no access | close and return focus |
| Next action | advisory draft | preparing draft | no safe suggestion | downstream unavailable | confirm disabled | edited and explicitly confirmed |
| Activity | actor/evidence timeline | timeline loading | no recorded activity | audit unavailable | redacted detail | latest decision announced |

## Interaction states required everywhere

Default, hover, active, focus-visible, disabled, selected, busy, validation error, success,
and reduced-motion behaviour. Status must remain understandable in grayscale and without
icons.
