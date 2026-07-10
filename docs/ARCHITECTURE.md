# Architecture

## Design goals

1. **Runtime-neutral:** contracts can be used from Codex, Claude Code, Cursor, a custom
   API agent, or a future local model.
2. **Domain-aware:** sector context is explicit, versioned, and testable.
3. **Artifact-first:** chat is transient; files and trace records are durable.
4. **Human-legible:** a founder can understand why a result was produced.
5. **Composable:** small teams can run six combined roles; large teams can split them.
6. **Safe by default:** no hidden authority, no silent compliance claims, no secret data
   in traces, and no automatic ship decision.

## Core components

### 0. Adaptive discovery conversation

The first runtime is not a form that asks every possible question. It is a bounded,
adaptive interview. The discovery agent identifies the product, user, problem, domain,
constraints, risk, and missing evidence; it asks the next highest-value question and
updates a structured context record after each answer. The conversation ends when the
record meets the minimum contract for the next stage, not when a fixed questionnaire is
exhausted.

### 1. Work-item store

Each request gets a stable work-item ID and a directory containing inputs, artifacts,
reviews, evaluations, and decisions. A minimal layout:

```text
work-items/<id>/
  work-item.yaml
  inputs/
  context/
  artifacts/
  reviews/
  evaluations/
  decisions/
  traces/
```

The store can start as local files. A database is only needed when teams need search,
concurrency, permissions, or hosted collaboration.

### 2. Domain-pack loader

The loader resolves a pack by ID and version, verifies its manifest, exposes its
vocabulary and rules to agents, and records the exact version in every artifact. Packs
must be additive: they specialize the core contracts and cannot weaken safety gates.

### 3. Stage runner

The runner loads stage instructions, relevant prior artifacts, domain context, and the
output schema. It calls one producer agent, then the required reviewers, then validates
the artifact. A stage is closed only when the gate has a valid decision.

### 3a. Agent-team generator

The team is generated from the work item's stage, risk, missing expertise, and selected
runtime. A low-risk idea may need discovery plus implementation; a high-risk workflow
may add domain, security, accessibility, and release reviewers. The generator must
explain why each agent exists, what artifact it owns, and when it can stop. It should
avoid running a fixed swarm when one agent and one reviewer are enough.

### 4. Trace and provenance ledger

Every output records model/runtime, prompt or skill version, input artifact IDs, pack
version, tools used, timestamps, reviewer findings, and human decisions. Redact secrets
and customer data before persistence. A trace makes regressions diagnosable without
pretending that model output is deterministic.

### 5. Evaluator

Evaluators judge artifacts against schema validity, domain rules, acceptance criteria,
state coverage, safety constraints, and task-specific gold/adversarial cases. Scores
are evidence; thresholds and ship decisions remain owned by humans.

## Artifact lifecycle

```text
draft → in_review → changes_requested → approved → superseded
                              ↘ rejected
```

`approved` means the artifact passed its stage gate, not that the product is safe to
ship. Artifacts are immutable after approval; revisions create a new version and link
to the superseded artifact.

## Role model

The original design-to-code pack's specialists map into this wider system:

- Product Discovery and Research
- Domain Steward
- UX / Workflow and Information Architecture
- Design Systems and Component Architecture
- Technical Architecture and Implementation
- Code, Accessibility, Security, and Testing Reviewers
- Evaluation Owner
- Documentation and Release Owner

On a small team, one person may fill several roles, but the artifact and approval
records still name the role being performed. The producer must not silently approve its
own high-risk output.

## Minimal runtime contract

An adapter only needs to implement:

```text
run(stage, context) -> candidate artifact
review(stage, artifact, context) -> findings
evaluate(artifact, checks, context) -> evaluation report
```

The adapter must return structured output, not only prose. Human review can be a CLI
prompt, a pull request, or a web UI as long as the decision is written back to the
work-item store.

## Security and privacy baseline

- Keep secrets outside artifacts and prompts whenever possible.
- Classify data before sending it to a model or external tool.
- Support redaction hooks and a no-persistence mode.
- Record tool calls and permission scope in traces.
- Treat generated code and domain advice as untrusted until reviewed.
- Add threat modeling and incident response to high-risk domain packs.
