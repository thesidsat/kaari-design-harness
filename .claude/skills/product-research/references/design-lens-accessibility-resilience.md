# Design Lens: Accessibility and Resilience

Use this lens for every observed product flow and visual territory, not only a final
compliance pass.

## Observe

- Semantic structure, headings, landmarks, names, roles, states, and announcements.
- Keyboard order, focus visibility, focus management, shortcuts, and escape paths.
- Contrast, non-color cues, text sizing, zoom/reflow, touch targets, and input modality.
- Motion, flashing, time limits, interruption, cognitive load, language, and help.
- Responsive behavior, orientation, localization expansion, slow network, offline, and
  partial data.
- Loading, empty, validation, error, permission, success, recovery, and support states.

## Ask

- Is the behavior directly observed, documented, inferred, or untestable from this source?
- Does a polished reference hide accessibility behavior that a screenshot cannot prove?
- What happens when content grows, scripts fail, connectivity drops, or input changes?
- Does the pattern exclude an affected non-user or someone using assistance?
- Which issue is intrinsic to the pattern versus this implementation?

## Record

Do not certify accessibility from appearance. A screenshot can reveal potential contrast,
hierarchy, or target-size concerns but cannot prove semantics or keyboard behavior.
Carry unverified behavior as an unknown into synthesis and later testing.
