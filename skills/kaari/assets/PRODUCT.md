# Product record

This is the living product, design, and engineering record. Label facts, assumptions,
unknowns, constraints, non-goals, evidence, owner, and status wherever they matter.

## 1. Feature intent

<!-- kaari-step:feature_intent status:pending -->
<!-- kaari-content:feature_intent:start -->
<!-- kaari-placeholder:feature_intent -->

Problem independent of requested solution · primary users, stakeholders, affected
non-users · separate user and business goals · candidate success measures · constraints ·
non-goals · domain, jurisdiction, risk tier, decision owner.
<!-- kaari-content:feature_intent:end -->

## 2. Context memory

<!-- kaari-step:context_memory status:pending -->
<!-- kaari-content:context_memory:start -->
<!-- kaari-placeholder:context_memory -->
<!-- kaari-anchor:repository-baseline -->

Product and domain context · source material · roles and permissions · terminology ·
critical objects and lifecycle states · existing/greenfield · repository and design-system
evidence · policies and data sensitivity · disputed rules and owners.
<!-- kaari-content:context_memory:end -->

## 3. Research plan

See `RESEARCH.md`.

## 4. Research execution

See `RESEARCH.md`.

## 5. Research synthesis and direction decision

See `RESEARCH.md`. Record the chosen direction, success measure, scope, accepted
uncertainty, named decision owner, decision, rationale, and date here after approval.

## 6. UX model

<!-- kaari-step:ux_model status:pending -->
<!-- kaari-content:ux_model:start -->
<!-- kaari-placeholder:ux_model -->

Actors · jobs · entry conditions · end-to-end path · alternatives · permissions · errors ·
recovery · service or human handoffs.
<!-- kaari-content:ux_model:end -->

## 7. Assumption challenge

See `REVIEW.md`; record resulting corrections here.

## 8. Interaction model

<!-- kaari-step:interaction_model status:pending -->
<!-- kaari-content:interaction_model:start -->
<!-- kaari-placeholder:interaction_model -->

Actions · feedback · validation · focus/keyboard/touch · interruption · latency · retry ·
undo · reduced motion · behavioral acceptance checks.
<!-- kaari-content:interaction_model:end -->

## 9. Information architecture

<!-- kaari-step:information_architecture status:pending -->
<!-- kaari-content:information_architecture:start -->
<!-- kaari-placeholder:information_architecture -->

Objects · hierarchy · navigation · entry points · grouping rationale · search/filter ·
progressive disclosure · permission-aware visibility.
<!-- kaari-content:information_architecture:end -->

## 10. Project-specific annotated wireframe

<!-- kaari-step:annotated_wireframe status:pending -->
<!-- kaari-content:annotated_wireframe:start -->
<!-- kaari-placeholder:annotated_wireframe -->

Link or embed the neutral wireframe. Annotate data, API, permission, latency, validation,
accessibility, privacy, failure, recovery, and human-decision constraints at the affected
regions. Do not use a generic dashboard placeholder.
<!-- kaari-content:annotated_wireframe:end -->

## 11. Design language

<!-- kaari-step:design_language status:pending -->
<!-- kaari-content:design_language:start -->
<!-- kaari-placeholder:design_language -->

Approved research territory · visual principles · hierarchy · typography · color · spacing ·
density · shape · imagery · iconography · motion · responsive behavior · system mapping.
<!-- kaari-content:design_language:end -->

## 12. Component reasoning

<!-- kaari-step:component_reasoning status:pending -->
<!-- kaari-content:component_reasoning:start -->
<!-- kaari-placeholder:component_reasoning -->

Component choices · user purpose · alternatives rejected · composition · state/API
boundaries · responsive behavior · reuse decision and evidence.
<!-- kaari-content:component_reasoning:end -->

## 13. State generation

<!-- kaari-step:state_generation status:pending -->
<!-- kaari-content:state_generation:start -->
<!-- kaari-placeholder:state_generation -->

For each meaningful surface: default · loading · empty · error · permission denied ·
success · recovery · offline/timeout/conflict where relevant · stories or fixtures · tests.
<!-- kaari-content:state_generation:end -->

## 14. Accessibility

See `REVIEW.md`; record accepted corrections and evidence here.

## 15. Engineering handoff

<!-- kaari-step:engineering_handoff status:pending -->
<!-- kaari-content:engineering_handoff:start -->
<!-- kaari-placeholder:engineering_handoff -->

System boundaries · state model · API/data contracts · roles and permissions · privacy ·
events/analytics/audit · performance · failures and fallback · flags · test seams.
<!-- kaari-content:engineering_handoff:end -->

## 16. Implementation environment and build

<!-- kaari-step:implementation_environment status:pending -->
<!-- kaari-content:implementation_environment:start -->
<!-- kaari-placeholder:implementation_environment -->

### 16a. Technical environment decision

<!-- kaari-anchor:16a-technical-environment-decision -->

<!-- kaari-decision:technical status:pending -->

- Technical gate owner:
- Technical gate scope:
- Technical gate rationale:
- Technical gate timestamp:

Existing versus greenfield evidence · options and trade-offs · language/framework/versions ·
rendering · styling/system implementation · state/data · package/repository · tests ·
browser/device/localization/performance constraints · named technical owner, decision,
rationale, and date.

### 16b. Implementation and verification

<!-- kaari-anchor:16b-implementation-and-verification -->
<!-- kaari-anchor:implementation-diff -->
<!-- kaari-content:implementation_verification:start -->
<!-- kaari-placeholder:implementation_verification -->

Only after 16a approval: bounded slices · implementation paths · synthetic fixtures ·
commands and results for build/typecheck/lint/tests · browser/device checks · responsive
screenshots · accessibility checks · known findings and correction evidence.
<!-- kaari-content:implementation_verification:end -->
<!-- kaari-content:implementation_environment:end -->

## 17. Deployment planning

<!-- kaari-step:deployment_planning status:pending -->
<!-- kaari-content:deployment_planning:start -->
<!-- kaari-placeholder:deployment_planning -->

Hosting/runtime · environments · CI/CD · configuration and secrets · domains · migrations ·
backups · observability · smoke tests · flags · rollout · rollback · incident path · owners.
Planning is not deployment authority.
<!-- kaari-content:deployment_planning:end -->

## 18. Review and evaluation

See `REVIEW.md`; record correction evidence here.

## 19. Release decision

See `REVIEW.md`. Record only the named human's ready, hold, or partial-rollout decision.
