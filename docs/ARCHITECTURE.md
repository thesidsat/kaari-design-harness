# Substance-first architecture

Kaari separates who acts from how work is done. Agent files define role and authority;
skills define reusable methods; `KAARI-RUN.yaml` is a plain progress and decision record.

```text
                    decision authority
          named human or delegated non-production
                              |
                              v
initial request -> product-maker -> evidence + actual deliverables
                         |                    |
                         | loads current      | independently inspected
                         v                    v
                  five skills <------ product-critic
                         |
                         v
                 19-step progress record
```

## Public surfaces

| Surface | Owns | Does not own |
|---|---|---|
| `product-maker` | questions, research, product/design reasoning, production, verification | self-review, serious-risk waiver, release |
| `product-critic` | independent challenge, design/accessibility and deliverable evaluation, terminal evidence | fixes, silent changes, production release |
| `kaari` | ordered flow, intake/context, assumptions, modes, and orchestration | specialist methods or product direction |
| `product-research` | steps 3–5 and six research tracks | UX or implementation before direction |
| `product-design` | steps 6–14, including wireframes and interface system | stack choice or code |
| `product-build` | steps 15–17, including deliverable production and verification | direction choice or publishing/deployment execution |
| `product-review` | steps 18–19 | implementation or autonomous production release |

There are no stage-specific agents, skills, gate files, quality linters, or sync machinery.
Provider copies expose the same agents and skills; they are not part of the product-design
flow.

## Why five skills

- `kaari` keeps intake, state, assumptions, and authority coherent.
- `product-research` keeps source work and synthesis together.
- `product-design` keeps UX, interaction, IA, visual language, components, states, and
  accessibility in one reasoning chain.
- `product-build` aligns engineering contracts, environment choice, code, verification,
  and operations.
- `product-review` keeps terminal evaluation independent from production.

More surfaces create handoffs without better understanding. Detailed methods stay in
references and load only for the current step.

## State and evidence

`skills/kaari/references/flow.yaml` is the canonical list of the 19 step IDs, order, role,
skill, evidence surface, and decision checkpoint.

`KAARI-RUN.yaml` records all 19 steps with `pending`, `in_progress`, `blocked`, or `complete`
status. Work advances as one complete prefix, one current step, and remaining pending steps.
It also records maker and critic runtime identities, review outcomes, open serious findings,
mode decisions, and production/release boundaries.

This is an operating record, not proof of product quality. No shell gate, regular expression,
keyword, file pattern, hash, image inspection, or numeric score can establish that the
research is sound or the design is good.

The persistent evidence stays small:

| Surface | Purpose |
|---|---|
| `KAARI-RUN.yaml` | progress, roles, reviews, findings, and decisions |
| `PRODUCT.md` | living product, design, production, technical, and operations record |
| `RESEARCH.md` + `SOURCES.yaml` | questions, sources, observations, synthesis, and directions |
| `REVIEW.md` | independent findings, outcomes, rechecks, and terminal evidence |
| product artifacts and code | final static assets or running behavior and rerunnable verification |

Evidence is reviewable when another person can inspect the claim, source, decision,
artifact, behavior, or check without reconstructing chat. A prescribed format is not a
substitute for substance.

## Independent quality judgment

Every critic-owned step or checkpoint uses a fresh runtime task/thread with an ID distinct
from the maker. The critic inspects actual evidence and records findings without editing
maker work.

For design readiness and final deliverable evaluation, the critic applies the six yes/no
questions in `agents/product-critic.md` to the actual work. Any “no” means
`changes_required`. The maker revises and a fresh critic rechecks. This direct inspection
loop—not paperwork—is Kaari's quality gate.

Relevant visual benchmarks and direct product observation remain mandatory. The
`awesome-design-md` collection is an optional discovery library; agents choose only useful
references and never treat one publisher as independent triangulation.

## Authority and modes

`human_gated` is the default. `autonomous` requires explicit external authorization and is
limited to reversible low/medium-risk non-production work. Both modes use the same 19 steps
and evidence.

Mode-aware decisions occur at direction (5), design readiness (11), environment (16), and
terminal disposition (19). Human-gated design readiness follows independent critic review.
Autonomous design readiness requires an independent critic pass; any requested changes get
a maker revision and a different critic task recheck. Autonomous step 19 can record only
`non_production_only`.

Mode switches apply from the first incomplete step and preserve earlier authority. A named
human must ratify relevant autonomous decisions before production use. Autonomous mode
cannot accept serious risk.

## Production and release boundary

Step 16 contains two ordered parts:

```text
16a decide environment -> 16b produce and verify -> 17 plan publishing/deployment
```

Final production cannot begin before the environment decision. Existing work starts from
the applicable brand, source-file, design-system, or repository evidence; greenfield work
compares viable production environments against the handoff. Step 16 completes only when
every static or interactive deliverable is directly inspectable in its intended context,
relevant behavior and accessibility are verified, and no critical/major defect remains.

Step 17 plans publishing, handoff, or deployment. Step 18 independently inspects all actual
deliverables and operates interactive work. Step 19 records the mode-specific disposition.
Production publishing and deployment remain external actions.

## Runtime mapping

Canonical agents and skills live in `agents/` and `skills/`. Provider-specific copies and
adapters make them available to Codex, Claude Code, or another runtime. Provider tool names
differ, but every critic checkpoint must expose a fresh child task/thread ID and the same
role, authority, evidence, and correction boundaries apply.
