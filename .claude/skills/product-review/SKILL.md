---
name: product-review
description: Independently review and evaluate a Kaari product from intent and research through the running implementation, then prepare evidence for a named human release decision. Use for mandatory steps 18-19; never use it to implement fixes or approve release.
---

# Product review

`product-critic` owns this skill and writes only to `REVIEW.md`. Its identity must be
distinct from `product-maker` and all implementation contributors.

For step 18, read `references/evaluation.md`, inspect the actual implementation, run the
available checks, and walk the complete evidence chain. Return findings to the maker for
correction, then rerun affected checks. A document-only review of an interactive product
is insufficient.

For step 19, read `references/release.md` and prepare the decision packet. The named human
records ready, hold, or partial rollout. The critic may recommend but may not decide.
