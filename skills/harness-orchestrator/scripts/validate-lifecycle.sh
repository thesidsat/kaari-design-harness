#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH='' cd "$(dirname "$0")" && pwd)
SKILL_ROOT=$(CDPATH='' cd "$SCRIPT_DIR/.." && pwd)
REGISTRY=${1:-"$SKILL_ROOT/references/lifecycle.yaml"}

test -f "$REGISTRY" || { echo "missing lifecycle registry: $REGISTRY" >&2; exit 1; }
test -f "$SKILL_ROOT/references/lifecycle.schema.json" || {
  echo "missing lifecycle schema" >&2
  exit 1
}
test -f "$SKILL_ROOT/references/gate-decision.schema.json" || {
  echo "missing gate-decision schema" >&2
  exit 1
}
test -f "$SKILL_ROOT/references/work-item-state.schema.json" || {
  echo "missing work-item-state schema" >&2
  exit 1
}
test -f "$SKILL_ROOT/references/control-plane.md" || {
  echo "missing control-plane contract" >&2
  exit 1
}

if ! validation_output=$(awk '
function report(message) {
  print "lifecycle validation: " message
  failed = 1
}
function trim(value) {
  sub(/^[[:space:]]+/, "", value)
  sub(/[[:space:]]+$/, "", value)
  return value
}
function scalar(value, label, first, last) {
  value = trim(value)
  first = substr(value, 1, 1)
  last = substr(value, length(value), 1)
  if (first == "\"") {
    if (last != "\"" || length(value) < 2) {
      report(label " has an unterminated quoted scalar")
      return value
    }
    value = substr(value, 2, length(value) - 2)
  } else if (last == "\"") {
    report(label " has an unmatched quote")
  }
  return value
}
function is_uint(value) {
  return value ~ /^[0-9]+$/
}
function is_semver(value, parts, count, i) {
  count = split(value, parts, ".")
  if (count != 3) return 0
  for (i = 1; i <= 3; i++) if (!is_uint(parts[i])) return 0
  return 1
}
function safe_path(value, parts, count, i) {
  if (value == "" || substr(value, 1, 1) == "/") return 0
  if (value !~ /^[a-z0-9_][a-z0-9_.\/-]*$/) return 0
  count = split(value, parts, "/")
  for (i = 1; i <= count; i++) if (parts[i] == "." || parts[i] == ".." || parts[i] == "") return 0
  return 1
}
function valid_csv(value, kind, parts, count, i) {
  if (value == "" || value ~ /(^,|,$|,,)/) return 0
  count = split(value, parts, ",")
  for (i = 1; i <= count; i++) {
    if (kind == "path" && !safe_path(parts[i])) return 0
    if (kind == "token" && parts[i] !~ /^[a-z][a-z0-9_]*$/) return 0
  }
  return 1
}
function has_token(value, wanted, parts, count, i) {
  count = split(value, parts, ",")
  for (i = 1; i <= count; i++) if (parts[i] == wanted) return 1
  return 0
}
function clear_stage(key) {
  for (key in stage) delete stage[key]
  for (key in stage_seen) delete stage_seen[key]
}
function finish_stage( required, fields, field_count, i, key, order, id) {
  if (!in_stage) return
  stage_count++
  required = "order id phase capability agent skill producer_class reviewer_policy required_output required_evidence gate_policy risk_escalation execution_scope close_requirements next_stage"
  field_count = split(required, fields, " ")
  for (i = 1; i <= field_count; i++) {
    key = fields[i]
    if (!(key in stage) || stage[key] == "") report("stage entry " stage_count " is missing " key)
  }

  order = stage["order"]
  id = stage["id"]
  if (!is_uint(order) || order + 0 < 1 || order + 0 > 19) {
    report("stage " id " has invalid order: " order)
  } else {
    order += 0
    if (order != stage_count) report("stage entries must appear in ascending registered order")
    if (order in id_by_order) report("duplicate stage order: " order)
    id_by_order[order] = id
  }
  if (id !~ /^[a-z][a-z0-9_]*$/) report("invalid stage id: " id)
  if (id in seen_id) report("duplicate stage id: " id)
  seen_id[id] = 1
  if (stage["phase"] != "discovery" && stage["phase"] != "experience" && stage["phase"] != "system_design" && stage["phase"] != "engineering" && stage["phase"] != "operations" && stage["phase"] != "assurance" && stage["phase"] != "release") report("stage " id " has invalid phase: " stage["phase"])
  if (stage["capability"] !~ /^[a-z][a-z0-9_]*$/) report("stage " id " has invalid capability: " stage["capability"])
  if (stage["agent"] !~ /^[a-z0-9]+(-[a-z0-9]+)*$/) report("stage " id " has invalid agent id: " stage["agent"])
  if (stage["skill"] !~ /^[a-z0-9]+(-[a-z0-9]+)*$/) report("stage " id " has invalid skill id: " stage["skill"])
  if (stage["producer_class"] != "producer" && stage["producer_class"] != "independent_reviewer" && stage["producer_class"] != "evaluator" && stage["producer_class"] != "release_gatekeeper") report("stage " id " has invalid producer_class: " stage["producer_class"])
  if (stage["reviewer_policy"] != "distinct_identity_required") report("stage " id " does not require a distinct reviewer")
  if (!safe_path(stage["required_output"])) report("stage " id " has an invalid required_output path")
  if (stage["required_output"] in seen_output) report("duplicate required output: " stage["required_output"])
  seen_output[stage["required_output"]] = 1
  if (!valid_csv(stage["required_evidence"], "path")) report("stage " id " has invalid required_evidence paths")
  if (stage["gate_policy"] != "mode_b_human" && stage["gate_policy"] != "human_required" && stage["gate_policy"] != "implementation_environment_matrix") report("stage " id " has invalid gate_policy: " stage["gate_policy"])
  if (stage["risk_escalation"] != "human_for_high_or_critical") report("stage " id " weakens risk escalation")
  if (stage["execution_scope"] != "artifact_only" && stage["execution_scope"] != "review_only" && stage["execution_scope"] != "decision_only" && stage["execution_scope"] != "plan_only" && stage["execution_scope"] != "workspace_change") report("stage " id " has invalid execution_scope: " stage["execution_scope"])
  if (!valid_csv(stage["close_requirements"], "token")) report("stage " id " has invalid close_requirements")
  if (stage["next_stage"] != "null" && stage["next_stage"] !~ /^[a-z][a-z0-9_]*$/) report("stage " id " has invalid next_stage: " stage["next_stage"])

  next_by_id[id] = stage["next_stage"]
  gate_by_id[id] = stage["gate_policy"]
  scope_by_id[id] = stage["execution_scope"]
  producer_by_id[id] = stage["producer_class"]
  close_by_id[id] = stage["close_requirements"]
  clear_stage()
}
BEGIN {
  allowed_top["schema_version"] = 1
  allowed_top["lifecycle_version"] = 1
  allowed_top["authority"] = 1
  allowed_top["production_deployment_authority"] = 1
  allowed_top["stages"] = 1
  allowed_stage["order"] = 1
  allowed_stage["id"] = 1
  allowed_stage["phase"] = 1
  allowed_stage["capability"] = 1
  allowed_stage["agent"] = 1
  allowed_stage["skill"] = 1
  allowed_stage["producer_class"] = 1
  allowed_stage["reviewer_policy"] = 1
  allowed_stage["required_output"] = 1
  allowed_stage["required_evidence"] = 1
  allowed_stage["gate_policy"] = 1
  allowed_stage["risk_escalation"] = 1
  allowed_stage["execution_scope"] = 1
  allowed_stage["close_requirements"] = 1
  allowed_stage["next_stage"] = 1
}
/^[[:space:]]*$/ || /^[[:space:]]*#/ { next }
index($0, "\t") { report("tabs are not supported at line " NR); next }
/^  - order:[[:space:]]*/ {
  if (!("stages" in top_seen)) report("stage entry appears before the stages field at line " NR)
  if (stages_closed) report("stage entries must be contiguous at line " NR)
  finish_stage()
  in_stage = 1
  raw = $0
  sub(/^  - order:[[:space:]]*/, "", raw)
  if (substr(trim(raw), 1, 1) == "\"") report("stage order must use an unquoted integer")
  stage["order"] = scalar(raw, "stage order")
  stage_seen["order"] = 1
  next
}
/^    [a-z_]+:[[:space:]]*/ {
  if (!in_stage) {
    report("stage field appears before a stage at line " NR)
    next
  }
  key = $0
  sub(/^    /, "", key)
  sub(/:.*/, "", key)
  if (!(key in allowed_stage)) {
    report("unknown stage field " key " at line " NR)
    next
  }
  if (key in stage_seen) {
    report("duplicate stage field " key " at line " NR)
    next
  }
  raw = $0
  sub(/^    [^:]+:[[:space:]]*/, "", raw)
  if (key == "next_stage" && trim(raw) == "\"null\"") report("a null next_stage must be unquoted")
  stage[key] = scalar(raw, "stage field " key)
  stage_seen[key] = 1
  next
}
/^[a-z_]+:[[:space:]]*/ {
  finish_stage()
  if (stage_count > 0) stages_closed = 1
  in_stage = 0
  key = $0
  sub(/:.*/, "", key)
  if (("stages" in top_seen) && key != "stages") stages_closed = 1
  if (!(key in allowed_top)) {
    report("unknown top-level field " key " at line " NR)
    next
  }
  if (key in top_seen) {
    report("duplicate top-level field " key " at line " NR)
    next
  }
  raw = $0
  sub(/^[^:]+:[[:space:]]*/, "", raw)
  if (key == "schema_version" && substr(trim(raw), 1, 1) == "\"") report("schema_version must use an unquoted integer")
  raw = scalar(raw, "top-level field " key)
  if (key == "stages" && raw != "") report("stages must be a block sequence")
  if (key != "stages" && raw == "") report("top-level field " key " requires a scalar")
  top[key] = raw
  top_seen[key] = 1
  next
}
{ report("unsupported lifecycle serialization at line " NR) }
END {
  finish_stage()
  for (key in allowed_top) if (!(key in top_seen)) report("missing top-level field: " key)
  if (top["schema_version"] != "1") report("schema_version must be 1")
  if (!is_semver(top["lifecycle_version"])) report("lifecycle_version must be semantic version text")
  if (top["authority"] != "canonical") report("lifecycle registry must declare canonical authority")
  if (top["production_deployment_authority"] != "external_human_release_process") report("production deployment must remain external to the harness")
  if (stage_count != 19) report("expected 19 stages, found " stage_count)

  for (i = 1; i <= 19; i++) {
    if (!(i in id_by_order)) {
      report("missing lifecycle order: " i)
      continue
    }
    id = id_by_order[i]
    if (i < 19 && next_by_id[id] != id_by_order[i + 1]) report("stage " id " does not transition to the next registered order")
    if (i < 19 && next_by_id[id] == "null") report("only the terminal stage may have a null transition")
  }
  terminal = id_by_order[19]
  if (terminal != "release_decision" || next_by_id[terminal] != "null") report("release_decision must be the terminal stage")
  if (gate_by_id["implementation_environment"] != "implementation_environment_matrix") report("implementation_environment must use its gate matrix")
  if (scope_by_id["implementation_environment"] != "decision_only") report("implementation_environment must be decision-only")
  if (scope_by_id["deployment_planning"] != "plan_only") report("deployment_planning must be plan-only")
  if (producer_by_id["independent_review"] != "independent_reviewer" || scope_by_id["independent_review"] != "review_only") report("independent_review must remain an independent review-only stage")
  if (producer_by_id["evaluation"] != "evaluator" || scope_by_id["evaluation"] != "review_only") report("evaluation must remain a separate evaluator stage")
  if (gate_by_id["release_decision"] != "human_required" || scope_by_id["release_decision"] != "decision_only") report("release_decision must be a human decision-only stage")
  if (scope_by_id["implementation"] != "workspace_change") report("implementation must be the registered workspace-change stage")
  required_close = close_by_id["implementation"]
  if (!has_token(required_close, "code_change_manifest") || !has_token(required_close, "test_evidence") || !has_token(required_close, "verification_report") || !has_token(required_close, "unresolved_findings") || !has_token(required_close, "gate_record")) report("implementation close requirements are incomplete")
  exit failed
}
' "$REGISTRY"); then
  printf '%s\n' "$validation_output" >&2
  exit 1
fi

echo "lifecycle validation passed: 19 registry-defined stages with guarded framework, implementation, deployment, and release boundaries"
