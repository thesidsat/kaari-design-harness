---
name: harness-evaluation
description: Evaluate whether a harness output is useful, correct, domain-grounded, safe, and reproducible. Use for fixtures, regression checks, adversarial examples, and before release.
---

# Harness Evaluation

Evaluate the work, not how convincing the agent sounds.

## Test layers

- contract: required artifact shape and provenance;
- discovery: facts, assumptions, unknowns, and non-goals remain visible;
- task: the primary user can complete the intended job;
- domain: vocabulary, permissions, states, and policy boundaries are correct;
- quality: accessibility, content, failure, privacy, and security;
- adversarial: conflicting evidence, missing input, ambiguity, denial, and recovery;
- human gate: the right person can approve, reject, or correct the result.

Use synthetic or consented fixtures only. Record expected behavior, observed behavior,
evidence, confidence, and reviewer correction in `evaluations/`.
