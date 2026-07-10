# Migration from flow v2 to v3

Flow v3 preserves the same 19 steps, two agents, and five skills. It changes decision and
design-substance contracts.

For a v2 run that has not started, replace the run and living-record templates.

For an active run:

1. Add the v3 execution-mode, mode-history, authority/actor, design-readiness, and
   ratification fields from `skills/kaari/assets/KAARI-RUN.yaml`.
2. Record the current mode in `PRODUCT.md#execution-mode`. Use `human_gated` unless the
   user explicitly authorized autonomous non-production work.
3. Replace the step-5 decision reference with `RESEARCH.md#direction-decision` and record
   its original authority and actor; do not relabel an old human decision as autonomous.
4. Complete the new mandatory `interface_system` research track and six core-pattern
   benchmarks before treating step 4 or 5 as complete.
5. Add distinct wide/narrow SVG wireframes, source-digest-bound raster captures, the
   interface-system specification, responsive HTML specimen, and bound render capture.
   Autonomous runs also need fresh critic-owned rerenders and comparison evidence before
   resolving the step-11 design-readiness decision.
6. Record mode-specific technical and terminal authorities. Autonomous step 19 is only
   `non_production_only`.
7. When switching modes, increment the revision and apply the switch from the first
   incomplete step. Human production use must ratify earlier autonomous research, design,
   and technical decisions.
8. Run `skills/kaari/scripts/check-flow.sh <work-root>`, sync runtime mirrors, and run
   `scripts/check-package.sh`.

Do not mechanically mark a v2 completed step valid under v3. Preserve its evidence, then
add the newly required source, artifact, authority, and review material.
