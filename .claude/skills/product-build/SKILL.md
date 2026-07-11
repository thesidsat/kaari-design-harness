---
name: product-build
description: Turn a mode-resolved Kaari design into an engineering handoff, a mode-specific implementation environment decision, verified implementation, and deployment plan. Use only for ordered steps 15-17 after research, wireframes, interface-system readiness, states, and accessibility evidence are complete.
---

# Product build

This skill owns steps 15–17. It does not choose product direction and it never treats
deployment planning as permission to deploy.

## Required references

- Step 15: read `references/engineering-handoff.md`.
- Step 16: read `references/implementation-environment-and-build.md`.
- Step 17: read `references/deployment-planning.md`.

Work only on the current step in `KAARI-RUN.yaml` and update the matching section of
`PRODUCT.md`. If a required design decision or state is missing, return to that unresolved
step instead of encoding an assumption in code.

Step 16 is intentionally split: compare and record the environment at 16a, resolve it by
the active execution mode, then implement and verify at 16b. Autonomous selection remains
non-production. No workspace change may precede the valid decision, and step 17 cannot
begin on environment documentation alone.

Implementation stays bound to the locked step-11 direction. Before completing 16b, compare
the running slice to the approved wide/narrow captures and record design fidelity for
structure, typography, spacing/density, component language, section rhythm, tokens, and
responsive recomposition. Material drift reopens design readiness; it is not implementation
polish the maker may silently choose.

Ask `product-critic` for independent step-18 review after deployment planning; do not
self-review or mark release ready.
