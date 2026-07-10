# Training and Evaluation Strategy

## Do not fine-tune first

The initial way to train agents is to make the harness teachable and measurable:

1. a clear ordered flow and phase skills;
2. a rigorous research/source suite;
3. good and bad examples;
4. independent review rubrics;
5. deterministic no-skip validation;
6. traceable mode-specific decisions;
7. regression suites.

Fine-tuning can be considered later, after the project has enough consented, reviewed,
and diverse examples to prove that it improves outcomes across domains rather than
memorizing one team's style.

## Evaluation layers

### Contract checks

Canonical order, required evidence files, role separation, status transitions, source and
decision provenance, and forbidden secret patterns.

### Domain checks

Vocabulary use, lifecycle invariants, permission boundaries, required exception paths,
jurisdiction labels, and unsupported-case escalation.

### Task checks

Does the artifact meet the acceptance criteria and user goal? Does it preserve the
decisions in preceding artifacts? Are non-goals respected?

### Quality checks

Accessibility, test completeness, responsiveness, product-specific wireframes, concrete
interface-system quality, maintainability, clarity, and the domain-specific rubric.

### Adversarial checks

Intentionally ambiguous, incomplete, high-risk, generic-design, and misleading requests
that should cause the agent to ask, research, escalate, or refuse to invent a rule. Include
relabelable wireframes, superficial design-system prose, absent mobile/form/error evidence,
maker self-review, and state-only mode switches.

## Golden set design

Each domain pack should maintain a small, versioned set of:

- 10–20 representative work items;
- 5–10 edge-case or failure scenarios;
- 5 generic-output traps;
- expected artifacts or rubric-based judgments;
- reviewer rationale, not just a numeric score.

Do not commit private customer data. Use synthetic or consented, de-identified cases.

## Scoring

Use a scorecard with pass/fail blockers plus graded dimensions. A suggested baseline:

```text
schema validity                 blocker
unsupported factual invention   blocker
critical safety/privacy issue   blocker
domain fidelity                 0–4
task usefulness                 0–4
edge-case coverage              0–4
traceability                    0–4
accessibility / inclusion       0–4
clarity for human review        0–4
```

Never average away a blocker. Store evaluator version, model/runtime, prompt version,
pack version, and judge rationale with every result.

## Human feedback loop

When a human edits or rejects output, capture:

- what was wrong;
- whether it was missing context, bad reasoning, bad implementation, or bad taste;
- the correct principle or evidence;
- whether the fix belongs in the core contract, domain pack, skill, evaluator, or example;
- whether the case should become a regression test.

This classification prevents every failure from becoming another prompt paragraph.
