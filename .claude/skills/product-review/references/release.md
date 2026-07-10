# Step 19 — Terminal decision

Prepare the evidence packet before resolving the terminal decision by mode.

The packet in `REVIEW.md` must summarize:

- approved scope, success measure, and intended users;
- research/date limitations and accepted uncertainty;
- build, typecheck, lint, test, accessibility, responsive, performance, and smoke evidence;
- environment variables and data boundaries;
- analytics, audit, observability, support, and incident ownership;
- migration, feature-flag, rollout, rollback, and restoration paths;
- open findings, known limitations, user impact, and expiry of any accepted risk;
- documentation and changelog alignment with the public contract.

In `human_gated`, the named release owner records one of:

- `ready`: approved for the recorded scope;
- `hold`: release is not approved; the decision is complete and the run terminates held;
- `partial_rollout`: approved only for the named cohort/environment with stop conditions.

In `autonomous`, the critic records only `non_production_only` after step 18 passes. This
completes step 19 but is not ready, rollout authority, or deployment permission.

Record authority, actor, accountable owner, scope, rationale, evidence version, and date.
Kaari never interprets a plan, test pass, critic recommendation, autonomous completion, or
earlier build request as production release authorization.
