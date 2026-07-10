# Skill index

Kaari exposes five composite skills. This is a discovery index; the authoritative order
and routes are in `skills/kaari/references/flow.yaml`.

| Skill | Owns | Primary output |
|---|---|---|
| `kaari` | steps 1–2, run state, assumptions, gates, routing | `KAARI-RUN.yaml`, `PRODUCT.md` |
| `product-research` | steps 3–5: plan, five research tracks, synthesis, direction gate | `RESEARCH.md` |
| `product-design` | steps 6–14: UX model through accessibility | `PRODUCT.md`, `REVIEW.md` |
| `product-build` | steps 15–17: handoff, stack approval, build, verification, deployment plan | product code, `PRODUCT.md` |
| `product-review` | steps 18–19: independent evaluation and release decision preparation | `REVIEW.md` |

Skills are deliberately broader than a single artifact. Stage order belongs to the Kaari
flow; detailed methods live in each skill's `references/` and are loaded only when needed.
Do not recreate a specialist skill for every checklist section.
