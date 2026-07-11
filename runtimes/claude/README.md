# Claude Code runtime

1. Copy `AGENTS.md` into the project root (or adapt its durable rules into `CLAUDE.md`).
2. Run `sh scripts/sync-runtimes.sh` to mirror the five skills and two agents.
3. Start with `product-maker` and the `kaari` skill.
4. The mirrored `.claude/agents/product-critic.md` selects `model: opus`. At every
   critic checkpoint, guarantee a fresh subagent with an explicit mention such as:

   ```text
   @agent-product-critic Review step 11 against locked package <sha256> at <paths>.
   ```

5. Record the returned child `agent_id`, parent session ID, configured model, timestamps,
   validator-computed package digest, local imported-result anchor, and runtime verification
   in the `REVIEW.md` receipt table. Claude
   Code `SubagentStart`/`SubagentStop` hooks can supply the IDs and transcript path when an
   organization already uses hooks. Without model telemetry, say "configured: opus" rather
   than claiming the serving model was verified.
6. Delegate the step-5 research critique, steps 7, 14, 18, and 19, plus two separate
   autonomous step-11 passes, to fresh `product-critic` subagents.

Canonical files remain under `skills/` and `agents/`. The `.claude/` mirror is generated
for discovery. The sync script refuses unowned collisions, preserves unrelated files, and
removes only paths previously recorded as Kaari-managed.

Natural-language naming does not guarantee delegation. `claude --agent product-critic`
starts a whole separate critic session and is acceptable only when that separate session
and transcript are recorded. See `skills/kaari/references/critic-launch.md` for the
provider-neutral contract.
