# Claude Code Runtime

## Use in an existing project

1. Copy `AGENTS.md` into the project root.
2. Copy `skills/*` into `.claude/skills/`.
3. Copy `agents/*` into `.claude/agents/`.
4. Start with the `harness-orchestrator` agent or ask Claude Code to follow the
   `harness-orchestrator` skill.

The repository includes `.claude/skills/` and `.claude/agents/` mirrors for immediate
local use. `skills/` and `agents/` remain canonical so the package can also be consumed
by Codex and other Markdown-based runtimes.

`scripts/sync-runtimes.sh` tracks Kaari-owned names in
`.claude/.kaari-managed-names`. It refuses unowned name collisions and merges updates
without deleting unrelated agents, skills, or files. `scripts/check-package.sh` verifies
all managed mirror files while ignoring unrelated project additions.
