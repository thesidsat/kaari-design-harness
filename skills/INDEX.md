# Skill Index

This is a reusable Markdown skill library, not a Python package. The `skills/` directory
is canonical for Codex, Claude Code, and other runtimes that can follow `SKILL.md` files.

## Authoritative lifecycle

This index is a capability-discovery aid, not a routing contract. The only authoritative
stage order, required outputs, reviewer policies, gate policies, and transitions are in
`skills/harness-orchestrator/references/lifecycle.yaml`. The interpretation and human-gate
rules are in `skills/harness-orchestrator/references/control-plane.md`.

The registry resolves one primary agent and skill for every stage by exact frontmatter
name. The orchestrator may add supporting capabilities from this library when context
requires them. Individual skill instructions define how to do work; they do not define
the next stage.

## Runtime use

- Codex: read `AGENTS.md`, then select from `skills/` and `agents/`.
- Claude Code: use the mirrored `.claude/skills/` and `.claude/agents/` directories.
- Other runtimes: load the same Markdown files through their own skill/agent mechanism.

The initial design-to-code specialist skills are included in this repository. Keep these
skills atomic because each one produces a different artifact and has a different review
boundary. The table below describes capabilities only; it does not define lifecycle order.

| Harness area | Supplied skill | Required output |
|---|---|---|
| Intake | `product-discovery` | brief with facts / assumptions / non-goals |
| Needs | `ux-research` | needs map and evidence gaps |
| Experience | `ux-flows-and-ia` | options, IA, screen/flow plan |
| Visual quality | `design-critique` | severity-ranked visual critique |
| System mapping | `design-system-mapping` | reuse map and token proposal |
| Components | `component-architecture` | inventory, API, state model |
| Prototype evidence | `harness-prototype-sandbox` | isolated working prototype, manifest, and trace |
| Implementation | `frontend-implementation` | architecture, slices, code, stories |
| Code quality | `code-review` | maintainability and correctness findings |
| Inclusion | `accessibility-review` | severity-ranked a11y findings |
| Testing | `testing` | coverage matrix and behavior tests |
| Documentation | `documentation` | docs delta and migration notes |
| Release | `release-readiness` | readiness report and rollout risk |

The new harness roles that are not in the original pack are:

- `domain-context`: loads and validates a domain pack;
- `domain-steward-review`: checks domain truth, uncertainty, and escalation;
- `orchestration`: advances stages only after artifact gates;
- `evaluation`: runs contract, domain, task, quality, and adversarial checks;
- `provenance`: records inputs, runtime, model, pack, reviews, and decisions.

The original skill files are imported alongside the harness skills. The lifecycle registry
is the stable routing contract; this index describes capabilities that may be loaded for a
stage, not a fixed agent swarm.
