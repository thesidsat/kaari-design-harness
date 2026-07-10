#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
CANONICAL='skills/kaari/references/flow.yaml'

for file in AGENTS.md README.md skills/INDEX.md docs/ARCHITECTURE.md docs/PRODUCT-DESIGN-FLOW.md; do
  test -f "$ROOT/$file" || { echo "missing architecture documentation: $file" >&2; exit 1; }
  grep -Fq "$CANONICAL" "$ROOT/$file" || {
    echo "$file does not identify the canonical Kaari flow" >&2
    exit 1
  }
done

for removed in harness-orchestrator prototype-builder harness-prototype-sandbox; do
  if grep -Fq "$removed" "$ROOT/AGENTS.md" "$ROOT/README.md" "$ROOT/skills/INDEX.md" \
    "$ROOT/docs/ARCHITECTURE.md" "$ROOT/docs/PRODUCT-DESIGN-FLOW.md"; then
    echo "core documentation still exposes retired surface: $removed" >&2
    exit 1
  fi
done

if ! grep -Fq '16a' "$ROOT/docs/PRODUCT-DESIGN-FLOW.md" || \
   ! grep -Fq '16b' "$ROOT/docs/PRODUCT-DESIGN-FLOW.md"; then
  echo "product flow must make implementation inside step 16 explicit" >&2
  exit 1
fi

for term in autonomous interface-system 'wide/narrow'; do
  if ! grep -Fq "$term" "$ROOT/AGENTS.md" || ! grep -Fq "$term" "$ROOT/README.md" || \
     ! grep -Fq "$term" "$ROOT/docs/PRODUCT-DESIGN-FLOW.md"; then
    echo "core lifecycle documentation is missing $term" >&2
    exit 1
  fi
done

echo "lifecycle documentation passed: one flow, switchable modes, design substance, no retired surfaces, implementation explicit"
