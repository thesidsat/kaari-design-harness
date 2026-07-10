# Domain Packs

A domain pack is an optional, small, versioned body of context and tests that makes the
harness more specific to a sector or workflow without contaminating the core runtime.
The model discovers the product and domain first; a pack is never a prerequisite for
starting a work item.

## Pack contract

Every pack should include:

```text
pack/
  manifest.yaml
  README.md
  vocabulary.yaml
  roles-and-permissions.yaml
  objects-and-lifecycles.yaml
  workflows/
  constraints/
  examples/
  evaluations/
  CHANGELOG.md
```

### Required content

- **Scope:** what the pack covers and what it explicitly does not cover.
- **Audience:** intended builders and domain experts.
- **Vocabulary:** canonical terms, aliases to avoid, and unresolved synonyms.
- **Roles and permissions:** actors, authority boundaries, separation-of-duty rules.
- **Objects and lifecycles:** entities, states, transitions, invariants, and recovery.
- **Workflows:** happy path, exception path, escalation, reversal, and audit trail.
- **Constraints:** privacy, security, accessibility, jurisdiction, safety, and content.
- **Examples:** realistic positive examples and deliberately bad/generic examples.
- **Evaluations:** tests that distinguish domain-correct work from plausible-looking work.
- **Provenance:** source references, review date, steward, and confidence per rule.

## Confidence levels

Every domain rule is labeled:

- `normative`: backed by a maintained policy, standard, or explicitly approved product rule;
- `evidence-backed`: supported by research or observed practice;
- `inferred`: useful working hypothesis that must not be presented as fact;
- `unknown`: a question that blocks a safe decision.

For regulated sectors, include jurisdiction and effective date. Never describe the pack
as legal, medical, financial, or safety certification.

## Anti-generic quality bar

A pack is not ready when it only adds colors, logos, nouns, or a list of screens. It
must change decisions. A reviewer should be able to point to at least five outputs that
would be wrong under a generic SaaS prompt but correct under this domain pack, such as:

- a meaningful role and permission boundary;
- a domain-specific lifecycle or exception;
- a high-risk confirmation or recovery pattern;
- a sector-specific content or terminology rule;
- a traceable audit, evidence, or handoff requirement.

## Pack strategy

Do not make a pack the first milestone. First prove that the core can discover and
model unfamiliar products without bias. When users later need a pack, start with one
domain where there is deep access to real workflows and review. Add more only when the
pack contract, evaluation suite, and maintenance ownership are working. Do not launch
ten shallow packs; depth, reviewability, and maintainer confidence are the adoption
advantage.

## Pack review

Before publication, require:

- a domain steward who owns updates;
- an independent reviewer with domain competence;
- a technical reviewer for schema and safety behavior;
- adversarial examples that expose generic output;
- a change log and versioning policy;
- explicit unsupported cases and escalation points.
