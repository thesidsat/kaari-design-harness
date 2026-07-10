#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
FLOW="$ROOT/skills/kaari/references/flow.yaml"
ROUTES=$(mktemp "${TMPDIR:-/tmp}/kaari-routes.XXXXXX")
IDS=$(mktemp "${TMPDIR:-/tmp}/kaari-ids.XXXXXX")
EXPECTED=$(mktemp "${TMPDIR:-/tmp}/kaari-expected.XXXXXX")
trap 'rm -f "$ROUTES" "$IDS" "$EXPECTED"' EXIT HUP INT TERM

test -f "$FLOW" || { echo "missing canonical flow: $FLOW" >&2; exit 1; }

test "$(grep -c '^  - id: human_gated$' "$FLOW")" -eq 1 && \
test "$(grep -c '^  - id: autonomous$' "$FLOW")" -eq 1 || {
  echo "canonical flow must declare human_gated and autonomous exactly once" >&2
  exit 1
}
test "$(grep -c '^    decision_checkpoint:' "$FLOW")" -eq 19 || {
  echo "every canonical step must declare one decision_checkpoint" >&2
  exit 1
}
! grep -q '^    human_gate:' "$FLOW" || {
  echo "canonical flow still contains legacy human_gate fields" >&2
  exit 1
}
grep -A9 '^  - order: 11$' "$FLOW" | grep -Fq '    checkpoint: design_readiness_critique' || {
  echo "step 11 must include the design-readiness critique" >&2
  exit 1
}

awk '
function emit() { if (id != "") print id "|" agent "|" skill "|" next_id }
/^  - order:/ { emit(); id=agent=skill=next_id=""; next }
/^    id:/ { id=$0; sub(/^    id:[[:space:]]*/, "", id); next }
/^    agent:/ { agent=$0; sub(/^    agent:[[:space:]]*/, "", agent); next }
/^    skill:/ { skill=$0; sub(/^    skill:[[:space:]]*/, "", skill); next }
/^    next_step:/ { next_id=$0; sub(/^    next_step:[[:space:]]*/, "", next_id); next }
END { emit() }
' "$FLOW" >"$ROUTES"

printf '%s\n' \
  feature_intent context_memory research_plan research_execution research_synthesis \
  ux_model assumption_challenge interaction_model information_architecture \
  annotated_wireframe design_language component_reasoning state_generation accessibility \
  engineering_handoff implementation_environment deployment_planning \
  review_and_evaluation release_decision >"$EXPECTED"

cut -d'|' -f1 "$ROUTES" >"$IDS"
cmp -s "$EXPECTED" "$IDS" || {
  echo "canonical flow does not preserve the required 19-step order" >&2
  exit 1
}

previous_next=
route_count=0
while IFS='|' read -r id agent skill next; do
  test -n "$id" && test -n "$agent" && test -n "$skill" && test -n "$next" || {
    echo "incomplete flow route: $id" >&2
    exit 1
  }
  if test -n "$previous_next"; then
    test "$previous_next" = "$id" || {
      echo "broken transition: expected $previous_next, found $id" >&2
      exit 1
    }
  fi
  agent_file="$ROOT/agents/$agent.md"
  skill_file="$ROOT/skills/$skill/SKILL.md"
  test -f "$agent_file" || { echo "step $id references missing agent: $agent" >&2; exit 1; }
  test -f "$skill_file" || { echo "step $id references missing skill: $skill" >&2; exit 1; }
  grep -Fqx "name: $agent" "$agent_file" || { echo "agent metadata mismatch: $agent" >&2; exit 1; }
  grep -Fqx "name: $skill" "$skill_file" || { echo "skill metadata mismatch: $skill" >&2; exit 1; }
  previous_next=$next
  route_count=$((route_count + 1))
done <"$ROUTES"

test "$route_count" -eq 19 || { echo "expected 19 routes, found $route_count" >&2; exit 1; }
test "$previous_next" = null || { echo "release_decision must terminate the flow" >&2; exit 1; }

test "$(cut -d'|' -f2 "$ROUTES" | sort -u | tr '\n' ' ')" = "product-critic product-maker " || {
  echo "flow must expose exactly product-maker and product-critic" >&2
  exit 1
}
test "$(cut -d'|' -f3 "$ROUTES" | sort -u | tr '\n' ' ')" = \
  "kaari product-build product-design product-research product-review " || {
  echo "flow must route through exactly the five canonical skills" >&2
  exit 1
}

echo "lifecycle routing passed: 19 ordered steps, 2 agents, 5 skills"
