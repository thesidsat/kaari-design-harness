# Codex runtime

1. Put `AGENTS.md` at the project root or have Codex read it.
2. Make the five canonical `skills/*` directories available as project or user skills.
3. Copy `runtimes/codex/agents/product-maker.toml` and `product-critic.toml` into the
   project's `.codex/agents/` directory. They are adapters for the same two canonical roles,
   not extra agents.
4. Start with `product-maker` and the `kaari` skill. At a critic checkpoint, ask Codex
   directly to spawn a fresh project custom agent named `product-critic`, provide the
   locked package digest and paths, and wait for it.
5. Record the returned child agent/thread ID, parent task/session ID, model, timestamps,
   validator-computed package digest, local imported-result anchor, and runtime verification
   in `REVIEW.md`. The app and IDE expose
   the child thread; `/agent` inspects or switches threads in the CLI but does not launch one.

`AGENTS.md` contains durable invariants. Skills contain task-specific workflow and
references. Agent files contain only role and authority. The canonical flow and validator
resolve relative to the loaded `kaari/SKILL.md`, so the package works when installed
globally or retained in a repository.

Codex `SubagentStart` and `SubagentStop` hooks can harden receipts with `session_id`,
`turn_id`, unique `agent_id`, `agent_type`, active model, and transcript path. Kaari keeps
hooks outside the public architecture: use existing runtime policy when available, and
leave the gate blocked when no distinct child ID can be captured. See
`skills/kaari/references/critic-launch.md`.
