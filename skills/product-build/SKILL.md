---
name: product-build
description: Turn an approved Kaari product design into an engineering handoff, an explicitly approved implementation environment, a verified implementation, and a deployment plan. Use only for ordered steps 15-17 after research, design, states, and accessibility evidence are complete.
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

Step 16 is intentionally split: compare and record the environment at 16a, stop for the
named technical owner, then implement and verify at 16b. No production-bound workspace
change may precede that decision, and step 17 cannot begin on environment documentation
alone.

Ask `product-critic` for independent step-18 review after deployment planning; do not
self-review or mark release ready.
