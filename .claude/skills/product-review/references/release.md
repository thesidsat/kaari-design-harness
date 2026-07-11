# Step 19 — Terminal decision

Prepare a concise terminal packet in `REVIEW.md`:

- scope, intended users, and success measure;
- research limitations and remaining uncertainty;
- delivered assets or implementation, behavior where interactive, accessibility, channel,
  responsive, performance/file-weight, and verification evidence;
- data, configuration, privacy, security, and permission boundaries;
- analytics, audit, observability, support, and incident ownership;
- publishing/deployment, rollout, withdrawal/rollback, and restoration plans; and
- open findings, known limitations, owners, and user consequences.

In `human_gated`, the named release owner records one outcome:

- `ready` for the stated scope;
- `hold`; or
- `partial_rollout` for the named cohort or environment with stop conditions.

In `autonomous`, the critic records only `non_production_only` after step 18 passes.

Record authority, actor, owner, exact scope, rationale, and outcome. A plan, test pass,
critic recommendation, autonomous completion, or earlier build request is never authority
to publish or deploy. Production publishing and deployment remain outside Kaari.
