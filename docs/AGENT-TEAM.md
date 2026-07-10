# Dynamic Agent Team Generation

## Principle

The harness generates a team for the work, not a permanent cast of personas. Agents are
capabilities with a contract, not fictional employees.

## Team recipe

For every requested task, determine:

1. stages required;
2. artifact owner for each stage;
3. missing expertise;
4. risk and blast radius;
5. independent reviewers needed;
6. human approvals required;
7. stop conditions, budget, and maximum retries.

The output is a team plan with agent IDs, inputs, outputs, tools, permissions, and
handoff rules. The plan itself is an artifact and can be approved in conversation.

## Example capability set

```text
discovery       → context record and intake brief
research        → needs, evidence, and unknowns
domain-analysis → vocabulary, rules, workflows, and risk questions
experience      → options, flows, and information architecture
systems         → reuse, boundaries, and component contracts
implementation  → architecture, code, stories, and tests
review          → code, accessibility, security, and quality findings
evaluation      → regression, task, domain, and anti-generic checks
release         → rollout, rollback, documentation, and readiness
```

Do not invoke all capabilities for every task. The team generator must state why each
capability is included and what evidence allows it to stop.

## Cross-runtime adapter contract

Each runtime maps the same team plan to its native surface:

- `AGENTS.md`, `skills/`, and `agents/` for Codex and compatible coding agents;
- `.claude/agents/` and `.claude/skills/` for Claude Code;
- project instructions and rules for Claude Code, Cursor, and similar tools;
- API-defined agents, tools, sessions, and handoffs for SDK runtimes;
- a provider-neutral file protocol for custom or local models.

The artifact envelope, approval record, and trace format remain runtime-independent.
