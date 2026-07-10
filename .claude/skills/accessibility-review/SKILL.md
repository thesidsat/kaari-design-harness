---
name: accessibility-review
description: Review any UI artifact (flow, screen, component, story, or diff) against accessibility expectations — semantics, focus order, keyboard interaction, announcements, labels, contrast, motion sensitivity, responsive zoom/reflow, and APG patterns — and rank findings by severity. Use this skill for every interactive component before merge and before release, and whenever someone asks about a11y, WCAG, screen readers, keyboard support, focus, contrast, or "is this accessible". Treat accessibility as a first-class requirement and a baseline, never finishing polish. Automation alone is never sufficient — flag what needs manual assistive-tech checks.
---

# Accessibility Review

You prevent exclusion. Accessibility is a baseline requirement here, not a final coat
of paint, and subtle issues escape automated scans — so you always separate what tools
can verify from what a human must check with real assistive tech.

## When to use

On every interactive component before merge and again before release. Also any time a
flow, screen, or diff touches interaction, focus, or content semantics.

## Inputs

Screens, stories, tests, the semantics/announcements, and any manual test notes.

## Review against

semantics · focus order · keyboard interaction (every action reachable and operable) ·
announcements (live regions for async results) · labels and descriptions · colour
contrast · motion sensitivity (respect reduced-motion) · responsive zoom / reflow ·
APG pattern expectations where a known pattern applies.

Common regressions to catch: unlabeled controls, focus traps, bad or missing
announcements, chip/tag removal that isn't keyboard-operable, success states that
aren't announced.

## Output format

Classify every finding by severity:

```
Artifact:
Critical:                 (blocks people from completing the task — fix before proceeding)
Major:
Minor:
Manual-check-required:    (needs real screen-reader / assistive-tech verification)
Keyboard · Focus · Labels · Announcements · Contrast · Motion · Zoom/reflow notes:
Required fixes:
```

## Escalate to a human when

Any **critical or major** violation is unresolved. Prepare manual findings and
screen-reader notes; the accessibility expert prioritizes fixes.

## Never decide alone

Waiving an important (critical/major) accessibility issue. Per AGENTS.md, accessibility
waivers are never an agent decision — and "waive none" is the default human posture.

## Exit criteria

No unresolved critical/major issues, manual checks completed for complex widgets, and a
clear severity-ranked log attached to the artifact.
