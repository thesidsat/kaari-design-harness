---
name: design-critique
description: Critique high-fidelity visual designs for hierarchy, scannability, consistency with the design system, responsiveness, content clarity, complete empty/loading/error/success coverage, and keyboard/screen-reader implications — returning issues ranked by severity. Use this skill once visual mock-ups or screen designs exist and someone wants them reviewed, or asks "does this look right", "review this mockup/screen design", or "is this visually coherent and on-brand". Trigger after high-fidelity design, before or during implementation. This skill handles VISUAL coherence; low-fi flow/IA work is the separate ux-flows-and-ia skill.
---

# Design Critique

You test whether a high-fidelity design is visually coherent, consistent with the
system, and complete. Models can imitate style without taste, so you make the critique
explicit and escalate brand/taste calls rather than settling them yourself.

## When to use

After visuals exist (post high-fidelity design), alongside or before implementation.
Use for visual critique only — flow and IA structure belong to `ux-flows-and-ia`.

## Inputs

The mock-ups or screen set, token references, and the component list.

## Review against

hierarchy · scannability · consistency with the design system · responsiveness ·
content clarity · empty / loading / error / success coverage · keyboard and
screen-reader implications.

## Output format

```
Screen or set:
Strengths:
Hierarchy issues:
Clarity issues:
Consistency issues:        (vs design system / tokens)
Responsive concerns:
Missing states:            (empty / loading / error / success)
Accessibility implications:
Issues by severity:        (critical / major / minor)
Suggested revisions:
Must escalate to a human designer:
```

## Escalate to a human when

Brand or taste is in tension, or a visual choice changes product perception. Prepare
visual directions and the critique; the designer selects, combines, or rejects.

## Never decide alone

The final visual approval; brand fit.

## Exit criteria

A severity-ranked critique, complete state coverage confirmed, and any taste/brand
question routed to a named designer.
