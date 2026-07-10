#!/usr/bin/env sh
set -eu

LC_ALL=C
export LC_ALL

SCRIPT_DIR=$(CDPATH='' cd "$(dirname "$0")" && pwd)
SKILL_ROOT=$(CDPATH='' cd "$SCRIPT_DIR/.." && pwd)
REGISTRY="$SKILL_ROOT/references/lifecycle.yaml"
GATE_FILE=${1:-}
WORK_ITEM_ROOT=${2:-}

test -n "$GATE_FILE" && test -n "$WORK_ITEM_ROOT" || {
  echo "usage: $0 <gate-decision.yaml> <work-item-root>" >&2
  exit 2
}
test -f "$GATE_FILE" || { echo "missing gate decision: $GATE_FILE" >&2; exit 2; }
test -d "$WORK_ITEM_ROOT" || { echo "missing work-item root: $WORK_ITEM_ROOT" >&2; exit 2; }
WORK_ITEM_ROOT=$(CDPATH='' cd "$WORK_ITEM_ROOT" && pwd -P)
WORK_ITEM_FILE="$WORK_ITEM_ROOT/work-item.yaml"
test -f "$WORK_ITEM_FILE" || { echo "missing work-item state: $WORK_ITEM_FILE" >&2; exit 2; }
test ! -L "$WORK_ITEM_FILE" || { echo "work-item state must not be a symlink" >&2; exit 2; }

fail() {
  echo "gate validation: $1" >&2
  exit 1
}

sh "$SCRIPT_DIR/validate-lifecycle.sh" >/dev/null

if ! gate_parse_output=$(awk '
function report(message) {
  print "gate serialization: " message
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
function is_identity(value) {
  return value ~ /^[A-Za-z0-9][A-Za-z0-9._@\/-]*$/
}
function is_resolved_identity(value) {
  return is_identity(value) && value != "replace" && value != "unresolved" && value != "unknown" && value !~ /^replace-with-/
}
function safe_path(value, parts, count, i) {
  if (value == "" || substr(value, 1, 1) == "/") return 0
  if (value !~ /^[a-z0-9_][a-z0-9_.\/-]*$/) return 0
  count = split(value, parts, "/")
  for (i = 1; i <= count; i++) if (parts[i] == "." || parts[i] == ".." || parts[i] == "") return 0
  return 1
}
function valid_digest(value) {
  return substr(value, 1, 7) == "sha256:" && length(value) == 71 && substr(value, 8) ~ /^[a-f0-9]+$/
}
function finish_evidence() {
  if (!in_evidence_item) return
  if (evidence_path == "") report("evidence item is missing path")
  if (evidence_digest == "") report("evidence item is missing digest for " evidence_path)
  if (evidence_path != "" && !safe_path(evidence_path)) report("evidence must use a safe relative path: " evidence_path)
  if (evidence_digest != "" && !valid_digest(evidence_digest)) report("evidence has an invalid sha256 digest: " evidence_path)
  if (evidence_path in evidence_seen) report("duplicate evidence path: " evidence_path)
  evidence_seen[evidence_path] = 1
  evidence_count++
  evidence_path = evidence_digest = ""
  in_evidence_item = 0
}
function leap(year) {
  return (year % 400 == 0 || (year % 4 == 0 && year % 100 != 0))
}
function utc_timestamp(value, year, month, day, hour, minute, second, max_day) {
  if (length(value) != 20) return 0
  if (substr(value, 5, 1) != "-" || substr(value, 8, 1) != "-" || substr(value, 11, 1) != "T" || substr(value, 14, 1) != ":" || substr(value, 17, 1) != ":" || substr(value, 20, 1) != "Z") return 0
  year = substr(value, 1, 4); month = substr(value, 6, 2); day = substr(value, 9, 2)
  hour = substr(value, 12, 2); minute = substr(value, 15, 2); second = substr(value, 18, 2)
  if (year !~ /^[0-9][0-9][0-9][0-9]$/ || month !~ /^[0-9][0-9]$/ || day !~ /^[0-9][0-9]$/ || hour !~ /^[0-9][0-9]$/ || minute !~ /^[0-9][0-9]$/ || second !~ /^[0-9][0-9]$/) return 0
  year += 0; month += 0; day += 0; hour += 0; minute += 0; second += 0
  if (month < 1 || month > 12 || hour > 23 || minute > 59 || second > 59) return 0
  max_day = 31
  if (month == 4 || month == 6 || month == 9 || month == 11) max_day = 30
  if (month == 2) max_day = leap(year) ? 29 : 28
  return day >= 1 && day <= max_day
}
BEGIN {
  allowed["id"] = 1
  allowed["work_item_id"] = 1
  allowed["work_item_digest"] = 1
  allowed["stage_id"] = 1
  allowed["artifact_id"] = 1
  allowed["artifact_version"] = 1
  allowed["artifact_digest"] = 1
  allowed["gate_policy"] = 1
  allowed["mode"] = 1
  allowed["risk_tier"] = 1
  allowed["human_escalation_required"] = 1
  allowed["product_context"] = 1
  allowed["framework_change"] = 1
  allowed["provisional"] = 1
  allowed["production_bound"] = 1
  allowed["decision"] = 1
  allowed["actor_id"] = 1
  allowed["actor_type"] = 1
  allowed["producer_id"] = 1
  allowed["reviewer_id"] = 1
  allowed["rationale"] = 1
  allowed["decided_at"] = 1
  allowed["requested_transition"] = 1
  allowed["evidence"] = 1
  allowed["authorizes_deployment"] = 1
  allowed["expires_at"] = 1
  allowed["supersedes"] = 1
  required = "id work_item_id work_item_digest stage_id artifact_id artifact_version artifact_digest gate_policy mode risk_tier human_escalation_required product_context framework_change provisional production_bound decision actor_id actor_type producer_id reviewer_id rationale decided_at requested_transition evidence authorizes_deployment"
  required_count = split(required, required_fields, " ")
}
/^[[:space:]]*$/ || /^[[:space:]]*#/ { next }
index($0, "\t") { report("tabs are not supported at line " NR); next }
/^  - path:[[:space:]]*/ {
  if (!in_evidence) {
    report("list item outside evidence at line " NR)
    next
  }
  finish_evidence()
  raw = $0
  sub(/^  - path:[[:space:]]*/, "", raw)
  evidence_path = scalar(raw, "evidence path")
  in_evidence_item = 1
  next
}
/^    digest:[[:space:]]*/ {
  if (!in_evidence || !in_evidence_item) {
    report("evidence digest appears before a path at line " NR)
    next
  }
  if (evidence_digest != "") {
    report("duplicate evidence digest at line " NR)
    next
  }
  raw = $0
  sub(/^    digest:[[:space:]]*/, "", raw)
  evidence_digest = scalar(raw, "evidence digest")
  next
}
/^[a-z_]+:[[:space:]]*/ {
  finish_evidence()
  in_evidence = 0
  key = $0
  sub(/:.*/, "", key)
  if (!(key in allowed)) {
    report("unknown field " key " at line " NR)
    next
  }
  if (key in seen) {
    report("duplicate gate field: " key)
    next
  }
  raw = $0
  sub(/^[^:]+:[[:space:]]*/, "", raw)
  native_scalar = (key == "artifact_version" || key == "human_escalation_required" || key == "framework_change" || key == "provisional" || key == "production_bound" || key == "authorizes_deployment")
  if (native_scalar && substr(trim(raw), 1, 1) == "\"") report("field " key " must use an unquoted YAML scalar")
  if (key == "requested_transition" && trim(raw) == "\"null\"") report("a null requested_transition must be unquoted")
  raw = scalar(raw, "field " key)
  if (key == "evidence") {
    if (raw != "") report("evidence must be a block sequence")
    in_evidence = 1
  } else {
    if (raw == "") report("field " key " requires a scalar")
    values[key] = raw
  }
  seen[key] = 1
  next
}
{ report("unsupported gate serialization at line " NR) }
END {
  finish_evidence()
  for (i = 1; i <= required_count; i++) if (!(required_fields[i] in seen)) report("missing required field: " required_fields[i])
  if (evidence_count < 1) report("at least one evidence path is required")
  if (values["id"] !~ /^[a-z0-9][a-z0-9._-]*$/ || length(values["id"]) < 3 || length(values["id"]) > 128) report("id has an invalid format")
  if (!is_identity(values["work_item_id"])) report("work_item_id has an invalid format")
  if (!valid_digest(values["work_item_digest"])) report("work_item_digest must be a sha256 digest")
  if (values["stage_id"] !~ /^[a-z][a-z0-9_]*$/) report("stage_id has an invalid format")
  if (values["artifact_id"] !~ /^[a-z0-9][a-z0-9._-]*$/) report("artifact_id has an invalid format")
  if (!is_uint(values["artifact_version"]) || values["artifact_version"] + 0 < 1) report("artifact_version must be a positive integer")
  digest = values["artifact_digest"]
  if (!valid_digest(digest)) report("artifact_digest must be a sha256 digest")
  if (values["gate_policy"] != "mode_b_human" && values["gate_policy"] != "human_required" && values["gate_policy"] != "implementation_environment_matrix") report("gate_policy has an invalid value")
  if (values["mode"] != "A" && values["mode"] != "B") report("mode must be A or B")
  if (values["risk_tier"] != "unknown" && values["risk_tier"] != "low" && values["risk_tier"] != "medium" && values["risk_tier"] != "high" && values["risk_tier"] != "critical") report("risk_tier has an invalid value")
  if (values["human_escalation_required"] != "true" && values["human_escalation_required"] != "false") report("human_escalation_required must be boolean")
  if (values["product_context"] != "unknown" && values["product_context"] != "existing" && values["product_context"] != "greenfield" && values["product_context"] != "not_applicable") report("product_context has an invalid value")
  if (values["framework_change"] != "true" && values["framework_change"] != "false") report("framework_change must be boolean")
  if (values["provisional"] != "true" && values["provisional"] != "false") report("provisional must be boolean")
  if (values["production_bound"] != "true" && values["production_bound"] != "false") report("production_bound must be boolean")
  if (values["decision"] != "recorded" && values["decision"] != "approved" && values["decision"] != "changes_requested" && values["decision"] != "rejected" && values["decision"] != "hold" && values["decision"] != "partial") report("decision has an invalid value")
  if (!is_resolved_identity(values["actor_id"])) report("actor_id must be a resolved identity")
  if (values["actor_type"] != "agent" && values["actor_type"] != "human") report("actor_type must be agent or human")
  if (!is_resolved_identity(values["producer_id"])) report("producer_id must be a resolved identity")
  if (!is_resolved_identity(values["reviewer_id"])) report("reviewer_id must be a resolved identity")
  if (values["rationale"] == "") report("rationale is required")
  if (!utc_timestamp(values["decided_at"])) report("decided_at must be an RFC3339 UTC timestamp")
  if (values["requested_transition"] != "null" && values["requested_transition"] !~ /^[a-z][a-z0-9_]*$/) report("requested_transition has an invalid value")
  if (values["authorizes_deployment"] != "true" && values["authorizes_deployment"] != "false") report("authorizes_deployment must be boolean")
  if (("expires_at" in seen) && !utc_timestamp(values["expires_at"])) report("expires_at must be an RFC3339 UTC timestamp")
  if (("supersedes" in seen) && values["supersedes"] == "") report("supersedes cannot be empty")
  exit failed
}
' "$GATE_FILE"); then
  printf '%s\n' "$gate_parse_output" >&2
  exit 1
fi

if ! work_item_parse_output=$(awk '
function report(message) {
  print "work-item serialization: " message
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
function is_identity(value) {
  return value ~ /^[A-Za-z0-9][A-Za-z0-9._@\/-]*$/
}
function is_resolved_identity(value) {
  return is_identity(value) && value != "replace" && value != "unresolved" && value != "unknown" && value !~ /^replace-with-/
}
BEGIN {
  allowed["id"] = 1
  allowed["title"] = 1
  allowed["status"] = 1
  allowed["mode"] = 1
  allowed["requested_by"] = 1
  allowed["decision_owner"] = 1
  allowed["technical_decision_owner"] = 1
  allowed["release_owner"] = 1
  allowed["product_context"] = 1
  allowed["framework_change"] = 1
  allowed["production_bound"] = 1
  allowed["human_escalation_required"] = 1
  allowed["domain"] = 1
  allowed["current_stage"] = 1
  allowed["current_artifact_id"] = 1
  allowed["current_artifact_version"] = 1
  allowed["stage_producer_id"] = 1
  allowed["stage_reviewer_id"] = 1
  allowed["implementation_contributors"] = 1
  allowed["next_gate"] = 1
  allowed["created_from"] = 1
  allowed_domain["id"] = 1
  allowed_domain["status"] = 1
  allowed_domain["pack"] = 1
  allowed_domain["source"] = 1
  allowed_domain["risk_tier"] = 1
  allowed_domain["market"] = 1
  allowed_domain["jurisdiction"] = 1
  allowed_domain["risk_note"] = 1
  required = "id title status mode requested_by decision_owner technical_decision_owner release_owner product_context framework_change production_bound human_escalation_required domain current_stage current_artifact_id current_artifact_version stage_producer_id stage_reviewer_id implementation_contributors next_gate"
  required_count = split(required, required_fields, " ")
  required_domain = "id status pack source risk_tier"
  required_domain_count = split(required_domain, required_domain_fields, " ")
}
/^[[:space:]]*$/ || /^[[:space:]]*#/ { next }
index($0, "\t") { report("tabs are not supported at line " NR); next }
/^  - / {
  if (section != "contributors") {
    report("list item outside implementation_contributors at line " NR)
    next
  }
  raw = $0
  sub(/^  - /, "", raw)
  raw = scalar(raw, "implementation contributor")
  if (!is_resolved_identity(raw)) report("implementation contributors must be resolved identities at line " NR)
  if (raw in contributor_seen) report("duplicate implementation contributor: " raw)
  contributor_seen[raw] = 1
  contributor_count++
  next
}
/^  [a-z_]+:[[:space:]]*/ {
  if (section != "domain") {
    report("nested mapping outside domain at line " NR)
    next
  }
  key = $0
  sub(/^  /, "", key)
  sub(/:.*/, "", key)
  if (!(key in allowed_domain)) {
    report("unknown domain field " key " at line " NR)
    next
  }
  if (key in domain_seen) {
    report("duplicate domain field: " key)
    next
  }
  raw = $0
  sub(/^  [^:]+:[[:space:]]*/, "", raw)
  raw = scalar(raw, "domain field " key)
  if (raw == "") report("domain field " key " requires a scalar")
  domain_values[key] = raw
  domain_seen[key] = 1
  next
}
/^[a-z_]+:[[:space:]]*/ {
  section = ""
  key = $0
  sub(/:.*/, "", key)
  if (!(key in allowed)) {
    report("unknown field " key " at line " NR)
    next
  }
  if (key in seen) {
    report("duplicate work-item field: " key)
    next
  }
  raw = $0
  sub(/^[^:]+:[[:space:]]*/, "", raw)
  native_scalar = (key == "framework_change" || key == "production_bound" || key == "human_escalation_required" || key == "current_artifact_version")
  if (native_scalar && substr(trim(raw), 1, 1) == "\"") report("field " key " must use an unquoted YAML scalar")
  raw = scalar(raw, "field " key)
  if (key == "domain") {
    if (raw != "") report("domain must be a block mapping")
    section = "domain"
  } else if (key == "implementation_contributors") {
    if (raw != "" && raw != "[]") report("implementation_contributors must be [] or a block sequence")
    if (raw == "") section = "contributors"
  } else {
    if (raw == "") report("field " key " requires a scalar")
    values[key] = raw
  }
  seen[key] = 1
  next
}
{ report("unsupported work-item serialization at line " NR) }
END {
  for (i = 1; i <= required_count; i++) if (!(required_fields[i] in seen)) report("missing required field: " required_fields[i])
  for (i = 1; i <= required_domain_count; i++) if (!(required_domain_fields[i] in domain_seen)) report("missing domain field: " required_domain_fields[i])
  if (!is_resolved_identity(values["id"])) report("id must be resolved before a gate")
  if (values["title"] == "" || values["status"] !~ /^[a-z][a-z0-9_-]*$/) report("title or status has an invalid value")
  if (values["mode"] != "A" && values["mode"] != "B") report("mode must be A or B")
  if (!is_resolved_identity(values["requested_by"]) || !is_resolved_identity(values["decision_owner"]) || !is_resolved_identity(values["technical_decision_owner"]) || !is_resolved_identity(values["release_owner"])) report("work-item owners must be resolved identities")
  if (values["product_context"] != "unknown" && values["product_context"] != "existing" && values["product_context"] != "greenfield" && values["product_context"] != "not_applicable") report("product_context has an invalid value")
  if (values["framework_change"] != "true" && values["framework_change"] != "false") report("framework_change must be boolean")
  if (values["production_bound"] != "true" && values["production_bound"] != "false") report("production_bound must be boolean")
  if (values["human_escalation_required"] != "true" && values["human_escalation_required"] != "false") report("human_escalation_required must be boolean")
  if (values["current_stage"] !~ /^[a-z][a-z0-9_]*$/) report("current_stage has an invalid format")
  if (values["current_artifact_id"] !~ /^[a-z0-9][a-z0-9._-]*$/) report("current_artifact_id has an invalid format")
  if (!is_uint(values["current_artifact_version"]) || values["current_artifact_version"] + 0 < 1) report("current_artifact_version must be a positive integer")
  if (!is_resolved_identity(values["stage_producer_id"]) || !is_resolved_identity(values["stage_reviewer_id"])) report("stage producer and reviewer must be resolved identities")
  if ((values["current_stage"] == "implementation" || values["current_stage"] == "deployment_planning" || values["current_stage"] == "independent_review" || values["current_stage"] == "evaluation" || values["current_stage"] == "release_decision") && contributor_count < 1) report("implementation_contributors must be non-empty from implementation onward")
  if (values["next_gate"] == "") report("next_gate is required")
  if (("created_from" in seen) && values["created_from"] == "") report("created_from cannot be empty")
  if (domain_values["risk_tier"] != "unknown" && domain_values["risk_tier"] != "low" && domain_values["risk_tier"] != "medium" && domain_values["risk_tier"] != "high" && domain_values["risk_tier"] != "critical") report("domain risk_tier has an invalid value")
  exit failed
}
' "$WORK_ITEM_FILE"); then
  printf '%s\n' "$work_item_parse_output" >&2
  exit 1
fi

value() {
  awk -v wanted="$1" '
    function trim(value) { sub(/^[[:space:]]+/, "", value); sub(/[[:space:]]+$/, "", value); return value }
    $0 ~ "^" wanted ":[[:space:]]*" {
      value = $0
      sub("^" wanted ":[[:space:]]*", "", value)
      value = trim(value)
      if (substr(value, 1, 1) == "\"") value = substr(value, 2, length(value) - 2)
      print value
      exit
    }
  ' "$GATE_FILE"
}

work_value() {
  awk -v wanted="$1" '
    function trim(value) { sub(/^[[:space:]]+/, "", value); sub(/[[:space:]]+$/, "", value); return value }
    $0 ~ "^" wanted ":[[:space:]]*" {
      value = $0
      sub("^" wanted ":[[:space:]]*", "", value)
      value = trim(value)
      if (substr(value, 1, 1) == "\"") value = substr(value, 2, length(value) - 2)
      print value
      exit
    }
  ' "$WORK_ITEM_FILE"
}

work_risk_tier() {
  awk '
    /^domain:[[:space:]]*$/ { inside = 1; next }
    inside && /^  risk_tier:[[:space:]]*/ {
      value = $0
      sub(/^  risk_tier:[[:space:]]*/, "", value)
      if (substr(value, 1, 1) == "\"") value = substr(value, 2, length(value) - 2)
      print value
      exit
    }
    inside && /^[^[:space:]]/ { inside = 0 }
  ' "$WORK_ITEM_FILE"
}

stage_field() {
  awk -v wanted_id="$1" -v wanted_field="$2" '
    function clean(value) {
      sub(/^[[:space:]]+/, "", value)
      sub(/[[:space:]]+$/, "", value)
      if (substr(value, 1, 1) == "\"") value = substr(value, 2, length(value) - 2)
      return value
    }
    /^  - order:/ { inside = 0 }
    /^    id:[[:space:]]*/ {
      value = $0
      sub(/^    id:[[:space:]]*/, "", value)
      inside = (clean(value) == wanted_id)
      next
    }
    inside && $0 ~ "^    " wanted_field ":[[:space:]]*" {
      value = $0
      sub("^    " wanted_field ":[[:space:]]*", "", value)
      print clean(value)
      exit
    }
  ' "$REGISTRY"
}

evidence_values() {
  awk '
    function clean(value) {
      sub(/^[[:space:]]+/, "", value)
      sub(/[[:space:]]+$/, "", value)
      if (substr(value, 1, 1) == "\"") value = substr(value, 2, length(value) - 2)
      return value
    }
    /^evidence:[[:space:]]*$/ { inside = 1; next }
    inside && /^  - path:[[:space:]]*/ {
      value = $0
      sub(/^  - path:[[:space:]]*/, "", value)
      path = clean(value)
      next
    }
    inside && /^    digest:[[:space:]]*/ {
      value = $0
      sub(/^    digest:[[:space:]]*/, "", value)
      print path "|" clean(value)
      next
    }
    inside && /^[^[:space:]]/ { inside = 0 }
  ' "$GATE_FILE"
}

has_evidence() {
  evidence_values | awk -F '|' -v wanted="$1" '$1 == wanted { found = 1 } END { exit found ? 0 : 1 }'
}

is_implementation_contributor() {
  awk -v wanted="$1" '
    /^implementation_contributors:[[:space:]]*$/ { inside = 1; next }
    inside && /^  - / {
      value = $0
      sub(/^  - /, "", value)
      if (substr(value, 1, 1) == "\"") value = substr(value, 2, length(value) - 2)
      if (value == wanted) found = 1
      next
    }
    inside && /^[^[:space:]]/ { inside = 0 }
    END { exit found ? 0 : 1 }
  ' "$WORK_ITEM_FILE"
}

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$1" | awk '{print $NF}'
  else
    fail "no SHA-256 command is available"
  fi
}

reject_symlink_path() {
  relative_path=$1
  current_path=$WORK_ITEM_ROOT
  saved_ifs=$IFS
  IFS=/
  for path_component in $relative_path; do
    current_path="$current_path/$path_component"
    test ! -L "$current_path" || fail "work-item artifact and evidence paths must not contain symlinks: $relative_path"
  done
  IFS=$saved_ifs
}

stage_id=$(value stage_id)
gate_policy=$(value gate_policy)
mode=$(value mode)
risk_tier=$(value risk_tier)
human_escalation_required=$(value human_escalation_required)
product_context=$(value product_context)
framework_change=$(value framework_change)
provisional=$(value provisional)
production_bound=$(value production_bound)
decision=$(value decision)
actor_id=$(value actor_id)
actor_type=$(value actor_type)
producer_id=$(value producer_id)
reviewer_id=$(value reviewer_id)
requested_transition=$(value requested_transition)
authorizes_deployment=$(value authorizes_deployment)
artifact_id=$(value artifact_id)
artifact_version=$(value artifact_version)
artifact_digest=$(value artifact_digest)
work_item_digest=$(value work_item_digest)

test "$(value work_item_id)" = "$(work_value id)" || fail "work_item_id does not match authoritative work-item state"
computed_work_item_digest=$(sha256_file "$WORK_ITEM_FILE")
test "$work_item_digest" = "sha256:$computed_work_item_digest" || fail "work_item_digest does not match authoritative work-item state"
test "$stage_id" = "$(work_value current_stage)" || fail "stage_id does not match the work item's current_stage"
test "$mode" = "$(work_value mode)" || fail "mode does not match authoritative work-item state"
test "$risk_tier" = "$(work_risk_tier)" || fail "risk_tier does not match authoritative work-item state"
test "$product_context" = "$(work_value product_context)" || fail "product_context does not match authoritative work-item state"
test "$framework_change" = "$(work_value framework_change)" || fail "framework_change does not match authoritative work-item state"
test "$production_bound" = "$(work_value production_bound)" || fail "production_bound does not match authoritative work-item state"
test "$human_escalation_required" = "$(work_value human_escalation_required)" || fail "human_escalation_required does not match authoritative work-item state"
test "$artifact_id" = "$(work_value current_artifact_id)" || fail "artifact_id does not match authoritative work-item state"
test "$artifact_version" = "$(work_value current_artifact_version)" || fail "artifact_version does not match authoritative work-item state"
test "$producer_id" = "$(work_value stage_producer_id)" || fail "producer_id does not match the resolved stage producer"
test "$reviewer_id" = "$(work_value stage_reviewer_id)" || fail "reviewer_id does not match the resolved stage reviewer"

expected_policy=$(stage_field "$stage_id" gate_policy)
test -n "$expected_policy" || fail "unknown stage: $stage_id"
test "$gate_policy" = "$expected_policy" || fail "stage $stage_id requires gate policy $expected_policy, found $gate_policy"
expected_transition=$(stage_field "$stage_id" next_stage)
required_output=$(stage_field "$stage_id" required_output)
required_evidence=$(stage_field "$stage_id" required_evidence)
reviewer_policy=$(stage_field "$stage_id" reviewer_policy)
expected_agent=$(stage_field "$stage_id" agent)

test "$reviewer_policy" = distinct_identity_required || fail "stage $stage_id lacks distinct-reviewer policy"
test "$producer_id" = "$expected_agent" || fail "stage $stage_id producer must use the registered primary agent: $expected_agent"
test "$producer_id" != "$reviewer_id" || fail "producer and reviewer must be different identities"
for gate_identity in "$producer_id" "$reviewer_id" "$actor_id"; do
  test "$gate_identity" != prototype-builder || fail "prototype-builder cannot participate in a lifecycle gate"
done

artifact_path="$WORK_ITEM_ROOT/$required_output"
reject_symlink_path "$required_output"
test -f "$artifact_path" || fail "registered artifact does not exist: $required_output"
computed_digest=$(sha256_file "$artifact_path")
test "$artifact_digest" = "sha256:$computed_digest" || fail "artifact_digest does not match the registered artifact"

for evidence_record in $(evidence_values); do
  evidence_path=${evidence_record%%|*}
  evidence_digest=${evidence_record#*|}
  reject_symlink_path "$evidence_path"
  test -f "$WORK_ITEM_ROOT/$evidence_path" || fail "evidence file does not exist: $evidence_path"
  computed_evidence_digest=$(sha256_file "$WORK_ITEM_ROOT/$evidence_path")
  test "$evidence_digest" = "sha256:$computed_evidence_digest" || fail "evidence digest does not match file: $evidence_path"
done
old_ifs=$IFS
IFS=,
for evidence_path in $required_evidence; do
  has_evidence "$evidence_path" || fail "missing required evidence reference: $evidence_path"
  test -f "$WORK_ITEM_ROOT/$evidence_path" || fail "required evidence file does not exist: $evidence_path"
done
IFS=$old_ifs

human_required=false
test "$mode" = B && human_required=true
case "$risk_tier" in high|critical) human_required=true ;; esac
test "$human_escalation_required" = true && human_required=true
test "$gate_policy" = human_required && human_required=true

if test "$production_bound" = true; then
  test "$mode" = B || fail "production-bound work must use Mode B"
  test "$provisional" = false || fail "production-bound work cannot be provisional"
  human_required=true
fi

if test "$stage_id" = implementation_environment; then
  case "$product_context" in
    existing)
      if test "$framework_change" = true; then
        test "$mode" = B || fail "changing an existing framework requires Mode B"
        human_required=true
      elif test "$mode" = A; then
        test "$decision" = recorded || fail "Mode A unchanged-stack decisions must be recorded"
        test "$production_bound" = false || fail "Mode A stack observations cannot be production-bound"
        test "$provisional" = false || fail "an evidenced existing stack is not a provisional selection"
      fi
      ;;
    greenfield)
      test "$framework_change" = false || fail "greenfield selection is not an existing-framework change"
      if test "$mode" = A; then
        test "$provisional" = true || fail "greenfield Mode A selections must be provisional"
        test "$production_bound" = false || fail "greenfield Mode A selections cannot be production-bound"
        test "$decision" = recorded || fail "greenfield Mode A selections must be recorded"
        expires_at=$(value expires_at)
        test -n "$expires_at" || fail "greenfield Mode A selections require expires_at"
        now=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
        awk -v expiry="$expires_at" -v current="$now" 'BEGIN { exit expiry > current ? 0 : 1 }' || fail "expires_at must be in the future"
      else
        human_required=true
      fi
      ;;
    *) fail "implementation_environment requires product_context existing or greenfield" ;;
  esac
elif test "$provisional" = true; then
  fail "only a greenfield Mode A implementation environment may be provisional"
fi

case "$stage_id" in
  implementation_environment) expected_owner=$(work_value technical_decision_owner) ;;
  release_decision) expected_owner=$(work_value release_owner) ;;
  *) expected_owner=$(work_value decision_owner) ;;
esac

if test "$human_required" = true; then
  test "$actor_type" = human || fail "stage $stage_id requires a named human decision"
  test "$actor_id" = "$expected_owner" || fail "human gate actor must match the authoritative decision owner: $expected_owner"
elif test "$actor_type" = agent; then
  test "$actor_id" = "$reviewer_id" || fail "an agent gate actor must be the resolved reviewer"
else
  test "$actor_id" = "$expected_owner" || fail "human gate actor must match the authoritative decision owner: $expected_owner"
fi

if test "$stage_id" = independent_review; then
  if is_implementation_contributor "$producer_id" || is_implementation_contributor "$reviewer_id"; then
    fail "independent review identities must not be implementation contributors"
  fi
fi

if test "$stage_id" = implementation; then
  is_implementation_contributor "$producer_id" || fail "implementation producer must be recorded in implementation_contributors"
fi

test "$authorizes_deployment" = false || fail "a gate record cannot authorize deployment"

case "$decision" in
  approved)
    test "$requested_transition" = "$expected_transition" || fail "approved gate must request the registered transition: $expected_transition"
    ;;
  recorded)
    test "$stage_id" = implementation_environment && test "$mode" = A || fail "recorded may advance only a Mode A implementation-environment decision"
    test "$requested_transition" = "$expected_transition" || fail "recorded gate must request the registered transition: $expected_transition"
    ;;
  changes_requested|rejected)
    test "$requested_transition" = null || fail "$decision gate must not advance the lifecycle"
    ;;
  hold|partial)
    test "$stage_id" = release_decision || fail "$decision is only valid for release_decision"
    test "$requested_transition" = null || fail "$decision gate must not advance the lifecycle"
    ;;
esac

if test "$stage_id" = release_decision; then
  test "$actor_type" = human || fail "release decision must be made by a human"
  test "$requested_transition" = null || fail "release decision is terminal"
  case "$decision" in approved|hold|partial) ;; *) fail "release decision must be approved, hold, or partial" ;; esac
fi

echo "gate validation passed: $stage_id -> $requested_transition ($decision by $actor_type)"
