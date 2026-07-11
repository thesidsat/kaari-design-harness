# Two-role collaboration

Kaari does not generate a cast of specialist personas. It uses two stable identities and
loads specialist procedure through the skill for the current step.

## Product maker

The maker owns questions, research collection, synthesis options, UX/design production,
production handoff, deliverable creation, verification, and publishing/deployment planning. It retains
continuity across phases. Under explicit autonomous authority it may make bounded
non-production direction and environment selections, but cannot self-review design
readiness, accept serious risk, or release.

## Product critic

The critic is a distinct identity that does not fix maker-owned work. It challenges the
research before step 5, adversarially gates design readiness at step 11 in autonomous mode,
owns assumption challenge at step 7, accessibility at step 14, full evaluation at step 18,
and terminal evidence at step 19. It reports
findings; the maker corrects them; the critic rechecks.

## Decision authority

Human-gated mode uses named human owners. Explicit autonomous mode delegates only bounded
low/medium-risk non-production selection: maker at steps 5/16, critic at step 11, and a
fixed `non_production_only` terminal policy at step 19. Serious risk and production release
remain human. Authority is workflow state, not a simulated third agent.

## Runtime mapping

- Codex: use its available delegation mechanism with `agents/product-maker.md` and
  `agents/product-critic.md`.
- Claude Code: mirror those files under `.claude/agents/`.
- Other runtimes: map the same two identities and preserve separation.

Skills may call tools or use temporary subagents internally for parallel research, but
those workers are execution details. They do not become new public roles, decision owners,
or lifecycle stages.
