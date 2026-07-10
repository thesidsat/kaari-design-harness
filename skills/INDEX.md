# Skill Index

This is a reusable Markdown skill library, not a Python package. The `skills/` directory
is canonical for Codex, Claude Code, and other runtimes that can follow `SKILL.md` files.

## End-to-end reasoning flow

| Stage | Agent | Skill(s) | Required artifact |
|---|---|---|---|
| Feature intent | `feature-discovery` | `harness-discovery`, `product-discovery` | `artifacts/feature-intent.md` |
| Context memory | `harness-orchestrator` | `harness-discovery` | `context/context-record.yaml` |
| UX model | `ux-modeler` | `harness-workflow`, `ux-flows-and-ia` | `artifacts/ux-model.md` |
| Assumption challenge | `assumption-challenger` | `harness-product-strategy` | `reviews/assumption-challenge.md` |
| Interaction model | `interaction-designer` | `harness-workflow` | `artifacts/interaction-model.md` |
| Information architecture | `information-architect` | `harness-workflow`, `ux-flows-and-ia` | `artifacts/information-architecture.md` |
| Annotated wireframe | `ux-modeler`, `technical-architect` | `harness-workflow` | project-specific `artifacts/technical-constraints-wireframe.svg` |
| Design language | `design-language-steward` | `harness-design-system`, `design-system-mapping` | `artifacts/design-language.md` |
| Component reasoning | `component-reasoner` | `component-architecture` | `artifacts/component-reasoning.md` |
| States | `ux-modeler` | `testing` | `artifacts/state-matrix.md` |
| Accessibility | `accessibility-reviewer` | `accessibility-review` | `reviews/accessibility-review.md` |
| Technical handoff | `technical-architect` | `harness-technical-architecture`, `frontend-implementation` | `artifacts/technical-handoff.md` |
| Framework/language | `implementation-environment-planner` | `harness-implementation-environment` | `artifacts/implementation-environment.md` |
| Deployment | `deployment-planner` | `harness-deployment` | `artifacts/deployment-plan.md` and `evaluations/deployment-readiness.md` |
| Independent review | `evaluator` | `harness-review`, `testing`, `code-review` | `reviews/` and `evaluations/` |
| Release | `release-gatekeeper` | `harness-release`, `release-readiness` | `evaluations/release-readiness.md` |

## Runtime use

- Codex: read `AGENTS.md`, then select from `skills/` and `agents/`.
- Claude Code: use the mirrored `.claude/skills/` and `.claude/agents/` directories.
- Other runtimes: load the same Markdown files through their own skill/agent mechanism.

The supplied `design-to-code-pack.zip` provides the initial specialist skills. Keep
these skills atomic because each one produces a different artifact and has a different
review boundary. The wider harness routes them as follows:

| Harness area | Supplied skill | Required output |
|---|---|---|
| Intake | `product-discovery` | brief with facts / assumptions / non-goals |
| Needs | `ux-research` | needs map and evidence gaps |
| Experience | `ux-flows-and-ia` | options, IA, screen/flow plan |
| Visual quality | `design-critique` | severity-ranked visual critique |
| System mapping | `design-system-mapping` | reuse map and token proposal |
| Components | `component-architecture` | inventory, API, state model |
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

The original skill files from the supplied pack are imported alongside the harness skills.
This index remains the stable routing contract; the skills are capabilities loaded by
stage, not a fixed agent swarm.
