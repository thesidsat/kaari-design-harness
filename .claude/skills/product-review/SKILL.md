---
name: product-review
description: Independently evaluate Kaari work from intent and research through the actual static or interactive deliverables, then resolve step 19 through a named-human terminal decision or the autonomous non-production policy. Use for mandatory steps 18–19; never implement fixes, publish, deploy, or authorize autonomous production release.
---

# Product review

Separate fresh `product-critic` tasks own steps 18 and 19 and write findings to `REVIEW.md`.
Follow `../kaari/references/critic-launch.md`; a critic label in the maker task is invalid.

For step 18, read `references/evaluation.md`, inspect every actual deliverable in its
intended context, operate interactive work, rerun relevant checks, and walk the evidence
chain. Return findings to the maker, then use a fresh critic task to verify critical and
major corrections. A description of an asset or interactive product is not the deliverable.

For step 19, read `references/release.md`. In human-gated mode, prepare evidence for the
named owner's `ready`, `hold`, or `partial_rollout` decision. In autonomous mode, record
only `non_production_only` after evaluation passes. Neither outcome deploys production.
