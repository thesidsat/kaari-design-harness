# Step 18 — Independent review and evaluation

Evaluate claims by observation. Read `PRODUCT.md`, `RESEARCH.md`, `KAARI-RUN.yaml`, the
implementation, test output, and the approved source/design references.

## Trace audit

Check problem → users → research questions → sources → synthesis → mode-selected direction
→ wireframes/interface system → UX/design decisions → engineering contracts → code → tests
→ deployment plan.
Flag missing links, contradictions, stale evidence, and implementation that drifted from
the selected direction.

## Experience audit

Walk complete primary and alternate journeys in the running product. Inspect permissions,
loading, empty, error, offline/timeout, destructive, success, recovery, support, and human
handoff behavior. Test realistic content lengths and data, not only ideal fixtures.

Judge visual quality against the approved territory: hierarchy, typography, rhythm,
density, color, imagery, motion, originality, and product/domain fit. Compare screenshots
across agreed desktop/mobile widths and zoom. “Looks polished” is not evidence.

Compare the running product to the exact wide/narrow wireframes, interface-system
specification, and rendered specimen approved or passed at step 11. Re-run the generic
relabel test and inspect CTA/trust, forms/errors/disclosure, mobile IA, meaningful states,
and token fidelity. Material divergence reopens design readiness rather than being excused
as implementation polish.

## Engineering and risk audit

Rerun build, static checks, tests, and smoke paths. Review state correctness, data and
permission boundaries, privacy/security implications, performance, observability,
migrations, rollout, and rollback. Repeat keyboard, focus, screen-reader/manual a11y,
contrast, reflow, reduced-motion, and touch checks where applicable.

## Findings and correction loop

For every finding record severity (`critical`, `major`, `minor`, `observation`), evidence,
affected user/state, correction, owner, and a rerunnable acceptance check. Critical and
major findings block step 18 unless corrected or, in human-gated mode only, a named human
is allowed to accept that exact risk. Autonomous mode must resolve or descope it. The critic
verifies corrections; the maker does not close its own finding.

The evaluation record must bind the exact running entry artifact, rerun commands and results,
required behavior/state IDs, both approved viewports, responsive and accessibility outcomes,
finding IDs, and correction recheck evidence. A generic sentence that the flow passed is not
evaluation evidence.
