---
name: harness-review
description: Independently critique a harness artifact, workflow, design, architecture, or implementation for correctness, domain fit, accessibility, privacy, security, and failure recovery. Use before a gate or release.
---

# Harness Review

Review the artifact against its intended user job and evidence, not against personal taste.

## Review order

1. Restate the claim and intended user.
2. Check facts, assumptions, unknowns, and source provenance.
3. Walk primary, exception, recovery, permission, and accessibility paths.
4. Look for generic-domain leakage, hidden automation, missing evidence, and false certainty.
5. Rank findings as critical, major, minor, or observation.
6. Provide a concrete correction and the acceptance test for each finding.

Do not approve your own work. A human must accept critical or high-impact risk.

## Output

Write a review log with evidence, severity, owner, disposition, and unresolved questions.
At the registry's `independent_review` stage, the required outputs are
`reviews/integration-review.md` and `reviews/integration-corrections.md`; both review
identities must be absent from the implementation-contributor record.
