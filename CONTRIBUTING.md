# Contributing

Thank you for contributing to Kaari: Design Harness.

## Before opening a change

- Read `AGENTS.md`, the current flow step, and the relevant phase skill.
- Keep core contracts domain-agnostic.
- Put sector-specific guidance under an isolated example or optional domain pack.
- Add or update substantive evidence, a regression check, and documentation when behavior changes.
- Do not commit secrets, customer data, private prompts, or unredacted traces.

## Pull requests

Every pull request should explain:

- the problem and non-goals;
- the evidence, skill, or contract changed;
- tests and evaluations run;
- security/privacy implications;
- migration or compatibility impact.

Changes to the canonical flow, human gates, connectors, or public agent/skill surfaces
require an explicit maintainer review. A polished output is not a substitute for research,
working behavior, and independent review evidence.

## Domain packs and examples

Contributors must state whether content is synthetic, consented, or public. Domain packs
need a named steward, sources, confidence labels, unsupported cases, and adversarial
examples. Examples must not be loaded as default context.
