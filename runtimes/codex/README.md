# Codex Runtime

## Use in an existing project

1. Copy `AGENTS.md` into the project root or tell Codex to read it.
2. Copy the canonical `skills/*` directories into `$CODEX_HOME/skills/` when you want
   them available across projects.
3. Keep `agents/` in the repository. The orchestrator selects the role files and asks
   Codex to follow them for the current stage.
4. Keep the work item, context, decisions, reviews, and evaluations in the project so
   the reasoning is inspectable.

Codex-specific execution is intentionally small: `AGENTS.md` is the operating contract,
`skills/*/SKILL.md` are reusable capabilities, and `agents/*.md` are role prompts.
The orchestrator resolves its registry, schemas, and validators relative to the loaded
`harness-orchestrator/SKILL.md`; it does not require a project-root `skills/` copy.
