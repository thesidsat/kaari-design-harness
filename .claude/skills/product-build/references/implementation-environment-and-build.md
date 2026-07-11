# Step 16 — Environment decision, implementation, and verification

The supplied product-design flow names the environment but not execution. Kaari preserves
the 19 steps by making step 16 two mandatory ordered checkpoints.

## 16a. Implementation environment decision

First inspect whether this extends an existing product or is greenfield.

For an existing repository, record evidenced languages, framework and versions, rendering,
styling/design-system implementation, state/data conventions, package and repository
tooling, test stack, CI assumptions, devices/browsers, localization, and performance
constraints. Retain the evidenced stack unless a researched constraint justifies change.
Record the repository baseline and its Product-record reference at context closure. If
pre-gate mutation must be mechanically prevented, configure host permissions, a VCS guard,
or a lifecycle hook. At every validation before step 16, the flow validator requires the
implementation scope to remain unchanged from that exact Git commit; at completion it binds
the recorded changed paths to the actual scoped diff.

For greenfield work, compare at least two viable environments against the handoff:
interaction needs, accessibility, team capability, ecosystem maturity, longevity, runtime
and hosting constraints, performance, testing, maintainability, and cost. Do not default
to a fashionable framework or infer the team's skills.

Record the options, evidence, trade-offs, recommended choice, versions, and unresolved
risks in `PRODUCT.md`. Resolve the checkpoint by mode: named technical-owner approval for
human-gated work, or a maker-recorded bounded selection for autonomous non-production
work. Set authority, actor, and gate outcome from that decision record.

## 16b. Implementation

After a valid mode-specific 16a decision:

1. Write only under the `implementation_path` registered in `KAARI-RUN.yaml` for an
   isolated run; existing repositories use their recorded baseline and approved paths.
2. Plan bounded vertical slices that each deliver observable user behavior.
3. Implement the approved direction and environment, reusing existing foundations only
   where semantics actually match.
4. Use synthetic or explicitly authorized data. Never invent production APIs, secrets,
   permissions, or regulated rules.
5. Implement every meaningful state from step 13, not just the populated happy path.
6. Preserve interaction, responsive, keyboard, focus, reduced-motion, and content
   behavior from the approved artifacts.
7. Keep abstractions local until there is demonstrated reuse; do not turn one product
   choice into a shared primitive silently.

## Verification required before step 17

Run the checks supported by the approved environment and record exact commands and results:

- build, typecheck, lint, unit/component/integration/E2E tests as applicable;
- behavior-level coverage for user-critical and recovery paths;
- browser/device and zoom/reflow checks at agreed viewports;
- keyboard and automated accessibility checks plus named manual checks;
- screenshots or recordings of default, loading, empty, error, permission, success, and
  recovery states where they exist;
- a design-fidelity comparison against the exact approved step-11 captures and locked
  system covering structure, typography, spacing/density, component language, section
  rhythm, tokens, and responsive recomposition;
- performance checks against the recorded budget;
- changed-file/contract summary and unresolved findings.

Replace the `implementation_verification` placeholder inside the registered Product record
with these rerunnable results and set `implementation_verification_ref` to its canonical
anchor. Name the visible implementation entry, covered state IDs, responsive and accessibility
evidence, build/static result, and unresolved findings. Dotfiles, comments, hidden or empty
placeholders, and an environment choice are not implementation.

Do not mark step 16 complete because files exist. It closes only when 16a is resolved,
16b is implemented, the recorded checks pass or honestly expose findings, and critical or
major defects are corrected. Autonomous mode cannot waive them; human-gated work may route
only policy-permitted exact risk decisions to a named human.
