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

## Flow 3.1 additions

Runs created under 3.0 must adopt the 3.1 templates before advancing:

1. Record `runtime_kind` and the maker's runtime task/session ID in `KAARI-RUN.yaml`.
2. Add a fresh critic receipt for every critic checkpoint. Existing prose that merely
   names a different reviewer is not portable proof of a separate agent launch.
3. Replace prose-only territories with three distinct source-bound boards and captures.
4. Add a representative high-fidelity product screen with wide/narrow captures to the
   step-11 package. Autonomous runs need a first critic changes pass, maker revision, and
   separate critic recheck with every quality score at least 4/5.
5. Re-run step 18 at 320, 390, 768, and 1440 widths with full-page captures, DOM metrics,
   performed critical outcomes, and no visible harness or debug scaffolding.
6. At research, pass and disposition the exact pinned 74-ID design corpus; deep-read and
   digest-register at least six entries across three contexts, while treating the corpus as
   one secondary publisher and retaining direct observed-product evidence.
7. Add territory DNA/direction/fingerprint records and the step-11 locked visual system,
   proof/fake-chrome audit, autonomous structural critic sweep, and step-18 design-drift
   recheck.
8. Replace JPEG/WebP or filename-only screenshots with separate wide/narrow PNG evidence
   that decodes to the recorded viewport, and archive the autonomous first-pass package.
9. Reissue critic receipts against validator-computed checkpoint packages and local imported
   result anchors; attach provider hook or inspectable child-thread verification.
