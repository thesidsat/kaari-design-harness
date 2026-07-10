# Two-role collaboration

Kaari does not generate a cast of specialist personas. It uses two stable identities and
loads specialist procedure through the skill for the current step.

## Product maker

The maker owns questions, research collection, synthesis options, UX/design production,
engineering handoff, implementation, verification, and deployment planning. It retains
continuity across phases but cannot approve its own product direction, stack, findings,
or release.

## Product critic

The critic is a distinct identity with no implementation contribution. It challenges the
research before step 5, owns assumption challenge at step 7, accessibility review at step
14, full product evaluation at step 18, and release evidence at step 19. It reports
findings; the maker corrects them; the critic rechecks.

## Human owners

Humans choose product direction, production implementation environment, serious risk
acceptance, and release. They are authorities in the workflow, not simulated agents.

## Runtime mapping

- Codex: use its available delegation mechanism with `agents/product-maker.md` and
  `agents/product-critic.md`.
- Claude Code: mirror those files under `.claude/agents/`.
- Other runtimes: map the same two identities and preserve separation.

Skills may call tools or use temporary subagents internally for parallel research, but
those workers are execution details. They do not become new public roles, decision owners,
or lifecycle stages.
