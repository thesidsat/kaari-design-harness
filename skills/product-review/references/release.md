# Step 19 — Human release decision

Prepare, but do not make, the release decision.

The packet in `REVIEW.md` must summarize:

- approved scope, success measure, and intended users;
- research/date limitations and accepted uncertainty;
- build, typecheck, lint, test, accessibility, responsive, performance, and smoke evidence;
- environment variables and data boundaries;
- analytics, audit, observability, support, and incident ownership;
- migration, feature-flag, rollout, rollback, and restoration paths;
- open findings, known limitations, user impact, and expiry of any accepted risk;
- documentation and changelog alignment with the public contract.

The named release owner records one of:

- `ready`: approved for the recorded scope;
- `hold`: not approved; step 19 remains blocked with required corrections;
- `partial_rollout`: approved only for the named cohort/environment with stop conditions.

Record owner, scope, rationale, evidence version, and date. Kaari never interprets a plan,
test pass, critic recommendation, or earlier build request as release authorization.
