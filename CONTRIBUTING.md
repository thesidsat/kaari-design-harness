# Contributing

Thank you for contributing to Kaari: Design Harness.

## Before opening a change

- Read `AGENTS.md` and the relevant stage/skill contract.
- Keep core contracts domain-agnostic.
- Put sector-specific guidance under an isolated example or optional domain pack.
- Add or update an artifact, test, and documentation when behavior changes.
- Do not commit secrets, customer data, private prompts, or unredacted traces.

## Pull requests

Every pull request should explain:

- the problem and non-goals;
- the artifact or contract changed;
- tests and evaluations run;
- security/privacy implications;
- migration or compatibility impact.

Changes to schemas, stage gates, connectors, or public APIs require an explicit review
from a maintainer. A polished output is not a substitute for a reviewable artifact.

## Domain packs and examples

Contributors must state whether content is synthetic, consented, or public. Domain packs
need a named steward, sources, confidence labels, unsupported cases, and adversarial
examples. Examples must not be loaded as default context.
