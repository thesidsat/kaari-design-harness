---
name: product-build
description: Turn a mode-resolved Kaari design into a production handoff, an environment decision, verified deliverables, and a channel-appropriate publishing or deployment plan. Use only for ordered steps 15–17 after design readiness, states, and accessibility review are complete.
---

# Product build

This skill owns steps 15–17. It does not choose product direction or treat deployment
planning as permission to deploy.

- Step 15: read `references/engineering-handoff.md`.
- Step 16: read `references/implementation-environment-and-build.md`.
- Step 17: read `references/deployment-planning.md`.

Work only on the current step in `KAARI-RUN.yaml` and update the corresponding evidence in
`PRODUCT.md`. If a pivotal product, design, state, or accessibility decision is missing,
return to its owning step instead of encoding an assumption in code.

Step 16 has two ordered parts: decide the production environment using the authority
required by the active mode, then create and verify the deliverables. The environment may
be a design/export workflow for static social content or a code/runtime stack for an
interactive prototype. Do not assume a framework. Autonomous selection remains
non-production.

Keep production faithful to the passed step-11 direction. Compare the actual exported
assets or running prototype with the approved representative work, including hierarchy,
typography, spacing, content, image treatment, states, trust, and responsive behavior where
applicable. Material drift reopens design readiness.

After deployment planning, launch a fresh `product-critic` for step 18. Do not self-review,
mark release ready, or deploy production.
