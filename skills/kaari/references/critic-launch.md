# Launching the independent critic

A critic checkpoint is valid only when a distinct runtime task/thread performs it. A role
label or maker-authored review is not independence.

## Launch contract

1. Finish the maker-owned work for the checkpoint and identify the evidence and rendered
   or running surfaces the critic must inspect.
2. Launch a fresh `product-critic` task. Give it the checkpoint, brief, relevant sources and
   decisions, evidence locations, open questions, and the actual surfaces to operate or render.
3. Require the critic to return its runtime-issued task/thread ID, an outcome of `passed`,
   `changes_required`, or `blocked`, and concrete findings.
4. Record the task ID, inspected work, checkpoint, outcome, findings, and result link in the
   run and `REVIEW.md`. Import the result faithfully; do not paraphrase findings away.
5. The maker corrects the work. Any recheck uses a different fresh critic task.

The critic task ID must differ from the maker and from every critic task previously used
for that checkpoint. If the runtime cannot expose a distinct child task/thread ID, the
checkpoint remains blocked. Do not create extra proof records or substitute a maker-authored
review.

## What the critic inspects

- Step 5: research coverage, source applicability, synthesis, and materially different
  product/visual directions.
- Step 7: assumptions, counter-hypotheses, exclusions, permissions, risk, and simpler models.
- Step 11: the actual rendered wireframes, interface-system specimen, and representative
  outputs for every materially different promised class/channel, including intended static
  formats and interactive wide/narrow layouts.
- Step 14: accessibility across the designed workflow and states.
- Step 18: the actual static or interactive deliverables, critical outcomes, intended
  channel/viewport behavior, verification, and corrections. Operate interactive work.
- Step 19: open findings, release evidence, authority, and the mode-specific terminal outcome.

For design quality, answer the six outcome questions in `product-design`. Any “no” means
`changes_required`. Do not substitute self-reported scores or file inspection for direct
visual and behavioral judgment.

## Step-11 mode behavior

Human-gated mode uses one fresh critic review, then the named human makes the readiness
decision. Autonomous mode requires an independent critic pass. If the critic returns
`changes_required`, the maker makes a substantive revision and a different critic task
rechecks; it may pass only if all six outcome questions are “yes” and no critical or major
finding remains open.

## Runtime notes

Use the runtime's supported subagent mechanism. Claude Code may invoke the project
`product-critic` agent explicitly. Codex may spawn the project critic agent and expose the
child task in the app, IDE, or CLI. Provider tool names may differ; the independence rule
does not.
