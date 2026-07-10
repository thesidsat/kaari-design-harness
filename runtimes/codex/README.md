# Codex runtime

1. Put `AGENTS.md` at the project root or have Codex read it.
2. Make the five canonical `skills/*` directories available as project or user skills.
3. Keep `agents/product-maker.md` and `agents/product-critic.md` available for delegation.
4. Start with the `kaari` skill and a run copied from its assets.

`AGENTS.md` contains durable invariants. Skills contain task-specific workflow and
references. Agent files contain only role and authority. The canonical flow and validator
resolve relative to the loaded `kaari/SKILL.md`, so the package works when installed
globally or retained in a repository.
