# Design Review — Alder Claims Desk

- Artifact: `prototype/`
- Reviewer: Design Critique role
- Status: accepted for synthetic prototype

## Strengths

- The interface is organised around a consequential case review, not generic metrics.
- Evidence and source comparison are more prominent than automated scores.
- The action dock maintains a clear suggestion → review → explicit confirmation boundary.
- Typography, rules, and controlled density create hierarchy without a grid of dashboard cards.
- Persistent synthetic-data and non-decision messaging sets an honest product boundary.

## Issues found and resolved

### Major — queue selection could mismatch evidence

Initial behaviour changed the header for context-only queue cases while retaining the
active fixture's evidence. The implementation now leaves `SYN-CLM-00042` selected and
announces that other cases are visual queue context only.

### Minor — long review surfaces require vertical scrolling

This is accepted for the prototype because evidence must not be collapsed merely to fit
one viewport. Tabs separate documents and activity while findings remain sequential.

## Responsive review

- Desktop: three-region queue, case workspace, and human-action dock are simultaneously visible.
- Below 1180px: action dock moves beneath the case workspace.
- At 768px: queue becomes a horizontal case strip; document/finding content has no
  horizontal overflow.
- Narrow layouts stack comparisons and dialog actions.

## Brand/design-system boundary

The Alder language is provisional and product-specific. It is not promoted to Kaari's
core and requires a company brand/design-system owner before production use.
