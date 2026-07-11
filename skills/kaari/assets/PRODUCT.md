# Product record

This is the living product, design, and engineering record. Label facts, assumptions,
unknowns, constraints, non-goals, evidence, owner, and status wherever they matter.

## Run execution mode

<!-- kaari-anchor:execution-mode -->
<!-- kaari-mode status:pending -->

- Execution mode:
- Mode revision:
- Previous mode:
- Effective from step:
- Mode authorized by:
- Authorization source:
- Run scope:
- Production ceiling:
- Mode rationale:
- Mode timestamp:

Use `human_gated` unless the user explicitly delegates an autonomous run. Autonomous
authority is scoped to reversible non-production work and does not authorize risk
acceptance, compliance claims, production release, or skipped steps.

Append every switch; never edit an earlier row. A switch applies from the first incomplete
step and cannot reclassify a completed decision.

| Revision | Effective from step | From | To | Authorized by / source | Scope / ceiling | Rationale | Timestamp |
|---|---:|---|---|---|---|---|---|
| | | | | | | | |

### Autonomous authorization

<!-- kaari-anchor:autonomy-authorization -->
<!-- kaari-authorization:autonomous status:pending -->

- Autonomous authorized by:
- Autonomous authorization source:
- Autonomous scope:
- Autonomous constraints:
- Autonomous rationale:
- Autonomous timestamp:

Complete this durable record the first time autonomous mode is enabled and retain it after
later mode switches. The authorizer must be external to both agent identities.

### Ratification after autonomous work

<!-- kaari-anchor:autonomous-decision-ratification -->
<!-- kaari-ratification status:pending -->

- Ratification owner:
- Ratified decision references:
- Ratification scope:
- Ratification rationale:
- Ratification timestamp:

When a run switches from autonomous work to a production-bound human-gated decision,
named humans must ratify the earlier autonomous direction, design-readiness, and technical selections that
the release depends on. A hold decision does not require ratification.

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

- Repository baseline:
- Pre-gate implementation guard:
- Pre-gate guard evidence:

For `existing_repository`, the baseline is an exact Git commit. Guard evidence must name
that commit; the implementation scope must remain unchanged until the step-16 decision.
<!-- kaari-content:context_memory:end -->

## 3. Research plan

See `RESEARCH.md`.

## 4. Research execution

See `RESEARCH.md`.

## 5. Research synthesis and direction decision

See `RESEARCH.md`. Record the chosen direction, success measure, scope, accepted
uncertainty, decision authority and actor, rationale, and date after the mode-specific
decision checkpoint resolves.

## 6. UX model

<!-- kaari-step:ux_model status:pending -->
<!-- kaari-content:ux_model:start -->
<!-- kaari-placeholder:ux_model -->

- Critical flow IDs:

Actors · jobs · entry conditions · end-to-end path · alternatives · permissions · errors ·
recovery · service or human handoffs.
<!-- kaari-content:ux_model:end -->

## 7. Assumption challenge

See `REVIEW.md`; record resulting corrections here.

## 8. Interaction model

<!-- kaari-step:interaction_model status:pending -->
<!-- kaari-content:interaction_model:start -->
<!-- kaari-placeholder:interaction_model -->

- Required state IDs:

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

- Wide wireframe artifact:
- Wide wireframe viewport:
- Wide wireframe render artifact:
- Wide wireframe render binding:
- Narrow wireframe artifact:
- Narrow wireframe viewport:
- Narrow wireframe render artifact:
- Narrow wireframe render binding:
- Wireframed critical flows:
- Wireframed meaningful states:
- Constraint annotation coverage:

Link or embed the neutral wireframe. Annotate data, API, permission, latency, validation,
accessibility, privacy, failure, recovery, and human-decision constraints at the affected
regions. Do not use a generic dashboard placeholder. Render each SVG to a raster capture and
bind its exact source SHA-256, capture SHA-256, viewport, renderer/tool version, and capture
timestamp so stale or non-rendering previews fail.
<!-- kaari-content:annotated_wireframe:end -->

## 11. Design language

<!-- kaari-step:design_language status:pending -->
<!-- kaari-content:design_language:start -->
<!-- kaari-placeholder:design_language -->

- Interface system artifact:
- Interface system specimen artifact:
- Interface system render artifact:
- Interface system render binding:
- Interface system narrow render artifact:
- Interface system narrow render binding:
- Interface system research source IDs:
- Core interface benchmark:
- Visual direction parameters:
- Structural fingerprint:
- Locked visual system:
- Reference differences and anti-copy rules:
- Proof integrity and product-chrome audit:
- Generated visual comp evidence:
- Representative product screen artifact:
- Representative wide render artifact:
- Representative wide render binding:
- Representative narrow render artifact:
- Representative narrow render binding:

Selected research territory · evidence-backed visual principles · hierarchy · typography ·
layout/grid · color · spacing/density · shape · imagery/iconography · motion · responsive
behavior · form/error/disclosure/trust patterns · states · tokens and implementation mapping.
Record evidence-derived composition variance, motion intensity, and visual density; the
product-specific navigation/primary-decision/region/action/responsive fingerprint; the
locked palette/type/spacing/shape/icon/imagery/motion/component system; explicit differences
from every selected reference; and proof/fake-chrome checks. If optional AI comps were used,
bind their `ai_generated_material` source records and analysis; otherwise record `none`.
Render both the specimen and a representative high-fidelity product screen at the recorded
wide/narrow viewports; bind source/capture SHA-256 values, renderer/tool version, and capture
timestamp. The representative screen must show the real product promise and selected
territory, not a component gallery,
debug lab, or renamed generic card grid.

### Design readiness decision

<!-- kaari-anchor:11-design-readiness-decision -->
<!-- kaari-decision:design_readiness authority:pending status:pending by:unresolved -->

- Design readiness authority:
- Design readiness actor:
- Design readiness owner:
- Design readiness artifact scope:
- Design readiness source scope:
- Design readiness rationale:
- Design readiness timestamp:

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

- Generated state IDs:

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

<!-- kaari-decision:technical authority:pending status:pending by:unresolved -->

- Technical gate authority:
- Technical gate actor:
- Technical gate owner:
- Technical gate scope:
- Technical gate rationale:
- Technical gate timestamp:

Existing versus greenfield evidence · options and trade-offs · language/framework/versions ·
rendering · styling/system implementation · state/data · package/repository · tests ·
browser/device/localization/performance constraints · accountable owner · authority ·
decision actor · rationale · date.

### 16b. Implementation and verification

<!-- kaari-anchor:16b-implementation-and-verification -->
<!-- kaari-anchor:implementation-diff -->
<!-- kaari-content:implementation_verification:start -->
<!-- kaari-placeholder:implementation_verification -->

- Implementation diff base:
- Implementation changed paths:
- Implementation diff evidence:
- Implementation entry artifact:
- Verification commands and results:
- Verified behavior and state IDs:
- Responsive verification evidence:
- Accessibility verification evidence:
- Design fidelity verification evidence:
- Build and static-analysis result:
- Open implementation findings:

Only after the valid mode-specific 16a decision: bounded slices · implementation paths ·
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

See `REVIEW.md`. Human-gated runs record the named human's scoped release decision.
Autonomous runs record the policy-forced non-production terminal outcome.
