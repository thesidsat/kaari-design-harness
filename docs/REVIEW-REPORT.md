# Harness package review

## Current architecture

The package exposes two agents, five composite skills, and one canonical 19-step flow.
Research is mandatory and precedes design. Implementation and verification are explicit
inside step 16. Four mode-aware decision checkpoints replace per-stage approval ceremony.

## Covered end to end

- adaptive problem and context discovery;
- user, sector, competitor, complete-flow, and visual research;
- six-track claim/source provenance, contradiction handling, and mode-selected direction;
- UX, assumption challenge, interaction, IA, annotated wireframes, and design language;
- components, states, accessibility, engineering contracts, and stack choice;
- working implementation, behavior tests, responsive/browser evidence, and operations;
- independent running-product evaluation and mode-specific terminal decision.

## Runtime coverage

Canonical Markdown/YAML lives under `agents/` and `skills/`. Claude Code consumes the
managed `.claude/` mirror. Codex and other runtimes use the same role, workflow, evidence,
and authority contracts through their own loading and delegation mechanisms.

## Boundaries

No domain, framework, dashboard, or company design system is loaded by default. The
insurance material is an isolated example. Kaari does not certify compliance or perform
production deployment. It makes evidence, uncertainty, implementation, and consequential
human decisions inspectable.
