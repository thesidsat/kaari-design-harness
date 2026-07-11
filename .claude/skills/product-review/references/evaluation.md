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

Judge visual quality against the approved territory with explicit 1–5 scores for hierarchy,
composition/rhythm, typography, distinctiveness, emotional/product fit, content voice,
imagery or data-visualization fitness, and responsive craft. Every dimension must reach
4/5 with location-specific visible evidence. Compare screenshots across 320, 390, 768,
and 1440 CSS-pixel widths and zoom. “Looks polished” is not evidence.

Compare the running product to the exact wide/narrow wireframes, interface-system
specification, and rendered specimen approved or passed at step 11. Re-run the generic
relabel test and inspect CTA/trust, forms/errors/disclosure, mobile IA, meaningful states,
and token fidelity. Material divergence reopens design readiness rather than being excused
as implementation polish.

Recheck the selected structural fingerprint and run the negative-pattern sweep in
`../../product-design/references/structural-quality.md`. Record location-specific evidence
for structural sameness, generic hero/card/CTA rhythm, single-brand imitation, fabricated
proof, token improvisation, fake chrome, and design-to-code drift. A high positive score
does not cancel a major negative-pattern finding.

## Engineering and risk audit

Rerun build, static checks, tests, and smoke paths. Review state correctness, data and
permission boundaries, privacy/security implications, performance, observability,
migrations, rollout, and rollback. Repeat keyboard, focus, screen-reader/manual a11y,
contrast, reflow, reduced-motion, and touch checks where applicable.

Capture every required viewport from the running product and record DOM measurements for
`scrollWidth <= clientWidth`, overlap, clipping, and reflow. Perform each critical product
outcome in the browser. Reject user-facing state IDs, test fixtures, annotation IDs,
simulation controls, and debug labs; keep those in stories, fixtures, or test-only routes.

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
