# Substance-first architecture

Kaari separates **who acts** from **how work is done**. Agent files define identity and
authority; skills define reusable workflows and references; one small state file records
where the work actually is.

```text
                         named humans
                 direction · technical · release
                              │
                              ▼
initial prompt ──▶ product-maker ──▶ product/code evidence
                         │                    │
                         │ loads current      │ independently inspected
                         ▼                    ▼
                  five phase skills ◀── product-critic
                         │                    │
                         └──── KAARI-RUN ─────┘
                              19 ordered steps
```

## Public surfaces

| Surface | Responsibility | Must not own |
|---|---|---|
| `product-maker` | questions, research, product/design reasoning, engineering, implementation, verification | self-review, product/technical/release approval |
| `product-critic` | research challenge, assumption review, accessibility, running-product evaluation, release evidence | implementation, silent fixes, release approval |
| `kaari` | ordered flow, intake/context, assumption policy, gates, validator | specialist methods or product direction |
| `product-research` | steps 3–5 and browser/reference suite | UX or implementation before direction approval |
| `product-design` | steps 6–14 | stack choice or code |
| `product-build` | steps 15–17, including step 16b implementation | direction choice or deployment execution |
| `product-review` | steps 18–19 | implementation or human release decision |

This follows the common runtime boundary: reusable workflows and supporting references
belong in skills, while agents are isolated workers with role/tool boundaries. Codex
documents skills as `SKILL.md` plus optional `references/`, `scripts/`, and `assets/` loaded
progressively; Claude Code similarly distinguishes reusable skill content from subagents'
isolated execution contexts. See the current
[Codex customization guide](https://learn.chatgpt.com/docs/customization/overview#skills)
and [Claude Code extension guide](https://code.claude.com/docs/en/features-overview).

## Why five skills

The former architecture equated stage, artifact, agent, and skill. That produced many
handoffs without improving evidence. The replacement groups steps by the context that must
stay coherent:

- intake/context remains with orchestration because it decides what research is needed;
- research stays separate because browsing, source discipline, and synthesis are a deep
  method with their own references;
- design keeps UX, interaction, IA, visual language, components, states, and accessibility
  traceable as one reasoning chain;
- build keeps technical contracts, stack choice, code, tests, and operations aligned;
- review stays independent from production and implementation.

Four skills would mix either research or independent review into an overly broad prompt.
More than five recreates the specialist swarm. Detailed procedures remain in referenced
Markdown and load only for the current step.

## Canonical state and evidence

`skills/kaari/references/flow.yaml` is the only source of step IDs, order, role, phase
skill, evidence file, human gate, and transition. It preserves all 19 product-design steps.

`KAARI-RUN.yaml` contains all 19 step records. Statuses are:

- `pending` — not started;
- `in_progress` — the first incomplete step being worked;
- `blocked` — the same step waiting on evidence or a decision;
- `complete` — substantive evidence exists and the step's exit condition is met.

The state must be a contiguous prefix of complete steps, followed by exactly one active
step, followed by pending steps. Every completed step also names the resolved maker or
critic identity and has a matching completed marker in its exact evidence section.
`check-flow.sh` rejects untouched templates, wrong-role completion, self-approved human
gates, missing research/critic evidence, and environment-only “implementation.”

The persistent evidence is deliberately small:

| File | Purpose |
|---|---|
| `KAARI-RUN.yaml` | machine-readable progress and decision owners |
| `PRODUCT.md` | living product, UX, design, engineering, build, and operations record |
| `RESEARCH.md` + `SOURCES.yaml` | research plan, claim/source register, observations, synthesis, territories |
| `REVIEW.md` | independent assumption, accessibility, integration, and release review |
| product code | working experience and rerunnable verification |

One stage does not require one file. Evidence is reviewable when another person can inspect
the claim, source, decision, implementation, or test without reconstructing chat.

## Authority and gates

Kaari uses three fixed human gates:

1. Step 5: product/design direction, scope, success measure, accepted uncertainty.
2. Step 16a: production implementation environment before workspace changes.
3. Step 19: release decision.

Risk-triggered gates cover regulated/high-impact domain truth, destructive or permission
changes, shared contracts, and serious risk waivers. Other steps receive independent
critique but not ceremonial approval records.

Each fixed decision points into the living artifact where owner, scope, rationale, and
timestamp are recorded. Human owners must differ from maker and critic identities. Risk
acceptance uses step-scoped references rather than one reusable global approval.

## Implementation inside the 19-step flow

The supplied reasoning flow moves from implementation environment (16) to deployment
planning (17) without naming execution. Kaari does not pretend a build occurred. Step 16
therefore has two mandatory internal checkpoints:

```text
16a compare environment → named technical approval → 16b build + verify → 17 plan deploy
```

This preserves the exact top-level numbering while making working code and verification
evidence prerequisites for deployment planning.

For a clean run, `work_root_mode: isolated` reserves a single `implementation_path` and
rejects product files before step 16 or before technical approval. Existing repositories
use `work_root_mode: existing_repository`, record a baseline at step 2, and carry the
implementation diff into step-16 verification; filesystem write prevention there belongs
to the host runtime or VCS hook and is required when pre-gate mutation must be mechanically
prevented. The portable validator requires baseline and diff evidence but cannot intercept
every editor or tool outside its process.

## Runtime mapping

Canonical files live in `agents/` and `skills/`. The sync helper mirrors them under
`.claude/` for Claude Code. Codex can use the same Markdown content as project or user
skills and can delegate the two roles through its available agent mechanism. Provider
tool names may differ; product evidence, authority boundaries, flow state, and acceptance
criteria do not.
