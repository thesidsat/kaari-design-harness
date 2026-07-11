# Independent review

Reviewer identity must differ from the maker and implementation contributors. Each finding
has severity, evidence, affected user/state, correction, owner, status, and a rerunnable
acceptance check.

## Critic execution receipts

Every row is copied from a distinct runtime subagent/thread. `Parent task/session ID` must
match `KAARI-RUN.yaml`; `Critic task/agent ID` must be unique. A configured model is not a
claim that provider telemetry verified the serving model.

| Receipt ID | Checkpoint | Runtime | Agent type | Configured model | Parent task/session ID | Critic task/agent ID | Started | Completed | Input package SHA-256 | Local result reference | Runtime verification |
|---|---|---|---|---|---|---|---|---|---|---|---|
<!-- kaari-critic-receipts -->

### Imported critic results

Each result is imported without maker paraphrase as exactly seven fields binding its receipt,
checkpoint, critic runtime ID, input digest, one allowed outcome, `none` or explicit `FND-*`
findings, and a nonempty runtime transcript/hook reference tied to the same runtime ID.

<!-- kaari-critic-results -->

## 5. Research synthesis critique

<!-- kaari-checkpoint:research_synthesis_critique status:pending by:unresolved -->
<!-- kaari-content:research_synthesis_critique:start -->
<!-- kaari-placeholder:research_synthesis_critique -->

- Research critic receipt ID:
- Reviewed design corpus manifest and revision:
- Design corpus coverage audit:
- Design corpus deep-read digest audit:
- Territory DNA and independence audit:

Independently check research questions, track dispositions, source classes, pivotal-claim
triangulation, contradictory/negative evidence, complete-flow observations, visual-source
independence, three-territory distinctness, and the boundary between evidence and inference.
The critic reports; the maker revises before the mode-specific direction decision.
<!-- kaari-content:research_synthesis_critique:end -->

## 7. Assumption challenge

<!-- kaari-step:assumption_challenge status:pending -->
<!-- kaari-risk:assumption status:pending -->
<!-- kaari-anchor:assumption-risk-decision -->
<!-- kaari-content:assumption_challenge:start -->
<!-- kaari-placeholder:assumption_challenge -->

- Assumption critic receipt ID:
- Assumption risk owner:
- Assumption risk finding IDs:
- Assumption risk scope:
- Assumption risk rationale:
- Assumption risk timestamp:

Challenge product necessity, target user, evidence, scope, risky defaults, permissions,
friction, recovery, and simpler alternatives. Record corrections in `PRODUCT.md`.
<!-- kaari-content:assumption_challenge:end -->

## 11. Design readiness critique

<!-- kaari-anchor:design-readiness-critique -->
<!-- kaari-checkpoint:design_readiness_critique status:pending by:unresolved -->
<!-- kaari-content:design_readiness_critique:start -->
<!-- kaari-placeholder:design_readiness_critique -->

- Reviewed wireframe artifacts:
- Reviewed wireframe render artifacts:
- Reviewed interface system artifact:
- Reviewed interface system specimen:
- Reviewed interface system render:
- Reviewed interface system narrow render:
- Reviewed representative screen artifact:
- Reviewed representative render artifacts:
- Independent wide render artifact:
- Independent wide render binding:
- Independent narrow render artifact:
- Independent narrow render binding:
- Independent interface render artifact:
- Independent interface render binding:
- Independent interface narrow render artifact:
- Independent interface narrow render binding:
- Independent representative wide render artifact:
- Independent representative wide render binding:
- Independent representative narrow render artifact:
- Independent representative narrow render binding:
- Independent render tool/command:
- Independent render comparison:
- Research source coverage:
- Research observation coverage:
- Generic relabel challenge:
- Wide/narrow structural comparison:
- Wireframe render inspection:
- Core-pattern coverage:
- Rendered specimen inspection:
- Representative screen inspection:
- Structural fingerprint audit:
- Honest copy and proof audit:
- Token lock and fake-chrome audit:
- First-pass critic receipt ID:
- First-pass design package manifest artifact:
- First-pass design package SHA-256:
- First-pass finding IDs:
- First-pass outcome:
- Revision evidence:
- Resolved revision finding IDs:
- Recheck critic receipt ID:
- Final design package SHA-256:
- Hierarchy quality score:
- Composition and rhythm quality score:
- Typography quality score:
- Distinctiveness quality score:
- Emotional and product fit quality score:
- Content voice quality score:
- Imagery or data-visualization fitness score:
- Responsive craft quality score:
- Finding recheck evidence:
- Critical and major finding IDs:
- Review outcome:
- Review timestamp:

Adversarially test product specificity, wide/narrow workflow continuity, meaningful states,
constraint annotations, hierarchy, typography, grid, spacing/density, semantic color,
imagery, CTA hierarchy, trust modules, forms, errors, disclosure, mobile IA, accessibility,
tokens, implementation mapping, and evidence-backed rejection of generic alternatives.
In autonomous mode, a first fresh critic returns `changes_required`; the maker revises;
then a second fresh critic renders the exact wireframes, specimen, and representative
product screen at their recorded viewports. Save critic-owned captures and bind their
source and capture SHA-256 values, viewports, and rendering command. Do not reuse or trust
the maker's preview. Record renderer version and capture time, and reject collapsed or
fully masked sources. Every quality score must be at least 4/5 and cite visible evidence;
source text or self-reported completeness is not render evidence.
The first critic must complete before the recheck starts, the archived first-pass roles and
bindings must remain substantively renderable, and the review timestamp follows the recheck.
<!-- kaari-content:design_readiness_critique:end -->

## 14. Accessibility review

<!-- kaari-step:accessibility status:pending -->
<!-- kaari-risk:accessibility status:pending -->
<!-- kaari-anchor:accessibility-risk-decision -->
<!-- kaari-content:accessibility:start -->
<!-- kaari-placeholder:accessibility -->

- Accessibility critic receipt ID:
- Accessibility risk owner:
- Accessibility risk finding IDs:
- Accessibility risk scope:
- Accessibility risk rationale:
- Accessibility risk timestamp:

Review keyboard, focus, semantics, labels, announcements, contrast, zoom/reflow, reduced
motion, touch targets, cognitive load, and real assistive-technology checks across all
meaningful states.
<!-- kaari-content:accessibility:end -->

## 18. Review and evaluation

<!-- kaari-step:review_and_evaluation status:pending -->
<!-- kaari-risk:evaluation status:pending -->
<!-- kaari-anchor:evaluation-risk-decision -->
<!-- kaari-content:review_and_evaluation:start -->
<!-- kaari-placeholder:review_and_evaluation -->

- Evaluation risk owner:
- Evaluation risk finding IDs:
- Evaluation risk scope:
- Evaluation risk rationale:
- Evaluation risk timestamp:
- Evaluation critic receipt ID:
- Running product artifact:
- Evaluation commands and results:
- Evaluated behavior and state IDs:
- Evaluated viewports:
- Full-page browser capture artifacts:
- DOM overflow and overlap evidence:
- Critical browser outcome evidence:
- Structural quality and design-drift recheck:
- Evaluation hierarchy score:
- Evaluation composition and rhythm score:
- Evaluation typography score:
- Evaluation distinctiveness score:
- Evaluation emotional and product fit score:
- Evaluation content voice score:
- Evaluation imagery or data-visualization fitness score:
- Evaluation responsive craft score:
- Responsive evaluation result:
- Accessibility evaluation result:
- Evaluation finding IDs:
- Evaluation recheck evidence:

Trace intent → research → direction → UX/design → implementation → tests → operations.
Evaluate complete user paths, visual quality, responsiveness, accessibility, privacy,
security, data/permission boundaries, failure/recovery, performance, and implementation
fidelity using observed evidence rather than assertions. Use a browser at 320, 390, 768,
and 1440 CSS-pixel widths; save full-page captures, measure horizontal overflow/overlap,
and perform the critical product outcomes rather than checking only strings or tokens.
<!-- kaari-content:review_and_evaluation:end -->

## 19. Release decision

<!-- kaari-step:release_decision status:pending -->
<!-- kaari-decision:release authority:pending status:pending by:unresolved -->
<!-- kaari-anchor:19-release-decision -->
<!-- kaari-content:release_decision:start -->
<!-- kaari-placeholder:release_decision -->

- Release critic receipt ID:
- Release gate authority:
- Release gate actor:
- Release gate owner:
- Release gate scope:
- Release gate rationale:
- Release gate timestamp:

Summarize build and evaluation evidence, open findings, migrations, rollout/rollback,
support/incident ownership, and known limits. In `human_gated` mode the critic prepares
and the human decides ready, hold, or partial rollout. In `autonomous` mode the critic
records the policy-forced `non_production_only` terminal outcome after evaluation passes.
<!-- kaari-content:release_decision:end -->
