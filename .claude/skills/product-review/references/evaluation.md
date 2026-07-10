# Step 18 — Independent review and evaluation

Evaluate claims by observation. Read `PRODUCT.md`, `RESEARCH.md`, `KAARI-RUN.yaml`, the
implementation, test output, and the approved source/design references.

## Trace audit

Check problem → users → research questions → sources → synthesis → human-selected
direction → UX/design decisions → engineering contracts → code → tests → deployment plan.
Flag missing links, contradictions, stale evidence, and implementation that drifted from
the selected direction.

## Experience audit

Walk complete primary and alternate journeys in the running product. Inspect permissions,
loading, empty, error, offline/timeout, destructive, success, recovery, support, and human
handoff behavior. Test realistic content lengths and data, not only ideal fixtures.

Judge visual quality against the approved territory: hierarchy, typography, rhythm,
density, color, imagery, motion, originality, and product/domain fit. Compare screenshots
across agreed desktop/mobile widths and zoom. “Looks polished” is not evidence.

## Engineering and risk audit

Rerun build, static checks, tests, and smoke paths. Review state correctness, data and
permission boundaries, privacy/security implications, performance, observability,
migrations, rollout, and rollback. Repeat keyboard, focus, screen-reader/manual a11y,
contrast, reflow, reduced-motion, and touch checks where applicable.

## Findings and correction loop

For every finding record severity (`critical`, `major`, `minor`, `observation`), evidence,
affected user/state, correction, owner, and a rerunnable acceptance check. Critical and
major findings block step 18 unless corrected or a named human is allowed to accept that
specific risk. The critic verifies the correction; the maker does not close its own
finding.
