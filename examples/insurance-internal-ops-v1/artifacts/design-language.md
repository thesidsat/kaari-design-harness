# Design Language — Alder Claims Desk

- Artifact ID: `insurance-internal-ops-v1-design-language-v1`
- Status: prototype direction
- Owner: Design Language Steward
- Source: approved claims completeness workflow, IA, and synthetic fixture
- Company design system: none supplied; this is a product-specific provisional direction

## Intended feeling

Calm, trustworthy, exact, and humane. The reviewer is handling consequential evidence,
so the interface should feel like a well-organised case desk rather than an analytics
dashboard or an automated decision engine.

## Visual principles

1. **Evidence before score.** Source documents and explanations are more visually
   prominent than confidence numbers.
2. **Human decision is visible.** Suggestions use a distinct advisory treatment and
   never resemble completed actions.
3. **Operational density without visual noise.** Compact metadata uses rhythm, rules,
   and grouping instead of a grid of interchangeable cards.
4. **Status is never colour-only.** Every state has a label, icon/shape, and textual reason.
5. **Synthetic data is unmistakable.** Prototype case information carries a persistent
   synthetic-data marker.

## Provisional tokens

| Role | Value | Intent |
|---|---|---|
| `surface.canvas` | `#F3F5F0` | quiet operational background |
| `surface.paper` | `#FFFEFA` | primary evidence surface |
| `surface.ink` | `#172522` | navigation and high-emphasis regions |
| `text.primary` | `#18221F` | readable primary copy |
| `text.muted` | `#62706B` | supporting metadata |
| `brand.primary` | `#145C52` | trusted human actions and selected state |
| `brand.soft` | `#DCEDE7` | selected/advisory surfaces |
| `status.warning` | `#A65F12` | missing information and caution |
| `status.danger` | `#A13E3A` | conflict or processing failure |
| `status.info` | `#315F78` | processing and informational context |
| `border.subtle` | `#D9DED7` | structure without visual clutter |
| `focus.ring` | `#0B6FC2` | high-visibility keyboard focus |

## Typography and density

- UI text: system sans-serif for speed and portability.
- Case titles and major numbers: Georgia serif to add editorial authority without
  making the product decorative.
- Base size: 15–16px; metadata never below 12px.
- Compact operational rows use 44–52px minimum height; major actions remain 44px minimum.

## Shape and motion

- Moderate 10–14px radii on contained regions; document rows and findings favour rules
  over floating cards.
- Shadows are reserved for transient overlays and the sticky review dock.
- Motion is limited to 160–220ms state changes and is disabled under reduced motion.

## Human approval

This direction is suitable for a prototype only. A company design-system owner and brand
owner must approve or replace it before production implementation.
