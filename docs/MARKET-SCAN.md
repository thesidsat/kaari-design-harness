# Open-Source Market Scan

This is a directional scan, not a claim that the list is exhaustive. Reviewed 2026-07-09.

## Adjacent open-source projects

| Project | Strong at | What it does not appear to make its core product |
|---|---|---|
| [OpenAI Agents SDK](https://github.com/openai/openai-agents-python) | agents, tools, handoffs, guardrails, sessions, human approval, tracing | adaptive product discovery and a portable product-creation artifact system |
| [LangGraph](https://github.com/langchain-ai/langgraph) | stateful graphs, persistence, interrupts, resume, fault tolerance | founder-facing product/domain discovery and anti-generic product quality |
| [OpenHands](https://github.com/All-Hands-AI/OpenHands) | open-source software-development agent and SDK | domain-agnostic product formation across non-coding work |
| [OpenAI Swarm](https://github.com/openai/swarm) | lightweight educational multi-agent orchestration | production governance, durable artifact lineage, and evaluation operating model |
| [CrewAI](https://github.com/crewAIInc/crewAI) | role/task/crew-style agent workflows | a universal first-exchange discovery contract and cross-runtime artifact standard |
| [Microsoft AutoGen](https://github.com/microsoft/autogen) | multi-agent conversations and tool-enabled applications | product-creation governance, domain discovery, and a portable source-of-truth layer |
| [OpenHands Extensions](https://github.com/All-Hands-AI/openhands-extensions) | installable skills and plugins for an agent ecosystem | a neutral contract for skill trust, provenance, evaluation, and approval |

There are also newer open-source harness and visual-orchestration projects. This is
good validation that the problem is active; it also means a generic "multi-agent
framework" would be difficult to distinguish.

## The opportunity

The differentiator should be **product-creation control plane**, not another agent
runner:

1. adaptive first-exchange discovery;
2. domain-agnostic core with optional domain overlays;
3. two stable roles with phase skills loaded from needs and risk;
4. a durable source of truth from conversation to release;
5. conversational approvals that become decision artifacts;
6. anti-generic and domain-fit evaluations;
7. cross-runtime adapters for Codex, Claude Code, Cursor, SDKs, and local models;
8. skill and agent supply-chain trust, permissions, and version compatibility;
9. cost, latency, retry, and stop-condition budgets.

## Real gaps to validate with users

- Teams still re-explain product context every session or tool.
- Agent outputs look plausible but do not preserve decisions across handoffs.
- It is hard to know whether a failure came from missing context, a bad prompt, a weak
  tool, a reviewer disagreement, or an incorrect domain assumption.
- Many systems can pause for approval, but the approval is not a durable, searchable
  product decision with rationale and downstream impact.
- Skills and plugins are becoming a supply-chain problem: users need provenance,
  permissions, compatibility, review status, and revocation.
- Teams need a simple way to compare quality across models and runtimes without
  rewriting the whole workflow.

## Positioning test

If the product can be described as "a better way to run multiple agents," it is too
generic. A stronger description is:

> Give a product creator one guided conversation that turns an idea into a domain-aware,
> reviewable source of truth, then research, design, build, and independently evaluate it
> through one non-skippable workflow.
