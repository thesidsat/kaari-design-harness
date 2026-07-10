# Changelog

The project is published as **Kaari: Design Harness** (`kaari-design-harness` on GitHub).

## Unreleased

- Added one canonical, versioned 19-stage lifecycle registry under the orchestrator skill.
- Added machine-checkable gate records, framework-choice rules, reviewer separation, and
  production-deployment boundaries.
- Bound gates to authoritative work-item state, recomputed artifact digests, and existing
  registry-declared evidence paths and digests.
- Added deterministic primary agent/skill routes, work-item snapshot digests, append-only
  implementation-contributor guards, symlink containment, and ownership-aware Claude sync.
- Added a two-surface dogfood path: the `prototype-builder` agent and
  `harness-prototype-sandbox` skill create reversible evidence without advancing gates.
- Added control-plane fixtures covering human framework and release gates, provisional
  greenfield choices, implementation evidence, independent-review identity, state downgrade,
  duplicate-key, expiry, and deployment-planning limits.
- Removed lifecycle ordering authority from agent prompts and capability indexes.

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
