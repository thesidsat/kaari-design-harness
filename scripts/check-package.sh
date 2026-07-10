#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

EXPECTED_MANAGED_FILES=$(mktemp "${TMPDIR:-/tmp}/kaari-expected-managed-files.XXXXXX")
trap 'rm -f "$EXPECTED_MANAGED_FILES"' EXIT HUP INT TERM

required='AGENTS.md README.md LICENSE CHECKLISTS.md skills/INDEX.md runtimes/codex/README.md runtimes/claude/README.md runtimes/claude/managed-names.txt .claude/.kaari-managed-names .claude/.kaari-managed-files scripts/test-runtime-sync.sh'
for path in $required; do
  test -f "$path" || { echo "missing required file: $path" >&2; exit 1; }
done

skill_count=$(find skills -name SKILL.md | wc -l | tr -d ' ')
agent_count=0
for file in agents/*.md; do
  test -f "$file" || continue
  agent_count=$((agent_count + 1))
done
test "$skill_count" -ge 20 || { echo "expected at least 20 skills" >&2; exit 1; }
test "$agent_count" -ge 10 || { echo "expected at least 10 agents" >&2; exit 1; }

find skills -name SKILL.md -exec sh -c '
  for file do
    grep -q "^name:" "$file" || { echo "skill missing frontmatter name: $file" >&2; exit 1; }
    grep -q "^description:" "$file" || { echo "skill missing frontmatter description: $file" >&2; exit 1; }
  done
' sh {} +

for file in agents/*.md; do
  test -f "$file" || continue
  name=$(basename "$file")
  test "$name" != README.md || continue
  grep -q '^name:' "$file" || { echo "agent missing frontmatter name: $file" >&2; exit 1; }
  grep -q '^description:' "$file" || { echo "agent missing frontmatter description: $file" >&2; exit 1; }
  grep -Fqx "agent $name" runtimes/claude/managed-names.txt || {
    echo "Claude ownership manifest omits agent: $name" >&2
    exit 1
  }
done

for directory in skills/*; do
  test -d "$directory" || continue
  name=$(basename "$directory")
  grep -Fqx "skill $name" runtimes/claude/managed-names.txt || {
    echo "Claude ownership manifest omits skill: $name" >&2
    exit 1
  }
done
grep -Fqx 'index INDEX.md' runtimes/claude/managed-names.txt || {
  echo "Claude ownership manifest omits the skill index" >&2
  exit 1
}

while read -r kind name; do
  case "$kind" in
    agent) test -f "agents/$name" || { echo "stale managed agent: $name" >&2; exit 1; } ;;
    skill) test -d "skills/$name" || { echo "stale managed skill: $name" >&2; exit 1; } ;;
    index) test "$name" = INDEX.md || { echo "invalid managed index: $name" >&2; exit 1; } ;;
    *) echo "invalid Claude ownership entry: $kind $name" >&2; exit 1 ;;
  esac
done <runtimes/claude/managed-names.txt

prototype_agent=agents/prototype-builder.md
prototype_skill=skills/harness-prototype-sandbox/SKILL.md
test -f "$prototype_agent" && test -f "$prototype_skill" || {
  echo "prototype evidence requires exactly one agent and one skill" >&2
  exit 1
}
grep -q '^name: prototype-builder$' "$prototype_agent" || {
  echo "prototype-builder agent metadata is invalid" >&2
  exit 1
}
grep -q '^name: harness-prototype-sandbox$' "$prototype_skill" || {
  echo "prototype sandbox skill metadata is invalid" >&2
  exit 1
}
for boundary in 'prototypes/<run-id>/' 'BOOTSTRAP.md' 'PROTOTYPE.md' 'HARNESS-TRACE.md' 'may_advance_lifecycle: false' 'authorizes_deployment: false' 'decision_owner:' 'prototype_risk_tier: low' 'lifecycle_risk_tier:'; do
  grep -Fq "$boundary" "$prototype_skill" || {
    echo "prototype sandbox is missing boundary: $boundary" >&2
    exit 1
  }
done
if grep -q '^    agent: prototype-builder$' skills/harness-orchestrator/references/lifecycle.yaml; then
  echo "prototype-builder must remain outside the canonical lifecycle stages" >&2
  exit 1
fi

cmp -s runtimes/claude/managed-names.txt .claude/.kaari-managed-names || {
  echo "Claude ownership manifest is stale" >&2
  exit 1
}
sh scripts/sync-runtimes.sh --print-managed-files >"$EXPECTED_MANAGED_FILES"
cmp -s "$EXPECTED_MANAGED_FILES" .claude/.kaari-managed-files || {
  echo "Claude managed-file manifest is stale" >&2
  exit 1
}
cmp -s skills/INDEX.md .claude/skills/INDEX.md || {
  echo "Claude skill index mirror differs" >&2
  exit 1
}
find skills -type f -exec sh -c '
  for source do
    destination=".claude/$source"
    test -f "$destination" && cmp -s "$source" "$destination" || {
      echo "runtime skill mirror differs: $source" >&2
      exit 1
    }
  done
' sh {} +
for file in agents/*.md; do
  test -f "$file" || continue
  name=$(basename "$file")
  test "$name" != README.md || continue
  cmp -s "$file" ".claude/agents/$name" || {
    echo "runtime agent mirror differs: $name" >&2
    exit 1
  }
done

if find . -path './.git' -prune -o -path './.claude' -prune -o -type f \( -name '*.py' -o -name 'pyproject.toml' \) -print | grep -q .; then
  echo "Python implementation files are not allowed in this package" >&2
  exit 1
fi

sh skills/harness-orchestrator/scripts/test-control-plane.sh
sh scripts/check-lifecycle-docs.sh
sh scripts/check-lifecycle-routing.sh
sh scripts/test-runtime-sync.sh

echo "package check passed: $skill_count skills, $agent_count agent files, no Python implementation"
