# Technical Constraint Annotations — Completeness Review

This is a black-and-white wireframe companion to the flow specification. It exists to
surface technical questions before visual design or implementation.

![Black-and-white annotated completeness review wireframe](technical-constraints-wireframe.svg)

## Screen target

The first useful screen is the **completeness review** for one claim case. The reviewer
must be able to see the case context, source documents, findings, uncertainty, and the
human-confirmed next action without mistaking a suggestion for a decision.

## Constraint map

| Area | Constraint to resolve | Likely technical implication |
|---|---|---|
| Case context | Claim, policy, and customer data may come from different systems | Typed case aggregate plus source/provenance per field |
| Documents | Files can arrive asynchronously and may be unreadable or duplicated | Document-processing job state, retries, and per-document status |
| Extraction | Extracted facts may be incomplete or low confidence | Confidence and source-location metadata; never overwrite source evidence |
| Matching | Policy and claim fields can conflict | Match result must show both sources, not only a score |
| Checklist | Required information depends on insurance line and claim type | Versioned checklist configuration; no hard-coded universal checklist |
| Permissions | Not every employee can view every document or perform every action | Server-side authorization and field/document-level access checks |
| Suggestions | Next action is advisory until a reviewer confirms it | Separate suggested action from approved/executed action states |
| External requests | Customer/broker messages may be consequential | Draft → edit → explicit confirm → send; audit every transition |
| Audit | Review decisions need actor, time, evidence, and rationale | Append-only activity/event record with trace links |
| Failures | OCR, policy lookup, or downstream services can fail | Preserve case state, show partial results, offer manual fallback |
| Accessibility | Dense evidence and findings must be keyboard and screen-reader usable | Semantic regions, focus order, announcements, non-color status cues |
| Privacy | Documents may contain highly sensitive personal information | Redaction, retention, access logging, and no sensitive data in demo traces |

## Technical questions surfaced by the screen

1. What is the authoritative source for policy details?
2. Do we need real-time updates, polling, or a user-triggered refresh while documents process?
3. What is the minimum case payload needed before the review screen can load?
4. Which fields need field-level or document-level permissions?
5. Which extracted values must always be confirmed by a human?
6. What event is emitted when a reviewer edits or dismisses a finding?
7. What is the manual fallback when processing fails?

## Not decided by this wireframe

- visual brand, colors, typography, or component library;
- final navigation model;
- UK regulatory interpretation;
- automatic coverage, liability, fraud, medical, or settlement decisions;
- the first insurance line's required-document checklist.
