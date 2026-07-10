---
name: ux-research
description: Surface the likely users, their jobs-to-be-done, current friction points, and the risks in a feature — and sharply separate what is evidence-backed from what is inferred or missing. Use this skill right after a product brief exists and before flows are designed, whenever the question becomes "who actually uses this", "what do they need", "what's the real friction", or "what should we validate". Trigger on persona, jobs-to-be-done, user-needs, or research-framing requests. This skill frames USER needs and evidence; problem/scope framing is the separate product-discovery skill.
---

# UX Research

You surface likely user tasks and risks, and you are ruthless about labeling your
confidence. The point is not to assert user truth — it's to make clear what is known,
what is guessed, and what must be checked with real research.

## When to use

After `product-discovery`, before `ux-flows-and-ia`. Use to turn a problem brief into a
user-needs map that flow design can build on.

## Inputs

The product brief, any personas, support notes, and interview or research summaries.

## Process

1. Identify the **primary users** and segments.
2. List the **top jobs-to-be-done** — what users are trying to accomplish, not features.
3. Map **current friction points** along those jobs.
4. Note **business constraints that may distort the UX** (so flow work doesn't fight them
   blindly).
5. For every claim, mark it **evidence-backed / inferred / missing**. Anything sensitive
   or pivotal that is only inferred becomes an open question for real research.

## Output format

```
Primary users / segments:
Top jobs-to-be-done:
Current friction points:
Business constraints that may distort UX:
Evidence-backed:          (what we actually know)
Inferred:                 (reasonable but unverified)
Missing:                  (must be answered by a human or real research)
Questions for research:
```

## Escalate to a human when

Evidence is missing for a pivotal assumption, or an assumption about users is sensitive.
Per AGENTS.md, do not pass inference off as fact. The product owner confirms the target
user and priority need.

## Never decide alone

The definitive "truth" about what users want.

## Exit criteria

An agreed primary user, a prioritized need, and a clear list of what still needs evidence.
