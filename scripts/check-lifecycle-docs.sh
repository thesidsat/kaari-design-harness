#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)

for file in README.md skills/INDEX.md docs/PRODUCT-DESIGN-FLOW.md; do
  test -f "$ROOT/$file" || { echo "missing lifecycle documentation: $file" >&2; exit 1; }
  grep -q 'skills/harness-orchestrator/references/lifecycle.yaml' "$ROOT/$file" || {
    echo "$file does not identify the canonical lifecycle registry" >&2
    exit 1
  }
done

for file in AGENTS.md agents/harness-orchestrator.md; do
  test -f "$ROOT/$file" || { echo "missing lifecycle documentation: $file" >&2; exit 1; }
  grep -q 'references/lifecycle.yaml' "$ROOT/$file" || {
    echo "$file does not resolve the lifecycle registry from the orchestrator skill" >&2
    exit 1
  }
done

if grep -q 'transitions are in `skills/harness-orchestrator' "$ROOT/agents/harness-orchestrator.md"; then
  echo "orchestrator agent assumes a project-root skill installation" >&2
  exit 1
fi

if grep -q 'The complete flow is:' "$ROOT/agents/harness-orchestrator.md"; then
  echo "orchestrator agent must not duplicate lifecycle ordering" >&2
  exit 1
fi

echo "lifecycle documentation check passed: routing points to the canonical registry"
