#!/usr/bin/env sh
set -eu

SKILL_DIR=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
FLOW="$SKILL_DIR/references/flow.yaml"
ROOT=${1:-.}
STATE="$ROOT/KAARI-RUN.yaml"

fail() {
  echo "kaari flow check: $1" >&2
  exit 1
}

test -f "$FLOW" || fail "missing canonical flow: $FLOW"
test -f "$STATE" || fail "missing run state: $STATE"

FLOW_STEPS=$(mktemp "${TMPDIR:-/tmp}/kaari-flow.XXXXXX")
RUN_STEPS=$(mktemp "${TMPDIR:-/tmp}/kaari-run.XXXXXX")
FLOW_KEYS=$(mktemp "${TMPDIR:-/tmp}/kaari-flow-keys.XXXXXX")
RUN_KEYS=$(mktemp "${TMPDIR:-/tmp}/kaari-run-keys.XXXXXX")
CURRENT_BLOCK=$(mktemp "${TMPDIR:-/tmp}/kaari-current-block.XXXXXX")
CANONICAL_BLOCK=$(mktemp "${TMPDIR:-/tmp}/kaari-canonical-block.XXXXXX")
trap 'rm -f "$FLOW_STEPS" "$RUN_STEPS" "$FLOW_KEYS" "$RUN_KEYS" "$CURRENT_BLOCK" "$CANONICAL_BLOCK"' EXIT HUP INT TERM

awk '
function emit() { if (order != "") print order "|" id "|" agent "|" evidence }
/^  - order:/ { emit(); order=$0; sub(/^  - order:[[:space:]]*/, "", order); id=agent=evidence=""; next }
/^    id:/ { id=$0; sub(/^    id:[[:space:]]*/, "", id); next }
/^    agent:/ { agent=$0; sub(/^    agent:[[:space:]]*/, "", agent); next }
/^    evidence:/ { evidence=$0; sub(/^    evidence:[[:space:]]*/, "", evidence); next }
END { emit() }
' "$FLOW" >"$FLOW_STEPS"

awk '
function emit() { if (order != "") print order "|" id "|" status "|" completed_by "|" evidence }
/^  - order:/ { emit(); order=$0; sub(/^  - order:[[:space:]]*/, "", order); id=status=completed_by=evidence=""; next }
/^    id:/ { id=$0; sub(/^    id:[[:space:]]*/, "", id); next }
/^    status:/ { status=$0; sub(/^    status:[[:space:]]*/, "", status); next }
/^    completed_by:/ { completed_by=$0; sub(/^    completed_by:[[:space:]]*/, "", completed_by); next }
/^    evidence:/ { evidence=$0; sub(/^    evidence:[[:space:]]*/, "", evidence); next }
END { emit() }
' "$STATE" >"$RUN_STEPS"

test "$(wc -l <"$FLOW_STEPS" | tr -d ' ')" -eq 19 || fail "canonical flow must contain 19 steps"
test "$(wc -l <"$RUN_STEPS" | tr -d ' ')" -eq 19 || fail "run state must contain all 19 steps"
awk -F'|' '{ print $1 "|" $2 "|" $4 }' "$FLOW_STEPS" >"$FLOW_KEYS"
awk -F'|' '{ print $1 "|" $2 "|" $5 }' "$RUN_STEPS" >"$RUN_KEYS"
cmp -s "$FLOW_KEYS" "$RUN_KEYS" || fail "run IDs or evidence locators do not match the canonical flow"

top_value() {
  awk -v key="$1" '
    $0 ~ ("^" key ":[[:space:]]*") {
      value=$0
      sub("^" key ":[[:space:]]*", "", value)
      gsub(/^"|"$/, "", value)
      print value
      exit
    }
  ' "$STATE"
}

named() {
  case ${1:-} in
    ''|unknown|unresolved|null|not_applicable) return 1 ;;
    *) return 0 ;;
  esac
}

status_at() {
  awk -F'|' -v wanted="$1" '$1 == wanted { print $3; exit }' "$RUN_STEPS"
}

human_owner() {
  owner=$1
  label=$2
  named "$owner" || fail "$label requires a named human owner"
  test "$owner" != "$maker" && test "$owner" != "$critic" || \
    fail "$label owner must differ from maker and critic identities"
}

valid_ref() {
  ref=$1
  label=$2
  named "$ref" || fail "$label requires a scoped evidence reference"
  case "$ref" in
    *#*) ;;
    *) fail "$label reference must include file and anchor: $ref" ;;
  esac
  ref_file=${ref%%#*}
  ref_anchor=${ref#*#}
  case "$ref_file" in
    ''|/*|../*|*/../*|*/..) fail "$label has an unsafe reference: $ref" ;;
  esac
  test -n "$ref_anchor" || fail "$label reference has an empty anchor"
  test -s "$ROOT/$ref_file" || fail "$label reference file is missing or empty: $ref_file"
  grep -Fqx "<!-- kaari-anchor:$ref_anchor -->" "$ROOT/$ref_file" || \
    fail "$label reference anchor does not exist: $ref"
}

record_value() {
  file=$1
  label=$2
  awk -v prefix="- $label:" '
    index($0, prefix) == 1 {
      value=substr($0, length(prefix) + 1)
      sub(/^[[:space:]]*/, "", value)
      print value
      exit
    }
  ' "$ROOT/$file"
}

require_record() {
  file=$1
  label=$2
  value=$(record_value "$file" "$label")
  named "$value" || fail "$file must record $label"
}

require_record_length() {
  file=$1
  label=$2
  minimum=$3
  value=$(record_value "$file" "$label")
  named "$value" || fail "$file must record $label"
  test "${#value}" -ge "$minimum" || fail "$file $label is too short to be reviewable"
}

require_timestamp() {
  file=$1
  label=$2
  value=$(record_value "$file" "$label")
  echo "$value" | grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(Z|[+-][0-9]{2}:[0-9]{2})$' >/dev/null || \
    fail "$file $label must be an RFC3339 timestamp"
}

verify_content() {
  evidence_file=$1
  content_id=$2
  case "$evidence_file" in
    PRODUCT.md) canonical="$SKILL_DIR/assets/PRODUCT.md" ;;
    REVIEW.md) canonical="$SKILL_DIR/assets/REVIEW.md" ;;
    RESEARCH.md) canonical="$SKILL_DIR/../product-research/assets/RESEARCH.md" ;;
    *) fail "no canonical living-record template for $evidence_file" ;;
  esac
  start="<!-- kaari-content:$content_id:start -->"
  end="<!-- kaari-content:$content_id:end -->"
  awk -v start="$start" -v end="$end" '
    $0 == start { inside=1; found=1; next }
    $0 == end && inside { inside=0; closed=1; exit }
    inside { print }
    END { if (!found || !closed) exit 2 }
  ' "$ROOT/$evidence_file" >"$CURRENT_BLOCK" || fail "$evidence_file lacks the $content_id content boundary"
  awk -v start="$start" -v end="$end" '
    $0 == start { inside=1; found=1; next }
    $0 == end && inside { inside=0; closed=1; exit }
    inside { print }
    END { if (!found || !closed) exit 2 }
  ' "$canonical" >"$CANONICAL_BLOCK" || fail "canonical template lacks the $content_id content boundary"
  ! grep -Fqx "<!-- kaari-placeholder:$content_id -->" "$CURRENT_BLOCK" || \
    fail "$evidence_file still contains the $content_id placeholder"
  ! cmp -s "$CURRENT_BLOCK" "$CANONICAL_BLOCK" || \
    fail "$evidence_file $content_id content is unchanged from the template"
  added_words=$(diff "$CANONICAL_BLOCK" "$CURRENT_BLOCK" | sed -n 's/^> //p' | grep -v '^<!-- kaari-' | wc -w | tr -d ' ')
  test "$added_words" -ge 20 || \
    fail "$evidence_file $content_id needs at least 20 words of new reviewable evidence"
}

require_source_ids() {
  label=$1
  minimum=$2
  value=$(record_value RESEARCH.md "$label")
  ids=$(printf '%s\n' "$value" | grep -Eo 'SRC-[A-Za-z0-9-]+' | sort -u || true)
  count=$(printf '%s\n' "$ids" | awk 'NF { count++ } END { print count+0 }')
  test "$count" -ge "$minimum" || fail "RESEARCH.md $label requires at least $minimum source ID(s)"
  printf '%s\n' "$ids" | while IFS= read -r source_id; do
    test -n "$source_id" || continue
    grep -Eq "^  - id: \"?$source_id\"?$" "$ROOT/SOURCES.yaml" || \
      fail "RESEARCH.md references missing source ID: $source_id"
  done
}

check_risk_decision() {
  kind=$1
  file=$2
  label=$3
  ref_key=$4
  canonical_ref=$5
  marker_status=$6
  human_owner "$(top_value risk_owner)" "$label"
  test "$(top_value "$ref_key")" = "$canonical_ref" || \
    fail "$label must use $canonical_ref"
  valid_ref "$(top_value "$ref_key")" "$label"
  test "$(record_value "$file" "$label owner")" = "$(top_value risk_owner)" || \
    fail "$file $label owner must match risk_owner"
  finding_ids=$(record_value "$file" "$label finding IDs")
  echo "$finding_ids" | grep -E 'FND-[A-Za-z0-9-]+' >/dev/null || \
    fail "$file $label must name accepted finding IDs"
  require_record_length "$file" "$label scope" 8
  require_record_length "$file" "$label rationale" 20
  require_timestamp "$file" "$label timestamp"
  grep -Fqx "<!-- kaari-risk:$kind status:$marker_status -->" "$ROOT/$file" || \
    fail "$file $label marker is not $marker_status"
}

maker=$(top_value maker_identity)
critic=$(top_value critic_identity)
completed=0
incomplete_seen=false
active_count=0
first_incomplete=0

while IFS='|' read -r order id status completed_by evidence; do
  test -n "$order" && test -n "$id" && test -n "$status" && \
    test -n "$completed_by" && test -n "$evidence" || fail "step $order has incomplete state"

  case "$evidence" in
    *#*) ;;
    *) fail "step $order evidence must include a per-step anchor" ;;
  esac
  evidence_file=${evidence%%#*}
  evidence_anchor=${evidence#*#}
  case "$evidence_file" in
    ''|/*|../*|*/../*|*/..) fail "step $order has unsafe evidence path: $evidence_file" ;;
  esac
  test "$evidence_anchor" = "$id" || fail "step $order evidence anchor must equal its ID"

  case "$status" in
    complete)
      test "$incomplete_seen" = false || fail "step $order is complete after an incomplete earlier step"
      named "$maker" || fail "maker_identity must be resolved before completing a step"
      named "$critic" || fail "critic_identity must be resolved before completing a step"
      test "$maker" != "$critic" || fail "maker and critic identities must differ"
      expected_role=$(awk -F'|' -v wanted="$order" '$1 == wanted { print $3; exit }' "$FLOW_STEPS")
      case "$expected_role" in
        product-maker) expected_actor=$maker ;;
        product-critic) expected_actor=$critic ;;
        *) fail "step $order has unknown canonical role: $expected_role" ;;
      esac
      test "$completed_by" = "$expected_actor" || \
        fail "step $order must be completed by $expected_role identity $expected_actor"
      test -s "$ROOT/$evidence_file" || fail "step $order evidence is missing or empty: $evidence_file"
      grep -Fqx "<!-- kaari-step:$id status:complete -->" "$ROOT/$evidence_file" || \
        fail "step $order evidence marker is not complete: $evidence"
      verify_content "$evidence_file" "$id"
      completed=$((completed + 1))
      ;;
    in_progress|blocked)
      test "$completed_by" = unresolved || fail "active step $order cannot claim completion ownership"
      active_count=$((active_count + 1))
      test "$first_incomplete" -ne 0 || first_incomplete=$order
      incomplete_seen=true
      ;;
    pending)
      test "$completed_by" = unresolved || fail "pending step $order cannot claim completion ownership"
      test "$first_incomplete" -ne 0 || first_incomplete=$order
      incomplete_seen=true
      ;;
    *) fail "step $order has invalid status: $status" ;;
  esac
done <"$RUN_STEPS"

current_step=$(top_value current_step)
test -n "$current_step" || fail "current_step is missing"
if test "$completed" -eq 19; then
  test "$current_step" -eq 19 || fail "a completed run must keep current_step at 19"
  test "$active_count" -eq 0 || fail "a completed run cannot have an active step"
else
  test "$active_count" -eq 1 || fail "an incomplete run must have exactly one in_progress or blocked step"
  test "$current_step" -eq "$first_incomplete" || fail "current_step must be the first incomplete step ($first_incomplete)"
fi

if test "$(status_at 5)" = complete; then
  research_gate=$(top_value research_gate)
  case "$research_gate" in
    approved|approved_with_uncertainty) ;;
    *) fail "step 5 requires an approved human research/direction gate" ;;
  esac
  human_owner "$(top_value decision_owner)" "step 5"
  test "$(top_value research_decision_ref)" = 'RESEARCH.md#named-human-decision' || \
    fail "step 5 decision must use RESEARCH.md#named-human-decision"
  valid_ref "$(top_value research_decision_ref)" "step 5 decision"
  test "$(record_value RESEARCH.md 'Gate decision owner')" = "$(top_value decision_owner)" || \
    fail "RESEARCH.md gate owner must match decision_owner"
  require_record_length RESEARCH.md 'Gate scope' 8
  require_record_length RESEARCH.md 'Gate rationale' 20
  require_timestamp RESEARCH.md 'Gate timestamp'
  grep -Fqx "<!-- kaari-decision:research status:$research_gate -->" "$ROOT/RESEARCH.md" || \
    fail "step 5 human decision marker does not match research_gate"
  test "$(top_value research_critic_review)" = passed || \
    fail "step 5 requires the independent research synthesis critique"
  grep -Fqx "<!-- kaari-checkpoint:research_synthesis_critique status:complete by:$critic -->" "$ROOT/REVIEW.md" || \
    fail "step 5 critic checkpoint is not complete in REVIEW.md"
  verify_content REVIEW.md research_synthesis_critique
  test -s "$ROOT/SOURCES.yaml" || fail "step 5 requires the claim-level SOURCES.yaml register"
  grep -Fqx '  status: complete' "$ROOT/SOURCES.yaml" || \
    fail "step 5 requires SOURCES.yaml register status complete"
  sh "$SKILL_DIR/../product-research/scripts/check-sources.sh" "$ROOT/SOURCES.yaml" >/dev/null || \
    fail "step 5 source register failed substantive validation"
  while IFS='|' read -r track label; do
    marker=$(grep -E "^<!-- kaari-track:$track status:(complete|not_applicable) -->$" "$ROOT/RESEARCH.md" || true)
    test -n "$marker" || fail "step 5 requires a disposition for research track: $track"
    require_source_ids "$label track source IDs" 1
    case "$marker" in
      *status:not_applicable*) require_record_length RESEARCH.md "$label track rationale" 20 ;;
    esac
  done <<'EOF'
user|User
sector|Sector
competitor|Competitor
product_flow|Product flow
visual|Visual
EOF
  for territory in 1 2 3; do
    grep -Fqx "<!-- kaari-territory:$territory status:complete -->" "$ROOT/RESEARCH.md" || \
      fail "step 5 requires three completed visual territories"
    require_source_ids "Territory $territory source IDs" 2
  done
fi

if test "$(status_at 7)" = complete; then
  case $(top_value assumption_review) in
    passed) ;;
    accepted_with_risk)
      check_risk_decision assumption REVIEW.md 'Assumption risk' assumption_risk_ref \
        'REVIEW.md#assumption-risk-decision' accepted
      ;;
    *) fail "step 7 requires an independent assumption review outcome" ;;
  esac
fi

if test "$(status_at 14)" = complete; then
  case $(top_value accessibility_review) in
    passed) ;;
    accepted_with_risk)
      check_risk_decision accessibility REVIEW.md 'Accessibility risk' accessibility_risk_ref \
        'REVIEW.md#accessibility-risk-decision' accepted
      ;;
    *) fail "step 14 requires an independent accessibility review outcome" ;;
  esac
fi

check_technical_decision() {
  technical_gate=$(top_value technical_gate)
  case "$technical_gate" in
    approved|existing_stack_confirmed) ;;
    *) fail "implementation requires an approved technical environment decision" ;;
  esac
  human_owner "$(top_value technical_owner)" "step 16"
  test "$(top_value technical_decision_ref)" = 'PRODUCT.md#16a-technical-environment-decision' || \
    fail "step 16 decision must use PRODUCT.md#16a-technical-environment-decision"
  valid_ref "$(top_value technical_decision_ref)" "step 16 decision"
  test "$(record_value PRODUCT.md 'Technical gate owner')" = "$(top_value technical_owner)" || \
    fail "PRODUCT.md technical gate owner must match technical_owner"
  require_record_length PRODUCT.md 'Technical gate scope' 8
  require_record_length PRODUCT.md 'Technical gate rationale' 20
  require_timestamp PRODUCT.md 'Technical gate timestamp'
  grep -Fqx "<!-- kaari-decision:technical status:$technical_gate -->" "$ROOT/PRODUCT.md" || \
    fail "step 16 technical decision marker does not match technical_gate"
}

if test "$(status_at 16)" = complete; then
  check_technical_decision
  test "$(top_value implementation_verification)" = passed || \
    fail "step 16 requires passed implementation verification, not environment approval alone"
  test "$(top_value implementation_verification_ref)" = 'PRODUCT.md#16b-implementation-and-verification' || \
    fail "implementation verification must use PRODUCT.md#16b-implementation-and-verification"
  valid_ref "$(top_value implementation_verification_ref)" "implementation verification"
  verify_content PRODUCT.md implementation_verification
fi

if test "$(status_at 18)" = complete; then
  case $(top_value independent_evaluation) in
    passed) ;;
    accepted_with_risk)
      check_risk_decision evaluation REVIEW.md 'Evaluation risk' evaluation_risk_ref \
        'REVIEW.md#evaluation-risk-decision' accepted
      ;;
    *) fail "step 18 requires an independent evaluation outcome" ;;
  esac
fi

if test "$(status_at 19)" = complete; then
  release_gate=$(top_value release_gate)
  case "$release_gate" in
    ready|partial_rollout) ;;
    *) fail "step 19 can complete only with a human ready or partial_rollout decision" ;;
  esac
  human_owner "$(top_value release_owner)" "step 19"
  test "$(top_value release_decision_ref)" = 'REVIEW.md#19-release-decision' || \
    fail "step 19 decision must use REVIEW.md#19-release-decision"
  valid_ref "$(top_value release_decision_ref)" "step 19 decision"
  test "$(record_value REVIEW.md 'Release gate owner')" = "$(top_value release_owner)" || \
    fail "REVIEW.md release gate owner must match release_owner"
  require_record_length REVIEW.md 'Release gate scope' 8
  require_record_length REVIEW.md 'Release gate rationale' 20
  require_timestamp REVIEW.md 'Release gate timestamp'
  grep -Fqx "<!-- kaari-decision:release status:$release_gate -->" "$ROOT/REVIEW.md" || \
    fail "step 19 release decision marker does not match release_gate"
fi

case $(top_value risk_tier) in
  high|critical)
    if test "$(status_at 5)" = complete; then
      test "$(top_value domain_risk_gate)" = approved || fail "high/critical work requires an approved domain risk decision"
      check_risk_decision domain RESEARCH.md 'Domain risk' domain_risk_decision_ref \
        'RESEARCH.md#domain-risk-decision' approved
    fi
    ;;
esac

mode=$(top_value work_root_mode)
implementation_path=$(top_value implementation_path)
case "$implementation_path" in
  ''|unknown|unresolved|/*|../*|*/../*|*/..) fail "implementation_path is missing or unsafe" ;;
esac

case "$mode" in
  isolated)
    case "$implementation_path" in
      .|*/*) fail "isolated work roots require one dedicated implementation directory" ;;
    esac
    for entry in "$ROOT"/* "$ROOT"/.[!.]*; do
      test -e "$entry" || continue
      base=$(basename "$entry")
      case "$base" in
        KAARI-RUN.yaml|PRODUCT.md|RESEARCH.md|SOURCES.yaml|REVIEW.md|README.md|.gitignore|.git|inputs|research|design|references|"$implementation_path") ;;
        *) fail "isolated work root contains an unregistered top-level path: $base" ;;
      esac
    done
    implementation_has_files=false
    if test -d "$ROOT/$implementation_path" && \
      test -n "$(find "$ROOT/$implementation_path" -type f ! -name '.*' -size +0c -print -quit)"; then
      implementation_has_files=true
    fi
    if test "$implementation_has_files" = true; then
      test "$current_step" -ge 16 || fail "implementation files exist before step 16"
      check_technical_decision
    fi
    if test "$(status_at 16)" = complete; then
      test "$implementation_has_files" = true || fail "step 16 cannot complete without files under $implementation_path"
    fi
    ;;
  existing_repository)
    if test "$(status_at 2)" = complete; then
      named "$(top_value repository_baseline)" || fail "existing_repository mode requires repository_baseline by step 2"
      test "$(top_value repository_baseline_ref)" = 'PRODUCT.md#repository-baseline' || \
        fail "repository baseline must use PRODUCT.md#repository-baseline"
      valid_ref "$(top_value repository_baseline_ref)" "repository baseline"
    fi
    if test "$(status_at 16)" = complete; then
      test "$(top_value implementation_diff_ref)" = 'PRODUCT.md#implementation-diff' || \
        fail "implementation diff must use PRODUCT.md#implementation-diff"
      valid_ref "$(top_value implementation_diff_ref)" "implementation diff"
    fi
    ;;
  *) fail "work_root_mode must be isolated or existing_repository" ;;
esac

echo "kaari flow valid: $completed/19 complete; current step $current_step"
