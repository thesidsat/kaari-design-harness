# Information Architecture — Completeness and Triage Gate

Each screen has one primary responsibility. The layout is deliberately low fidelity.

## Screen list

1. **Operations queue** — find incoming, blocked, and ready cases.
2. **Claim case overview** — understand identity, status, source materials, and current
   review progress.
3. **Completeness review** — inspect required information, findings, and evidence sources.
4. **Finding resolution** — confirm, edit, dismiss, or escalate one finding.
5. **Next-action confirmation** — review and confirm a suggested request or handoff.
6. **Activity and evidence history** — inspect who changed what and why.

## Navigation map

```text
Operations queue
└── Claim case overview
    ├── Completeness review
    │   └── Finding resolution
    ├── Next-action confirmation
    └── Activity and evidence history
```

## Low-fidelity wireframes

### Operations queue

```text
[Queue filters] [Search] [Sort]

Case | Status | Missing items | Last activity | Owner | Suggested next step
-----|--------|---------------|---------------|-------|----------------------
...

[Open selected case]
```

States: loading, empty queue, no results, processing, blocked, permission denied, and
error with retry.

### Claim case overview

```text
[Back to queue]  Claim reference       [Status] [Owner]

Customer / policy context     Review progress
Claim summary                 [received]—[processing]—[review]

Documents and evidence        Findings summary
[claim form] [policy] ...     [missing] [conflict] [low confidence]

[Open completeness review]    [View activity]
```

States: case loading, incomplete case context, unavailable policy, sensitive-content
warning, permission-limited view, and case not found.

### Completeness review

```text
[Case header] [Review status]

Expected information          Findings
[✓] Claim form                 [Missing] Repair invoice
[✓] Policy reference           [Conflict] Incident date
[?] Supporting evidence       [Low confidence] Address

Evidence sources              Explanation
[document list]                Why this was flagged + source location

[Resolve finding] [Suggest next action] [Refer]
```

States: processing, no checklist configured, all clear, missing items, conflicting
sources, unreadable document, low confidence, and processing failure.

### Finding resolution

```text
Finding: Repair invoice may be missing
Reason: Expected for this claim type [source/checklist]

Related evidence: [open source] [mark as unreadable] [add document]
Reviewer decision: ( ) confirm ( ) edit ( ) dismiss ( ) refer
Comment: _________________________________

[Save decision] [Cancel]
```

Required behavior: clear focus order, source-linked explanation, no destructive default,
and a confirmation announcement after saving.

### Next-action confirmation

```text
Suggested next action
Reason: Two required items are missing
Proposed action: Request repair invoice and clearer incident photo
Recipient / channel: [reviewer selects]

[Edit request] [Confirm request] [Refer instead] [Cancel]
```

The system must distinguish a draft suggestion from an executed external request.

## Open IA decisions

- Whether the queue is needed in the first prototype or a single-case entry is enough.
- Whether evidence and findings belong on one review surface or separate screens.
- Whether activity history is required for the first test or only a trace artifact.
- The canonical labels for claim readiness and missing information.

