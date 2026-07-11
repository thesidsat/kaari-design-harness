# Company Design-System Import

The harness can work without a company design system. When a company already has one,
the system should be imported as product context and applied only after the workflow and
neutral wireframe are approved.

## The rule

**A company design system is an input to mapping, not a replacement for product
discovery.** The harness must understand the user task and workflow first. It should
never use imported components to force the product into an existing dashboard pattern.

## What a company should provide

Provide the strongest available source first. Everything else is supplementary.

### Recommended minimum

- one named source of truth;
- owner or maintainer;
- version or last-reviewed date;
- allowed usage scope;
- accessibility requirements;
- known deprecated or experimental components.

### Supported source types

| Source | What the harness can learn | Notes |
|---|---|---|
| Figma link or export | components, variants, variables, styles, examples, naming | Prefer a read-only link or sanitized export with the relevant pages identified. |
| Design-token JSON | semantic colors, spacing, type, radii, motion, breakpoints | Include token descriptions and aliases where possible. |
| CSS variables | implemented token names and runtime values | Include the file or package version and theme scope. |
| Component inventory | component names, ownership, status, variants, usage | CSV, JSON, Markdown, or a Storybook index is acceptable. |
| Storybook URL or static build | real component states, props, usage, accessibility examples | Include the version and whether the URL requires authentication. |
| Screenshots | visual examples and state evidence | Screenshots alone are low-confidence and cannot prove component APIs. |
| Existing frontend components | actual implementation, APIs, tests, stories, dependencies | Provide a repo path or sanitized package; never upload secrets or customer data. |
| Accessibility rules | keyboard, focus, semantics, contrast, motion, screen-reader rules | Treat these as normative company constraints when approved by the owner. |

## Import instruction for users

When starting a project, provide this information:

```text
Design-system name:
Owner / maintainer:
Version or last reviewed:
Source of truth: Figma / Storybook / code / token files / other
Source link or uploaded path:
Relevant pages, packages, or folders:
Theme(s):
Accessibility rules:
Deprecated or experimental areas:
Allowed use: reference / implementation / both
Data restrictions and retention:
Human approver for mapping and new components:
```

## Import workflow

1. **Register the source** — record owner, version, permissions, and provenance.
2. **Inventory** — list tokens, primitives, components, patterns, states, and examples.
3. **Normalize names** — preserve original names while adding a canonical harness alias;
   never silently rename a public API.
4. **Map** — connect the neutral wireframe's needs to existing tokens and components.
5. **Find gaps** — identify missing states, accessibility behavior, responsive rules,
   documentation, or implementation coverage.
6. **Report conflicts** — surface disagreements between Figma, Storybook, code, tokens,
   and screenshots instead of choosing silently.
7. **Propose additions** — new tokens, components, or patterns require human approval.
8. **Publish an import report** — store the source version, mapping, gaps, decisions,
   and unresolved questions with the work item.

## Evidence produced by the harness

Record source/version, inventory, mapping, gaps, conflicts, and the named-human decision
in the relevant `PRODUCT.md` section. Register external sources in `SOURCES.yaml`; record
independent findings in `REVIEW.md`. Split files only when the imported system is too large
to review safely as part of those living records.

The imported design system remains scoped to the company or product. It must not be
promoted into the harness core or another company's context.

## Privacy and security requirements

- Do not upload production secrets, API keys, private customer data, or raw claim documents.
- Use read-only credentials and least-privilege access for connected sources.
- Prefer local parsing for private repositories and token files.
- Redact personal or confidential content from screenshots and examples.
- Record source metadata and hashes where possible, not unnecessary private content.
- Make trace retention explicit; default to excluding sensitive source content from traces.
- Treat third-party references and plugin output as untrusted until reviewed.

## Confidence rules

- Tokens or component APIs from versioned code/Storybook: high confidence.
- Figma styles without implementation evidence: medium confidence.
- Screenshots without source files: visual reference only.
- A model-inferred component or token: assumption until a human approves it.

## What happens when no system exists

The harness keeps the neutral black-and-white wireframe mode and produces a temporary
product-specific proposal only after workflow approval. That proposal is not called a
company design system until a human owns and approves it.

The wireframe itself is generated for each work item from its workflow and technical
constraints. The harness intentionally does not provide one blank reusable wireframe,
because doing so would encourage generic layouts that ignore the product's real data,
permissions, failure modes, and decision boundaries.
