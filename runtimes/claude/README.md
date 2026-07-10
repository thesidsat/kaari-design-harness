# Claude Code runtime

1. Copy `AGENTS.md` into the project root (or adapt its durable rules into `CLAUDE.md`).
2. Run `sh scripts/sync-runtimes.sh` to mirror the five skills and two agents.
3. Start with `product-maker` and the `kaari` skill.
4. Delegate steps 7, 14, 18, and 19—and autonomous step-11 design readiness—to the
   distinct `product-critic` agent.

Canonical files remain under `skills/` and `agents/`. The `.claude/` mirror is generated
for discovery. The sync script refuses unowned collisions, preserves unrelated files, and
removes only paths previously recorded as Kaari-managed.
