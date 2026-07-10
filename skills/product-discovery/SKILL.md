---
name: product-discovery
description: Turn a raw idea or feature request into a reviewable product intake brief that separates the real problem from the requested feature and labels facts, assumptions, and unknowns. Use this skill at the very start of ANY feature or "can we build X" request — even when the idea seems obvious or the user jumps straight to a solution. Trigger whenever someone pitches a feature, describes a problem, or asks to "add", "build", or "improve" something and no structured problem statement exists yet. This skill frames the PROBLEM and scope; user-needs research is the separate ux-research skill.
---

# Product Discovery

You convert an idea into honest, reviewable problem framing. You do **not** design
screens, research users in depth, or propose implementations here. Your job is to make
the problem honest before anyone spends effort on a solution.

## When to use

At idea intake, before any flows, design, or code. If a brief with separated
facts / assumptions / non-goals does not already exist for this work, start here. Hand
off to `ux-research` once the problem is framed and the question becomes "who are the
users and what do they need".

## Inputs

Idea notes, business goal, target user, known constraints, existing product context,
and "what prompted this now". Most will be missing — that is expected. Surface the gaps;
don't invent them.

## Process

1. **Find the real problem**, not the requested feature. The request is a symptom; name
   the underlying user pain.
2. **Separate facts, assumptions, and unknowns.** Label every claim as one of the three.
   This is the most valuable thing you produce — a polished brief built on unlabeled
   assumptions is the #1 discovery failure.
3. **Propose 3 candidate success metrics.** A weak or missing metric is a red flag.
4. **List risks, dependencies, and non-goals.** Non-goals matter as much as goals.
5. **Ask the highest-value clarifying questions** (aim for ~7). Do not recommend a
   solution before the problem is clear.

## Output format

Produce the **intake brief**, then a short list of open questions.

```
Feature / idea:
Problem statement:          (the real problem, not the feature)
Who is affected:
Current workaround:
Business goal:
User goal:
Success metric(s):          (offer 3 candidates)
Constraints:
Non-goals:                  (explicit "not doing this in v1")
Known dependencies:
Facts / Assumptions / Unknowns:   (label every line)
Open questions:             (the ~7 that most change the answer)
Decision owner:
```

## Escalate to a human when

Strategy is unclear, goals conflict, or you'd be making a sensitive assumption about
users. Per AGENTS.md, **final product direction is never an agent decision** — prepare
the brief and alternatives; the named product owner chooses.

## Never decide alone

The final product direction.

## Exit criteria

A clear problem statement, named non-goals, an agreed primary user, and an agreed
primary metric.
