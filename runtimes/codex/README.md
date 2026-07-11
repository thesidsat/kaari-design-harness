# Codex runtime

1. Put `AGENTS.md` at the project root or have Codex read it.
2. Make the five canonical `skills/*` directories available as project or user skills.
3. Copy `runtimes/codex/agents/product-maker.toml` and `product-critic.toml` into the
   project's `.codex/agents/` directory. They are adapters for the same two canonical roles,
   not extra agents.
4. Start with `product-maker` and the `kaari` skill. At a critic checkpoint, ask Codex
   to spawn a fresh project custom agent named `product-critic`, point it to the actual work,
   and wait for its independent result.
5. Record the returned child task ID, what it inspected, its findings, and its result in
   `REVIEW.md`. The app and IDE expose the child task; `/agent` inspects or switches agents
   in the CLI but does not launch one.

`AGENTS.md` contains durable invariants. Skills contain task-specific workflow and
references. Agent files contain only role and authority. There is no lifecycle or visual-
quality script: the maker follows all 19 steps, and a distinct critic judges the actual
evidence and rendered product. See `skills/kaari/references/critic-launch.md`.
