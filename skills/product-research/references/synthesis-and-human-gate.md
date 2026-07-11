# Synthesis and Direction Decision

Synthesis turns evidence into a decision surface. It does not turn uncertainty into
confidence through polished prose.

## Build the chain

For every decision-relevant conclusion, show:

`source → claim → interpretation → implication → option → decision`

Keep these layers explicit:

- **Fact/observation** — bounded by what a source directly supports.
- **Interpretation** — the researcher's reasoned reading of facts.
- **Implication** — what may change for this product and context.
- **Recommendation** — a proposed response with trade-offs.
- **Unknown** — what evidence does not establish.

Connect claims to decisions with clear links or labels. Stable IDs are optional when they
genuinely improve a complex record. Do not use citation quantity as confidence.

## Required synthesis

Include:

- executive decision summary and research scope;
- status of each research question and all six tracks;
- user needs and affected non-user considerations;
- sector constraints, primary-authority findings, and steward questions;
- direct, indirect, substitute, and analogous approach comparison;
- complete-flow patterns, failure/recovery/support evidence, and inaccessible segments;
- agreements, contradictions, negative evidence, stale sources, and confidence limits;
- materially different product/flow approaches when a choice exists;
- three materially different rendered visual territories for the same representative
  surface, with evidence, rationale, rules, risks, and anti-patterns;
- open questions, proposed follow-up, and explicit non-conclusions.

A visual territory is not a product direction. Show their relationship without using
surface polish to resolve a product question.

## Decision readiness

Set readiness to `ready_for_decision` only when pivotal claims are appropriately
triangulated, current primary authority and qualified review cover high-impact claims,
all six tracks have credible evidence and visible limits, and options expose meaningful
trade-offs.

Set it to `blocked` when a critical question remains unsupported, evidence is too stale
or inapplicable, a required track is `not_run`, a pivotal contradiction is unresolved,
or qualified review is missing. State the smallest action needed to unblock it.

Before resolving the checkpoint, launch a fresh `product-critic` to inspect the actual
sources, observations, synthesis, and rendered territory boards. The critic judges the
source/claim chain, six-track coverage, pivotal triangulation, negative evidence, complete
flows, product-relevant interface benchmarks, and whether the territories are genuinely
strong, distinct, and appropriate. Record the review in `REVIEW.md`; the maker resolves
substantive findings and cannot self-pass it. A self-reported score, checklist, filename,
or textual claim that a territory is distinct is not evidence of quality.

## Mode-specific decision

In `human_gated`, ask the named decision owner to record:

- decision: `approved`, `changes_requested`, or `hold`;
- selected and rejected scope or options;
- rationale and decisive evidence;
- accepted uncertainty, why it is safe and reversible, owner, and review date;
- conditions and next permitted lifecycle step; and
- name and role.

In `autonomous`, the maker may record `selected_for_run` or
`selected_for_run_with_uncertainty` only under explicit non-production authorization and
after the critic pass. Record the same scope, options, evidence, and uncertainty;
authority is `delegated_autonomy`, never human approval.

Either decision is scoped. It does not approve later UX, design readiness, technical,
implementation, or release decisions.
