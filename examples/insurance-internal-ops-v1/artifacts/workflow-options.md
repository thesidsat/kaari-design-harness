# Workflow Options — Customer Claim Submissions

These are intentionally different directions. They are options for testing the
harness, not final product decisions.

## Direction A — Completeness and triage gate

### Core idea

When a claim arrives, the system assembles the case, checks whether expected material
is present, highlights missing or unreadable documents, and suggests the next queue or
request for information.

### Primary user task

“Can I quickly determine whether this claim is ready to move forward?”

### Strengths

- narrowest first wedge;
- directly addresses manual chasing and stalled cases;
- easier to evaluate with a before/after completeness decision;
- keeps human judgment at the center.

### Trade-offs

- requires a clear definition of “complete” for one insurance line;
- may create false confidence if document presence is mistaken for evidence quality;
- policy matching remains shallow in the first version.

### Highest-risk step

The system suggests that a case is complete when a critical detail is present but
incorrect, contradictory, or not trustworthy.

### Required states

received, processing, missing information, unreadable document, ready for review,
reviewer override, and failed processing.

## Direction B — Evidence-to-policy matching workbench

### Core idea

The system places claim facts, policy details, and supporting evidence side by side,
showing matched fields, conflicts, and evidence gaps for a reviewer to inspect.

### Primary user task

“Can I understand how this claim relates to the policy without searching across systems?”

### Strengths

- addresses the stated document-review and information-matching bottleneck directly;
- makes provenance and uncertainty visible;
- supports both claims and underwriting-like review patterns later.

### Trade-offs

- broader data and integration scope;
- matching quality is harder to evaluate than document presence;
- high risk of creating an authoritative-looking comparison when sources conflict.

### Highest-risk step

The reviewer trusts a suggested match or conflict without opening the source evidence.

### Required states

matched, partial match, conflict, no source, low-confidence extraction, reviewer
confirmed, reviewer corrected, and source unavailable.

## Direction C — Exception-first case resolution queue

### Core idea

The system prioritizes claims that are blocked, groups the reason for blockage, and
guides staff through the smallest next action needed to unblock each case.

### Primary user task

“Which blocked cases should I resolve next, and what exactly is stopping each one?”

### Strengths

- optimizes operational throughput rather than document processing alone;
- naturally exposes queues, ownership, SLAs, and escalation needs;
- can start with human-entered findings before automating extraction.

### Trade-offs

- needs reliable definitions of priority and blocked status;
- can become a generic operations dashboard if the case model is weak;
- success depends on downstream handoff and ownership data.

### Highest-risk step

The queue prioritizes cases using an incorrect or opaque risk/urgency assumption.

### Required states

blocked, assigned, awaiting customer, awaiting broker, awaiting internal review,
ready to progress, escalated, and resolved.

## Recommendation for first prototype

Prototype **Direction A — Completeness and triage gate** first. It is the smallest
reviewable slice and gives the harness a clean test of document inventory, missing-data
reasoning, reviewer confirmation, and next-action suggestion. Borrow the evidence
provenance and uncertainty behaviors from Direction B, but do not build the full
matching workbench until one insurance line and one claim journey are confirmed.

## Human decision required

Founder selects A, B, or C, or combines them with a stated reason. A claims-operations
reviewer should then validate the candidate workflow and terminology.
