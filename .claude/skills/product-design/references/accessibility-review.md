# Accessibility Review

The independent `product-critic` owns step 14. Audit the actual UX model, interaction model,
IA, wireframes, design language, component contracts, and state fixtures against the
project's current accessibility target. Treat planned behavior as unverified until it can
be exercised in an implementation.

## Review surfaces

Check at minimum:

- semantic structure, headings, landmarks, names, roles, values, and reading order;
- keyboard-only operation, focus order, visible focus, focus restoration, and no traps;
- pointer, touch, target sizing, drag alternatives, and non-precision input;
- zoom, text resizing, reflow, orientation, narrow viewports, overflow, and long content;
- contrast, non-color cues, high-contrast modes, and disabled/read-only distinctions;
- labels, instructions, validation, errors, status announcements, time limits, and recovery;
- motion, animation, flashing, autoplay, and reduced-motion behavior;
- images, icons, charts, tables, audio, video, and equivalent access to their meaning;
- cognitive load, plain language, consistency, interruption, destructive actions, and help;
- authentication, permissions, privacy, and support paths that do not exclude disabled users;
- loading, empty, failure, success, stale, offline, and partial states; and
- responsive changes that alter order, meaning, action availability, or focus behavior.

Use the applicable current standard, platform guidance, and domain constraints. Cite the
criterion or user need behind each finding. Static artifacts can establish intent but
cannot prove runtime semantics, assistive-technology behavior, contrast, or input support;
carry those items forward as explicit implementation tests.

## Record findings

For each finding, record severity, affected user and flow, evidence, applicable criterion,
recommended outcome, owner, status, and whether it is design-blocking or requires later
runtime verification. Critical and major findings block engineering handoff unless a named
human explicitly accepts the risk with rationale; autonomous mode must resolve or descope
it. Legal or policy obligations cannot be waived by the harness. If the correction
materially changes the step-11 wireframes or interface system, reopen design readiness.

The critic must not silently repair findings, review its own design, or substitute a
checklist pass for task-level testing. The maker revises the design and links each change
to the finding.

Completion evidence: reviewed surfaces and viewports, finding log, maker responses,
unverified runtime tests handed to engineering, and resolved or recorded decisions.
