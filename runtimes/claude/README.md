# Claude Code runtime

1. Copy `AGENTS.md` into the project root (or adapt its durable rules into `CLAUDE.md`).
2. Copy the five canonical `skills/` directories and two canonical `agents/` files into the
   project's `.claude/skills/` and `.claude/agents/` directories. The checked-in `.claude/`
   directory shows the expected layout.
3. Start with `product-maker` and the `kaari` skill.
4. The mirrored `.claude/agents/product-critic.md` selects `model: opus`. At every
   critic checkpoint, guarantee a fresh subagent with an explicit mention such as:

   ```text
   @agent-product-critic Open and review the actual step-11 research, wireframes,
   interface-system specimen, representative outputs for every promised channel, and
   interactive wide/narrow renders at <paths>.
   ```

5. Record the returned child `agent_id`, what it inspected, its findings, and its result in
   `REVIEW.md`. Without model telemetry, say "configured: opus" rather than claiming the
   serving model was verified.
6. Delegate the step-5 research critique, steps 7, 14, 18, and 19, plus autonomous step 11,
   to fresh `product-critic` subagents. Use another fresh critic only when rechecking a
   requested correction.

Canonical files remain under `skills/` and `agents/`; `.claude/` is only a discovery copy.
There is no lifecycle or design-quality shell harness. Copy updates deliberately and review
the diff like any other instruction change.

Natural-language naming does not guarantee delegation. `claude --agent product-critic`
starts a whole separate critic session and is acceptable only when that separate session
and transcript are recorded. See `skills/kaari/references/critic-launch.md` for the
provider-neutral contract.
