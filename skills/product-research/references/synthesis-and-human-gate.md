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

Link claims and decisions by stable IDs. Do not use citation quantity as confidence.

## Required synthesis

Include:

- executive decision summary and research scope;
- status of each research question and all six tracks;
- user needs and affected non-user considerations;
- sector constraints, primary-authority findings, and steward questions;
- direct, indirect, substitute, and analogous approach comparison;
- complete-flow patterns, failure/recovery/support evidence, and inaccessible segments;
- agreements, contradictions, negative evidence, stale sources, and confidence limits;
- two or three materially different product/flow approaches when a choice exists;
- at least three distinct visual territories with evidence, rationale, rules, risks, and
  anti-patterns;
- open questions, proposed validation, and explicit non-conclusions.

A visual territory is not a product direction. Show their relationship without using
surface polish to resolve a product question.

## Decision readiness

Set readiness to `ready_for_decision` only when pivotal claims are appropriately
triangulated, current primary authority and qualified review cover high-impact claims,
all tracks have valid dispositions, and options expose meaningful trade-offs.

Set it to `blocked` when a critical question remains unsupported, evidence is too stale
or inapplicable, a required track is `not_run`, a pivotal contradiction is unresolved,
or qualified review is missing. State the smallest action needed to unblock it.

Before resolving the checkpoint, `product-critic` independently checks the source/claim chain,
track dispositions, pivotal triangulation, negative evidence, full-flow observation, and
whether the three visual territories are genuinely distinct. It also checks the mandatory
interface-system track and six concrete core-pattern benchmarks. Record that checkpoint in
`REVIEW.md`; the maker resolves findings and cannot self-pass it.

## Mode-specific decision

In `human_gated`, ask the named decision owner to record:

- decision: `approved`, `changes_requested`, or `hold`;
- selected or rejected scope and option IDs;
- rationale and decisive evidence;
- accepted uncertainty, why it is safe and reversible, owner, and expiry/validation date;
- conditions and next permitted lifecycle step;
- name, role, and timestamp.

In `autonomous`, the maker may record `selected_for_run` or
`selected_for_run_with_uncertainty` only under explicit non-production authorization and
after the critic pass. Record the same scope, option IDs, evidence, uncertainty, and
timestamp; authority is `delegated_autonomy`, never human approval.

Either decision is scoped. It does not approve later UX, design readiness, technical,
implementation, or release decisions.
