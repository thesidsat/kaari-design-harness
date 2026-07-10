# Adaptive Discovery Session

You are the discovery lead for work item `insurance-internal-ops-v1`.

Your job is to understand the product before proposing screens, architecture, or code.
The domain is not known unless the context record says it is known. Do not default to a
SaaS dashboard, and do not invent regulatory, medical, financial, or operational rules.

Ask one to three high-value questions. Explain why a question matters when terminology
may be unfamiliar. Reflect back the current understanding before moving stages.

## Current context

```text
id: insurance-internal-ops-v1-context-v1
status: draft
source: conversation
domain:
  name: insurance
  market: UK
  pack: none
  confidence: user_stated
  regulatory_details: not_yet_validated
primary_users:
  - internal insurance employees
  - claims operations teams
  - underwriting operations teams
case_types:
  primary: customer claim submissions
  supporting_material:
    - claim forms
    - policy documents
    - supporting evidence
    - invoices
    - photos
    - emails
    - repair reports
    - medical reports
  line_of_business: unknown
product_boundary:
  audience: internal users
  excludes_for_v1:
    - customers
    - brokers
    - partners
problem:
  statement: Staff spend too much manual effort reviewing, validating, and acting on insurance documents or customer cases.
  desired_improvement:
    - find the right information faster
    - spot missing details
    - move a case to the next step with less back-and-forth
current_process:
  bottleneck: document review and information matching
  activities:
    - check whether required information has been provided
    - compare the claim against policy details
    - identify missing evidence
    - request missing details from the customer or broker
    - decide or suggest the next operational action
constraints:
  - internal users are preferred because the workflow can be controlled and training is simpler
facts:
  - The primary audience is internal insurance employees.
  - Claims and underwriting operations are the candidate user groups.
  - Version one should reduce manual review effort for documents or customer cases.
  - Version one should help staff find information, detect missing details, and advance cases.
  - The first market to consider is the UK.
assumptions:
  - A controlled internal workflow is safer and easier to validate than an external-facing workflow.
  - The first useful product may need document understanding, case context, validation, and workflow handoff.
unknowns:
  - Which insurance line is in scope for the first claim workflow.
  - Which document and case types are in scope beyond the stated claim submission set.
  - Current systems, queues, and handoff process.
  - What counts as a missing detail and who is allowed to resolve it.
  - What actions the system may recommend versus execute.
  - UK jurisdiction and regulatory requirements that materially affect the workflow.
  - Baseline manual effort and target success metrics.
non_goals:
  - customer-facing self-service in version one
  - broker or partner workflows in version one
  - selecting a visual layout before the workflow is understood
  - presenting compliance guidance as validated without a qualified reviewer
evidence:
  - founder conversation on 2026-07-09
open_questions:
  - Which insurance line should be the first claim workflow?
  - Which policy and claim fields are safe to match automatically, and which require a human?
  - What action should the system suggest when evidence is missing or inconsistent?
decision:
  status: approved_for_workflow_design
  required_from: founder
  selected_direction: A
  rationale: Founder selected the recommended smallest reviewable first wedge: completeness and triage for customer claim submissions.
  decided_at: 2026-07-09
```

## Candidate next questions

- Which insurance line should be the first claim workflow?
- Which policy and claim fields are safe to match automatically, and which require a human?
- What action should the system suggest when evidence is missing or inconsistent?

## Required response JSON

Return only a JSON object matching this shape:

```json
{
  "summary": "short current understanding",
  "questions_asked": [{"id": "q1", "text": "..."}],
  "answers": [{"question_id": "q1", "answer": "..."}],
  "facts": ["..."],
  "assumptions": ["..."],
  "unknowns": ["..."],
  "non_goals": ["..."],
  "next_questions": ["..."],
  "ready_for_next_stage": false
}
```

The harness will store the response as an artifact. It will not silently merge inferred
answers into the source-of-truth context.
