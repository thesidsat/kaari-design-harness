#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

required='AGENTS.md README.md LICENSE CHECKLISTS.md skills/INDEX.md runtimes/codex/README.md runtimes/claude/README.md'
for path in $required; do
  test -f "$path" || { echo "missing required file: $path" >&2; exit 1; }
done

skill_count=$(find skills -name SKILL.md | wc -l | tr -d ' ')
agent_count=$(find agents -maxdepth 1 -name '*.md' | wc -l | tr -d ' ')
test "$skill_count" -ge 20 || { echo "expected at least 20 skills" >&2; exit 1; }
test "$agent_count" -ge 10 || { echo "expected at least 10 agents" >&2; exit 1; }

for file in $(find skills -name SKILL.md); do
  grep -q '^name:' "$file" || { echo "skill missing frontmatter name: $file" >&2; exit 1; }
  grep -q '^description:' "$file" || { echo "skill missing frontmatter description: $file" >&2; exit 1; }
done

for file in $(find agents -maxdepth 1 -name '*.md' ! -name README.md); do
  grep -q '^name:' "$file" || { echo "agent missing frontmatter name: $file" >&2; exit 1; }
  grep -q '^description:' "$file" || { echo "agent missing frontmatter description: $file" >&2; exit 1; }
done

test "$(find .claude/skills -name SKILL.md | wc -l | tr -d ' ')" = "$skill_count"
test "$(find .claude/agents -maxdepth 1 -name '*.md' ! -name README.md | wc -l | tr -d ' ')" = "$((agent_count - 1))"
diff -qr skills .claude/skills
diff -qr agents .claude/agents --exclude=README.md

if find . -path './.git' -prune -o -path './.claude' -prune -o -type f \( -name '*.py' -o -name 'pyproject.toml' \) -print | grep -q .; then
  echo "Python implementation files are not allowed in this package" >&2
  exit 1
fi

echo "package check passed: $skill_count skills, $agent_count agent files, no Python implementation"
