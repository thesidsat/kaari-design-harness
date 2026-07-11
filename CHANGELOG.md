# Changelog

The project is published as **Kaari: Design Harness** (`kaari-design-harness` on GitHub).

## Unreleased

- Removed the shell run validator and all content-, filename-, image-, count-, and digest-
  based gates. The 19 steps now operate as a plain progress contract backed by evidence,
  mode decisions, and fresh independent critic tasks.
- Replaced self-reported visual scores and machine design heuristics with six plain outcome
  questions answered by a fresh critic inspecting the actual rendered work. Any failed
  question requires revision and recheck.
- Made `awesome-design-md` an optional reference library rather than a mandatory full-corpus
  inventory. Relevant visual benchmarks and direct product observation remain required.
- Retained two agents, five skills, all 19 ordered steps, product-specific wide/narrow
  interactive wireframes plus static-format structures, the interface-system specimen and
  representative outputs, and independent accessibility and deliverable review.

- Reduced the public architecture from 17 agents and 25 skills to `product-maker`,
  `product-critic`, and five composite skills.
- Restored the complete 19-step product-design flow with mandatory research planning,
  six research tracks, synthesis, and a named-human direction gate.
- Added a browser/source research suite, claim provenance, complete-flow observation, four
  local design-reference lenses, and three distinct visual-territory requirements.
- Replaced per-stage gate/digest ceremony with living `PRODUCT.md`, `RESEARCH.md`,
  `SOURCES.yaml`, and `REVIEW.md` evidence plus one ordered `KAARI-RUN.yaml`.
- Added explicit decision boundaries for direction, technical environment, and release.
- Made actual deliverable production and verification mandatory as step 16b and removed the
  prototype path that allowed an agent to select an unseen direction provisionally.
- Kept provider copies as the same two agents and five skills, without runtime sync or
  package-check machinery.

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
