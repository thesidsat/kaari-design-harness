# Substance-first architecture

Kaari separates **who acts** from **how work is done**. Agent files define identity and
authority; skills define reusable workflows and references; one small state file records
where the work actually is.

```text
                      decision authority
          human-gated or delegated non-production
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
| `product-maker` | questions, research, product/design reasoning, autonomous direction/environment selection, implementation, verification | self-review, serious-risk waiver, release |
| `product-critic` | separately launched research challenge, autonomous design-readiness gate, accessibility, running-product evaluation, terminal evidence | implementation, silent fixes, production release |
| `kaari` | ordered flow, intake/context, assumption policy, gates, validator | specialist methods or product direction |
| `product-research` | steps 3–5, six tracks, browser/reference suite | UX or implementation before direction decision |
| `product-design` | steps 6–14, wireframes, interface system/specimen | stack choice or code |
| `product-build` | steps 15–17, including step 16b implementation | direction choice or deployment execution |
| `product-review` | steps 18–19 | implementation or autonomous production release |

External design projects do not add surfaces. The complete pinned Awesome DESIGN.md locator
manifest enters `product-research`; Hallmark's study/anti-slop vocabulary and Taste Skill's
evidence-derived direction/drift mechanics enter `product-design` and `product-review`.
Kaari deliberately excludes their theme catalogs, framework defaults, fixed aesthetic
presets, and self-review shortcuts. See `docs/THIRD-PARTY-DESIGN-REFERENCES.md`.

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
skill, evidence file, decision checkpoint, and transition. It preserves all 19 steps.

`KAARI-RUN.yaml` contains all 19 step records. Statuses are:

- `pending` — not started;
- `in_progress` — the first incomplete step being worked;
- `blocked` — the same step waiting on evidence or a decision;
- `complete` — substantive evidence exists and the step's exit condition is met.

The state must be a contiguous prefix of complete steps, followed by exactly one active
step, followed by pending steps. Every completed step also names the resolved maker or
critic identity and has a matching completed marker in its exact evidence section.
`check-flow.sh` rejects untouched templates, wrong-role completion, invalid authority,
missing six-track research, fabricated critic receipts, prose-only territories, generic
paper-only design evidence, incomplete 74-source inventory, shallow or unhashed design
references, missing design DNA, generic structural fingerprints, sub-threshold visual
quality, wrong-dimension/pixel-identical/forged PNG evidence, unarchived revision claims,
uncomputed critic packages, early code, and
environment-only “implementation.”

The persistent evidence is deliberately small:

| File | Purpose |
|---|---|
| `KAARI-RUN.yaml` | machine-readable progress, runtime parent identity, and decision owners |
| `PRODUCT.md` | living product, UX, design, engineering, build, and operations record |
| `RESEARCH.md` + `SOURCES.yaml` | research plan, claim/source register, observations, synthesis, territories |
| `REVIEW.md` | critic runtime receipts, assumption, accessibility, integration, and release review |
| `design/` | rendered territories, wireframes, interface system, representative screens, captures |
| `research/` | locally hashable fetch receipts and supporting research evidence |
| product code | working experience and rerunnable verification |

One stage does not require one file. Evidence is reviewable when another person can inspect
the claim, source, decision, implementation, or test without reconstructing chat.

## Authority, modes, and switching

`human_gated` is the default. `autonomous` requires explicit external authorization and is
limited to low/medium-risk reversible non-production work. Both modes use one flow and the
same evidence. The four mode-aware checkpoints are direction (5), design readiness (11),
technical environment (16a), and terminal disposition (19).

At step 11, human-gated mode approves the exact wide wireframe, narrow wireframe,
their source-digest-bound raster captures, interface-system specification, rendered specimen
and capture, representative wide/narrow product screen, and source set. Autonomous mode
instead requires a first fresh critic to issue changes, maker revision, and a second fresh
critic task to rerender, run the generic relabel, cover core patterns, and score all eight
visual-quality dimensions at 4/5 or better. At step 19 autonomous
mode can record only `non_production_only`.

Capture evidence is portable PNG, decoded by the bundled Node 18+ checker. Claimed
dimensions, pixel content, nonblank visibility, and IEND-at-EOF are validated. The specimen
and representative screen each use separate wide/narrow captures. The first autonomous
design pass is archived with substantive source checks, decoded captures, viewports, and
source/render metadata—not hashes alone—and must finish before a fresh recheck begins. All
critic checkpoints bind validator-computed package digests, exact nonempty result fields,
agent-bound transcript references, and locally imported result anchors. Runtime-child authenticity still comes from
the provider's inspectable thread or hooks, not from a self-asserted Markdown label.

Switches are prospective from the first incomplete step. A transition increments the mode
revision and preserves previous decision authority. Human production release must ratify
every earlier autonomous direction, design-readiness, and technical decision it uses.

Autonomous mode cannot accept serious risk. Regulated/high-impact domain truth,
destructive or permission changes, shared contracts, and risk waivers remain human-gated.

## Implementation inside the 19-step flow

The supplied reasoning flow moves from implementation environment (16) to deployment
planning (17) without naming execution. Kaari does not pretend a build occurred. Step 16
therefore has two mandatory internal checkpoints:

```text
16a compare environment → mode-specific decision → 16b build + verify → 17 plan deploy
```

This preserves the exact top-level numbering while making working code and verification
evidence prerequisites for deployment planning.

For a clean run, `work_root_mode: isolated` reserves a single `implementation_path` and
rejects product files before step 16 or before the technical decision. Existing repositories
use `work_root_mode: existing_repository`, record an exact Git commit baseline at step 2,
and carry the implementation diff into step-16 verification. Validation rejects scoped
implementation changes before step 16 and requires the recorded changed paths to equal the
actual diff afterward. Host permissions or VCS hooks can additionally prevent writes
between validator runs.

## Runtime mapping

Canonical files live in `agents/` and `skills/`. The sync helper mirrors them under
`.claude/` for Claude Code; the critic selects Opus and explicit `@agent-product-critic`
invocation guarantees the separate subagent. Codex uses the two project custom-agent TOML
adapters under `runtimes/codex/agents/` and direct delegation. Both runtimes expose a child
agent/thread ID that is recorded with the locked input digest in `REVIEW.md`. Provider tool
names may differ; the two roles, evidence, authority boundaries, flow state, and acceptance
criteria do not.
