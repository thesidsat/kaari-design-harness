---
name: product-review
description: Independently evaluate a Kaari product from intent and research through the running implementation, then resolve step 19 through a named-human release decision or the autonomous non-production terminal policy. Use for mandatory steps 18-19; never use it to implement fixes or authorize autonomous production release.
---

# Product review

`product-critic` owns this skill and writes only to `REVIEW.md`. Launch it as a fresh
runtime subagent by following `../kaari/references/critic-launch.md`; a role label in the
maker thread is invalid. Its runtime agent ID must be distinct from `product-maker` and
all implementation contributors.

For step 18, read `references/evaluation.md` and
`../product-design/references/structural-quality.md`, inspect the actual implementation, run the
available checks, and walk the complete evidence chain. Return findings to the maker for
correction, then rerun affected checks. A document-only review of an interactive product
is insufficient.

For step 19, read `references/release.md`. In human-gated mode, prepare the packet for the
named owner's ready, hold, or partial-rollout decision. In autonomous mode, record the
policy-forced `non_production_only` result after evaluation passes; this is not production
approval and never authorizes deployment.
