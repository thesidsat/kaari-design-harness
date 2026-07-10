# Changelog

The project is published as **Kaari: Design Harness** (`kaari-design-harness` on GitHub).

## Unreleased

- Reduced the public architecture from 17 agents and 25 skills to `product-maker`,
  `product-critic`, and five composite skills.
- Restored the complete 19-step product-design flow with mandatory research planning,
  five research tracks, synthesis, and a named-human direction gate.
- Added a browser/source research suite, claim provenance, complete-flow observation, four
  local design-reference lenses, and three distinct visual-territory requirements.
- Replaced per-stage gate/digest ceremony with living `PRODUCT.md`, `RESEARCH.md`,
  `SOURCES.yaml`, and `REVIEW.md` evidence plus one ordered `KAARI-RUN.yaml`.
- Added deterministic no-skip validation and three fixed human gates: direction, technical
  environment, and release.
- Made actual implementation and verification mandatory as step 16b and removed the
  prototype path that allowed an agent to select an unseen direction provisionally.
- Preserved ownership-aware Claude runtime sync and the dependency-free/no-Python boundary.

## 0.2.0 — 2026-07-09

- Reframed the repository as a reusable Markdown skills-and-agents harness.
- Added the complete product-design reasoning flow from feature intent to release decision.
- Added canonical harness skills for discovery, context, strategy, workflow, design systems,
  architecture, review, evaluation, and release.
- Added reusable agent roles for Codex, Claude Code, and compatible runtimes.
- Added Claude Code mirrors and Codex loading instructions.
- Removed the Python implementation layer so the package is portable and instruction-first.
- Kept the insurance workflow as an isolated, synthetic example only.

## 0.1.0

- Initial artifact-first harness contracts, domain-pack guidance, design-to-code skills,
  governance files, and insurance trial.
