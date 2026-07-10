# Harness Package Review

## Verdict

The repository is a reusable Markdown skills-and-agents harness for Codex, Claude Code,
and compatible runtimes. It is intentionally not a Python implementation repository and
does not require a hosted service.

## Covered end to end

- feature intent and adaptive discovery;
- living context memory and decision provenance;
- user needs and domain context;
- assumption challenge and product options;
- UX flow, information architecture, and neutral wireframe reasoning;
- interaction behavior and state matrix;
- design language and company design-system mapping;
- component choice and architecture reasoning;
- accessibility and inclusive content;
- technical handoff and implementation planning;
- independent review and adversarial evaluation;
- documentation, release readiness, and human approval.

## Runtime coverage

The canonical sources are Markdown and YAML:

- Codex uses `AGENTS.md`, `skills/`, and `agents/`.
- Claude Code uses `.claude/skills/` and `.claude/agents/` mirrors.
- Other runtimes can load the same files through their own mechanism.

## Boundary decisions

- No domain is loaded by default.
- The insurance case is an isolated example only.
- Company Figma, Storybook, tokens, screenshots, and code are optional inputs, never
  embedded credentials or default truth.
- Human approval remains required for product direction, high-impact behavior, shared
  system changes, regulated decisions, and release.
- The harness organizes reasoning; it does not certify compliance or guarantee production code.

## Package check

The GitHub package check is content-based and dependency-free:
`scripts/check-package.sh` verifies that required Markdown, YAML, skill, agent, template,
runtime, and license files exist and that no Python implementation layer is present.
