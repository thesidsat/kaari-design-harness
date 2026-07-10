#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

required='AGENTS.md README.md LICENSE CHECKLISTS.md docs/MIGRATION-v2-to-v3.md skills/INDEX.md agents/product-maker.md agents/product-critic.md skills/kaari/SKILL.md skills/product-research/SKILL.md skills/product-design/SKILL.md skills/product-build/SKILL.md skills/product-review/SKILL.md runtimes/codex/README.md runtimes/claude/README.md runtimes/claude/managed-names.txt .claude/.kaari-managed-names .claude/.kaari-managed-files scripts/test-runtime-sync.sh'
for path in $required; do
  test -f "$path" || { echo "missing required file: $path" >&2; exit 1; }
done

skill_count=$(find skills -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l | tr -d ' ')
agent_count=$(find agents -maxdepth 1 -type f -name '*.md' ! -name README.md | wc -l | tr -d ' ')
test "$skill_count" -eq 5 || { echo "expected exactly 5 skills, found $skill_count" >&2; exit 1; }
test "$agent_count" -eq 2 || { echo "expected exactly 2 agents, found $agent_count" >&2; exit 1; }

for expected in kaari product-build product-design product-research product-review; do
  test -f "skills/$expected/SKILL.md" || { echo "missing canonical skill: $expected" >&2; exit 1; }
done
for directory in skills/*; do
  test -d "$directory" || continue
  name=$(basename "$directory")
  test -f "$directory/SKILL.md" || { echo "non-skill directory exposed under skills/: $name" >&2; exit 1; }
done

find skills -name SKILL.md -exec sh -c '
  for file do
    name=$(basename "$(dirname "$file")")
    grep -Fqx "name: $name" "$file" || { echo "skill name mismatch: $file" >&2; exit 1; }
    grep -q "^description: ." "$file" || { echo "skill missing description: $file" >&2; exit 1; }
    ! grep -q "TODO" "$file" || { echo "unfinished scaffold in skill: $file" >&2; exit 1; }
  done
' sh {} +

for file in agents/product-maker.md agents/product-critic.md; do
  name=$(basename "$file" .md)
  grep -Fqx "name: $name" "$file" || { echo "agent name mismatch: $file" >&2; exit 1; }
  grep -q '^description: .' "$file" || { echo "agent missing description: $file" >&2; exit 1; }
done

research_files='skills/product-research/references/research-plan.md skills/product-research/references/research-tracks.md skills/product-research/references/browser-source-protocol.md skills/product-research/references/design-reference-browser.md skills/product-research/references/design-lens-workflow.md skills/product-research/references/design-lens-structure-content.md skills/product-research/references/design-lens-visual-language.md skills/product-research/references/design-lens-accessibility-resilience.md skills/product-research/references/design-lens-interface-system.md skills/product-research/references/synthesis-and-human-gate.md skills/product-research/assets/RESEARCH.md skills/product-research/assets/SOURCES.yaml skills/product-research/scripts/check-sources.sh'
for path in $research_files; do
  test -s "$path" || { echo "research suite missing substantive file: $path" >&2; exit 1; }
done

example_files='examples/README.md examples/insurance-internal-ops-v1/work-item.yaml examples/insurance-internal-ops-v1/prototype/README.md examples/insurance-internal-ops-v1/prototype/index.html examples/insurance-internal-ops-v1/prototype/styles.css examples/insurance-internal-ops-v1/prototype/app.js examples/insurance-internal-ops-v1/prototype/preview.png'
for path in $example_files; do
  test -s "$path" || { echo "example is missing a runnable or reviewable file: $path" >&2; exit 1; }
done
grep -Fqx 'current_flow_valid: false' examples/insurance-internal-ops-v1/work-item.yaml || {
  echo "legacy example must not claim current-flow validity" >&2; exit 1;
}
grep -Fq 'does **not** demonstrate completion' examples/README.md || {
  echo "example boundary does not disclose missing v2 research evidence" >&2; exit 1;
}
if grep -R -E '-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----|sk-[A-Za-z0-9]{20,}' examples >/dev/null 2>&1; then
  echo "example tree appears to contain a private key or API credential" >&2
  exit 1
fi

grep -Fqx 'agent product-critic.md' runtimes/claude/managed-names.txt
grep -Fqx 'agent product-maker.md' runtimes/claude/managed-names.txt
for skill in kaari product-build product-design product-research product-review; do
  grep -Fqx "skill $skill" runtimes/claude/managed-names.txt || {
    echo "Claude manifest omits skill: $skill" >&2
    exit 1
  }
done
test "$(wc -l <runtimes/claude/managed-names.txt | tr -d ' ')" -eq 8 || {
  echo "Claude manifest must contain only 2 agents, 5 skills, and the index" >&2
  exit 1
}

EXPECTED_MANAGED_FILES=$(mktemp "${TMPDIR:-/tmp}/kaari-expected-managed-files.XXXXXX")
trap 'rm -f "$EXPECTED_MANAGED_FILES"' EXIT HUP INT TERM
sh scripts/sync-runtimes.sh --print-managed-files >"$EXPECTED_MANAGED_FILES"
cmp -s runtimes/claude/managed-names.txt .claude/.kaari-managed-names || {
  echo "Claude ownership manifest is stale" >&2; exit 1;
}
cmp -s "$EXPECTED_MANAGED_FILES" .claude/.kaari-managed-files || {
  echo "Claude managed-file manifest is stale" >&2; exit 1;
}
while IFS= read -r path; do
  if test ! -f ".claude/$path" || ! cmp -s "$path" ".claude/$path"; then
    echo "Claude mirror differs: $path" >&2; exit 1;
  fi
done <"$EXPECTED_MANAGED_FILES"

if find . -path './.git' -prune -o -path './.claude' -prune -o -type f \
  \( -name '*.py' -o -name pyproject.toml \) -print | grep -q .; then
  echo "Python implementation files are not allowed in this package" >&2
  exit 1
fi

sh skills/kaari/scripts/test-flow.sh
sh scripts/check-lifecycle-routing.sh
sh scripts/check-lifecycle-docs.sh
sh scripts/test-runtime-sync.sh

echo "package check passed: 5 skills, 2 agents, 19 ordered steps, six-track research and design-substance suite, no Python"
