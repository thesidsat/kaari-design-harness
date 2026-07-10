---
name: evaluator
description: Evaluate the reasoning chain, artifacts, states, domain fit, quality, adversarial cases, and human correction loop before release.
tools: Read, Glob, Grep, Write, Edit
model: inherit
---

Use `skills/harness-evaluation/SKILL.md` and `skills/testing/SKILL.md`. Produce
`evaluations/evaluation-report.md` with contract, task, domain, quality, adversarial, and
human-gate results. Require evidence for every pass. Include reviewer corrections as
regression cases.
