# Flow Specification — Completeness and Triage Gate

## Purpose

Help claims operations staff determine whether an incoming customer claim submission
has enough usable information to move forward, identify what is missing or unreliable,
and suggest the next operational action for a human to confirm.

## Primary user task

“Review this incoming claim, understand whether it is ready to progress, and take the
smallest safe next step.”

## Non-automated boundary

The system may organize information, identify possible gaps, explain why it flagged them,
and suggest an action. A human reviewer must confirm findings and any outward-facing
request or case transition. The first prototype must not decide coverage, liability,
claim value, fraud, medical validity, or settlement outcome.

## Main flow

1. **Receive case** — a new claim case enters the operations queue.
2. **Assemble case** — the system groups the claim form, policy reference, available
   evidence, correspondence, and processing status.
3. **Process materials** — each document is marked as usable, unreadable, unsupported,
   duplicate, or still processing.
4. **Check expected information** — the system compares available information with the
   configured checklist for the chosen insurance line and claim type. If the line or
   checklist is unknown, it must say so and ask for human configuration.
5. **Show findings** — missing, conflicting, or low-confidence information is presented
   with source references and an explanation of the finding.
6. **Reviewer confirms or edits** — the reviewer accepts, edits, dismisses, or marks a
   finding as requiring specialist review.
7. **Suggest next action** — the system proposes one or more next actions, such as
   request specific information, route to a specialist queue, or mark ready for the
   next review step.
8. **Human confirms action** — the reviewer edits the message or action if needed and
   confirms it. The action is recorded with actor, timestamp, evidence, and rationale.
9. **Update case** — the case moves to the selected operational state or remains blocked
   with a clear reason.

## Exception paths

| Situation | Required behavior |
|---|---|
| Document unreadable | Show the document, reason, and retry/request options; never treat it as complete. |
| Document type unknown | Ask the reviewer to classify or route it; do not silently discard it. |
| Required information missing | Explain the missing item, source checklist, and suggested request. |
| Sources conflict | Show both sources side by side and require human resolution or escalation. |
| Low extraction confidence | Show uncertainty and source location; require confirmation. |
| Policy unavailable | Mark policy context unavailable; do not infer coverage or completeness. |
| Duplicate document | Explain the suspected duplicate and allow reviewer confirmation. |
| Permission denied | Explain what cannot be accessed and route to an authorized role. |
| Processing failure | Preserve the case, show retry/status, and provide a manual fallback. |
| External request rejected | Keep the case state unchanged and record the rejection reason. |

## State matrix

| State | Reviewer goal | Allowed transitions |
|---|---|---|
| Received | Open and understand the case | Processing, manual review |
| Processing | Wait, retry, or continue with available material | Completeness review, processing failure |
| Completeness review | Inspect findings and sources | Awaiting information, ready for review, referred |
| Awaiting information | Confirm what must be requested | Request confirmed, reviewer override, referred |
| Ready for review | Hand off with evidence and unresolved items visible | Next operational step, referred |
| Referred | Send to a human specialist with reason | Specialist review, returned for information |
| Processing failure | Recover or use manual path | Retry, manual review, referred |

## Terminology questions to resolve

- What is the canonical term for a case that has enough information to progress?
- Is “completeness” different from “eligibility,” “coverage,” or “assessment readiness”?
- What should the product call a missing item when it is actually unavailable or unreadable?
- Which actions are “suggestions” versus “requests” versus “case transitions”?

## Approval required

Founder approves the flow direction and claims-operations/domain reviewer validates the
workflow language before screen planning proceeds.

