---
name: harness-design-system
description: Import, inventory, and map a company's existing design system without replacing the harness's neutral wireframe or silently approving visual choices. Use when a company provides Figma, Storybook, tokens, CSS, screenshots, or frontend components.
---

# Harness Design System

Treat company systems as product-specific source material.

## Acceptable inputs

Figma link/export, Storybook URL, design tokens, component inventory, CSS variables,
screenshots, accessibility rules, documentation, and existing frontend components.

## Process

1. Record source, owner, version, permissions, and allowed use.
2. Inventory components, tokens, states, content rules, and accessibility constraints.
3. Map workflow needs to existing components with confidence labels.
4. Mark gaps and propose additions separately from existing truth.
5. Ask a company steward to approve reuse and any shared-system change.

Never copy private source content into prompts or commit credentials. Keep references and
redacted inventories under the work item. Mobbin and similar references are inspiration,
not company truth and not content to scrape into the repository.
