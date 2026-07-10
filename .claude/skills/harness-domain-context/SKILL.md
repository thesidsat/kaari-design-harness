---
name: harness-domain-context
description: Build or review an optional domain pack after discovery. Use when a product needs domain vocabulary, roles, lifecycle, exceptions, jurisdictional context, or adversarial examples.
---

# Harness Domain Context

Treat a domain pack as a reviewed overlay, never as the default worldview.

## Pack contents

- canonical objects and vocabulary;
- actors, permissions, and trust boundaries;
- lifecycle states and transitions;
- common workflows and exception paths;
- jurisdictions and evidence sources;
- forbidden assumptions and unsafe shortcuts;
- synthetic gold, adversarial, and boundary examples;
- named steward, version, confidence, and unsupported cases.

## Rules

Separate sourced domain facts from company policy, expert judgment, and model inference.
Route disputed or high-impact rules to a domain steward. Do not describe a pack as legal,
medical, financial, regulatory, or safety certification.

## Output

Create or review `domain-pack/manifest.yaml`, `artifacts/domain-model.yaml`, and a
domain review log. Keep the pack removable from the core work item.
