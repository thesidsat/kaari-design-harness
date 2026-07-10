#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
REGISTRY="$ROOT/skills/harness-orchestrator/references/lifecycle.yaml"
ROUTES=$(mktemp "${TMPDIR:-/tmp}/kaari-routes.XXXXXX")
trap 'rm -f "$ROUTES"' EXIT HUP INT TERM

awk '
function clean(value) {
  sub(/^[[:space:]]+/, "", value)
  sub(/[[:space:]]+$/, "", value)
  if (substr(value, 1, 1) == "\"") value = substr(value, 2, length(value) - 2)
  return value
}
function emit() {
  if (id != "") print id "|" agent "|" skill
}
/^  - order:/ { emit(); id = agent = skill = ""; next }
/^    id:/ { value = $0; sub(/^    id:[[:space:]]*/, "", value); id = clean(value); next }
/^    agent:/ { value = $0; sub(/^    agent:[[:space:]]*/, "", value); agent = clean(value); next }
/^    skill:/ { value = $0; sub(/^    skill:[[:space:]]*/, "", value); skill = clean(value); next }
END { emit() }
' "$REGISTRY" >"$ROUTES"

route_count=0
while IFS='|' read -r stage agent skill; do
  test -n "$stage" && test -n "$agent" && test -n "$skill" || {
    echo "incomplete lifecycle route: $stage" >&2
    exit 1
  }
  agent_file="$ROOT/agents/$agent.md"
  skill_file="$ROOT/skills/$skill/SKILL.md"
  test -f "$agent_file" || { echo "stage $stage references missing agent: $agent" >&2; exit 1; }
  test -f "$skill_file" || { echo "stage $stage references missing skill: $skill" >&2; exit 1; }
  grep -q "^name: $agent$" "$agent_file" || {
    echo "agent metadata does not resolve route $agent for stage $stage" >&2
    exit 1
  }
  grep -q "^name: $skill$" "$skill_file" || {
    echo "skill metadata does not resolve route $skill for stage $stage" >&2
    exit 1
  }
  route_count=$((route_count + 1))
done <"$ROUTES"

test "$route_count" -eq 19 || { echo "expected 19 resolvable lifecycle routes, found $route_count" >&2; exit 1; }
echo "lifecycle routing check passed: 19 stages resolve to installed agent and skill IDs"
