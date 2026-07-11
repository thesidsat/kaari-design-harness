#!/usr/bin/env sh
set -eu

SKILL_DIR=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
FLOW="$SKILL_DIR/references/flow.yaml"
DESIGN_CORPUS="$SKILL_DIR/../product-research/references/design-md-corpus.md"
DESIGN_CORPUS_DIGESTS="$SKILL_DIR/../product-research/references/design-md-corpus.sha256"
IMAGE_EVIDENCE="$SKILL_DIR/scripts/image-evidence.mjs"
ROOT=${1:-.}
STATE="$ROOT/KAARI-RUN.yaml"

fail() {
  echo "kaari flow check: $1" >&2
  exit 1
}

test -f "$FLOW" || fail "missing canonical flow: $FLOW"
test -f "$DESIGN_CORPUS" || fail "missing pinned design reference corpus: $DESIGN_CORPUS"
test -f "$DESIGN_CORPUS_DIGESTS" || fail "missing pinned design corpus digests: $DESIGN_CORPUS_DIGESTS"
test -f "$IMAGE_EVIDENCE" || fail "missing decoded image-evidence checker: $IMAGE_EVIDENCE"
command -v node >/dev/null 2>&1 || fail "Node.js 18+ is required for decoded PNG evidence validation"
test -f "$STATE" || fail "missing run state: $STATE"

FLOW_STEPS=$(mktemp "${TMPDIR:-/tmp}/kaari-flow.XXXXXX")
RUN_STEPS=$(mktemp "${TMPDIR:-/tmp}/kaari-run.XXXXXX")
FLOW_KEYS=$(mktemp "${TMPDIR:-/tmp}/kaari-flow-keys.XXXXXX")
RUN_KEYS=$(mktemp "${TMPDIR:-/tmp}/kaari-run-keys.XXXXXX")
CURRENT_BLOCK=$(mktemp "${TMPDIR:-/tmp}/kaari-current-block.XXXXXX")
CANONICAL_BLOCK=$(mktemp "${TMPDIR:-/tmp}/kaari-canonical-block.XXXXXX")
DIGEST_CACHE=$(mktemp -d "${TMPDIR:-/tmp}/kaari-digests.XXXXXX")
trap 'rm -f "$FLOW_STEPS" "$RUN_STEPS" "$FLOW_KEYS" "$RUN_KEYS" "$CURRENT_BLOCK" "$CANONICAL_BLOCK"; rm -rf "$DIGEST_CACHE"' EXIT HUP INT TERM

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
  awk -v requested_key="$1" '
    $0 ~ ("^" requested_key ":[[:space:]]*") {
      value=$0
      sub("^" requested_key ":[[:space:]]*", "", value)
      gsub(/^"|"$/, "", value)
      print value
      exit
    }
  ' "$STATE"
}

require_single_top_key() {
  rst_key=$1
  rst_count=$(awk -v key="$rst_key" '$0 ~ ("^" key ":[[:space:]]*") { count++ } END { print count+0 }' "$STATE")
  test "$rst_count" -eq 1 || fail "run state must contain exactly one top-level $rst_key key"
}

for key in schema_version flow_version current_step execution_mode execution_mode_ref \
  mode_revision mode_effective_from_step mode_production_ceiling autonomy_ever_enabled \
  autonomy_authorization_ref autonomous_decisions_ratified autonomous_ratification_ref \
  work_root_mode implementation_path maker_identity critic_identity runtime_kind \
  maker_runtime_task_id decision_owner \
  technical_owner release_owner risk_owner domain jurisdiction risk_tier production_intent \
  research_gate research_decision_ref research_decision_authority research_decision_actor \
  technical_gate technical_decision_ref technical_decision_authority technical_decision_actor \
  design_readiness_gate design_readiness_decision_ref design_readiness_decision_authority \
  design_readiness_decision_actor design_readiness_critic_review \
  release_gate release_decision_ref release_decision_authority release_decision_actor; do
  require_single_top_key "$key"
done

flow_schema=$(awk '/^schema_version:/ { print $2; exit }' "$FLOW")
flow_version=$(awk '/^flow_version:/ { print $2; exit }' "$FLOW")
flow_authority=$(awk '/^authority:/ { print $2; exit }' "$FLOW")
test "$flow_schema" = 3 || fail "canonical flow schema must be 3"
test "$flow_version" = 3.1.0 || fail "canonical flow version must be 3.1.0"
test "$flow_authority" = canonical || fail "canonical flow authority must be canonical"
test "$(top_value schema_version)" = "$flow_schema" || fail "run schema_version does not match canonical flow"
test "$(top_value flow_version)" = "$flow_version" || fail "run flow_version does not match canonical flow"

named() {
  case ${1:-} in
    ''|unknown|unresolved|null|not_applicable) return 1 ;;
    *) return 0 ;;
  esac
}

status_at() {
  awk -F'|' -v requested_order="$1" '$1 == requested_order { print $3; exit }' "$RUN_STEPS"
}

external_owner() {
  eo_owner=$1
  eo_label=$2
  named "$eo_owner" || fail "$eo_label requires a named external owner"
  test "$eo_owner" != "$maker" && test "$eo_owner" != "$critic" || \
    fail "$eo_label owner must differ from maker and critic identities"
}

exact_marker() {
  em_file=$1
  em_expected=$2
  em_prefix=$3
  em_label=$4
  em_expected_count=$(awk -v line="$em_expected" '$0 == line { count++ } END { print count+0 }' "$ROOT/$em_file")
  em_prefix_count=$(awk -v prefix="$em_prefix" 'index($0, prefix) == 1 { count++ } END { print count+0 }' "$ROOT/$em_file")
  test "$em_expected_count" -eq 1 || fail "$em_label expected marker is missing or duplicated"
  test "$em_prefix_count" -eq 1 || fail "$em_label has conflicting or duplicate markers"
}

valid_ref() {
  vr_ref=$1
  vr_label=$2
  named "$vr_ref" || fail "$vr_label requires a scoped evidence reference"
  case "$vr_ref" in
    *#*) ;;
    *) fail "$vr_label reference must include file and anchor: $vr_ref" ;;
  esac
  vr_file=${vr_ref%%#*}
  vr_anchor=${vr_ref#*#}
  case "$vr_file" in
    ''|/*|../*|*/../*|*/..) fail "$vr_label has an unsafe reference: $vr_ref" ;;
  esac
  test -n "$vr_anchor" || fail "$vr_label reference has an empty anchor"
  test -s "$ROOT/$vr_file" || fail "$vr_label reference file is missing or empty: $vr_file"
  vr_anchor_count=$(awk -v line="<!-- kaari-anchor:$vr_anchor -->" '$0 == line { count++ } END { print count+0 }' "$ROOT/$vr_file")
  test "$vr_anchor_count" -eq 1 || fail "$vr_label reference anchor is missing or duplicated: $vr_ref"
}

record_value() {
  rv_file=$1
  rv_label=$2
  awk -v prefix="- $rv_label:" '
    index($0, prefix) == 1 {
      value=substr($0, length(prefix) + 1)
      sub(/^[[:space:]]*/, "", value)
      print value
      exit
    }
  ' "$ROOT/$rv_file"
}

require_record() {
  rr_file=$1
  rr_label=$2
  rr_value=$(record_value "$rr_file" "$rr_label")
  named "$rr_value" || fail "$rr_file must record $rr_label"
}

require_record_length() {
  rrl_file=$1
  rrl_label=$2
  rrl_minimum=$3
  rrl_value=$(record_value "$rrl_file" "$rrl_label")
  named "$rrl_value" || fail "$rrl_file must record $rrl_label"
  test "${#rrl_value}" -ge "$rrl_minimum" || fail "$rrl_file $rrl_label is too short to be reviewable"
}

require_timestamp() {
  rt_file=$1
  rt_label=$2
  rt_value=$(record_value "$rt_file" "$rt_label")
  echo "$rt_value" | grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(Z|[+-][0-9]{2}:[0-9]{2})$' >/dev/null || \
    fail "$rt_file $rt_label must be an RFC3339 timestamp"
}

timestamp_seconds() {
  node -e '
    const value = Date.parse(process.argv[1]);
    if (!Number.isFinite(value)) process.exit(1);
    process.stdout.write(String(Math.floor(value / 1000)));
  ' "$1"
}

require_timestamp_order() {
  rto_earlier=$1
  rto_later=$2
  rto_relation=$3
  rto_label=$4
  rto_earlier_seconds=$(timestamp_seconds "$rto_earlier") || \
    fail "$rto_label has an invalid earlier timestamp"
  rto_later_seconds=$(timestamp_seconds "$rto_later") || \
    fail "$rto_label has an invalid later timestamp"
  case "$rto_relation" in
    strict)
      test "$rto_earlier_seconds" -lt "$rto_later_seconds" || \
        fail "$rto_label requires the first event to finish before the next begins"
      ;;
    nondecreasing)
      test "$rto_earlier_seconds" -le "$rto_later_seconds" || \
        fail "$rto_label cannot precede its required critic evidence"
      ;;
    *) fail "unknown timestamp relation: $rto_relation" ;;
  esac
}

critic_receipt_field() {
  crf_id=$1
  crf_column=$2
  awk -F'|' -v wanted="$crf_id" -v column="$crf_column" '
    function trim(value) {
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      return value
    }
    trim($2) == wanted { print trim($(column + 1)); exit }
  ' "$ROOT/REVIEW.md"
}

critic_result_value() {
  crv_key=$1
  awk -F'|' -v key="$crv_key" '
    function trim(value) {
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      return value
    }
    {
      for (index_value=1; index_value<=NF; index_value++) {
        field=trim($index_value)
        if (index_value == 1) sub(/^- Critic result:[[:space:]]*/, "", field)
        prefix=key ":"
        if (index(field, prefix) == 1) {
          count++
          value=substr(field, length(prefix) + 1)
        }
      }
    }
    END {
      if (count != 1) exit 2
      print value
    }
  '
}

require_critic_receipt() {
  rcr_id=$1
  rcr_checkpoint=$2
  rcr_expected_digest=${3:-}
  rcr_expected_outcome=${4:-}
  echo "$rcr_expected_digest" | grep -E '^[a-fA-F0-9]{64}$' >/dev/null || \
    fail "$rcr_checkpoint requires a validator-computed expected package digest"
  echo "$rcr_id" | grep -E '^CRIT-[A-Za-z0-9-]+$' >/dev/null || \
    fail "$rcr_checkpoint requires a CRIT-* runtime receipt ID"
  rcr_count=$(awk -F'|' -v wanted="$rcr_id" '
    function trim(value) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", value); return value }
    trim($2) == wanted { count++ }
    END { print count+0 }
  ' "$ROOT/REVIEW.md")
  test "$rcr_count" -eq 1 || fail "critic receipt $rcr_id must occur exactly once"
  test "$(critic_receipt_field "$rcr_id" 2)" = "$rcr_checkpoint" || \
    fail "critic receipt $rcr_id must bind checkpoint $rcr_checkpoint"
  rcr_runtime=$(critic_receipt_field "$rcr_id" 3)
  test "$rcr_runtime" = "$(top_value runtime_kind)" || \
    fail "critic receipt $rcr_id runtime must match KAARI-RUN.yaml"
  case "$rcr_runtime" in
    codex|claude_code) ;;
    custom-*)
      echo "$rcr_runtime" | grep -E '^custom-[a-z0-9]+(-[a-z0-9]+)*$' >/dev/null || \
        fail "critic receipt $rcr_id custom runtime must be a lowercase hyphen-delimited slug"
      ;;
    *) fail "critic receipt $rcr_id runtime must be codex, claude_code, or a custom-* instruction runtime" ;;
  esac
  test "$(critic_receipt_field "$rcr_id" 4)" = product-critic || \
    fail "critic receipt $rcr_id must come from product-critic"
  rcr_model=$(critic_receipt_field "$rcr_id" 5)
  named "$rcr_model" || fail "critic receipt $rcr_id requires a configured model"
  if test "$rcr_runtime" = claude_code; then
    echo "$rcr_model" | grep -Ei '(^opus$|claude-.*opus)' >/dev/null || \
      fail "Claude Code critic receipt $rcr_id must configure Opus"
  fi
  test "$(critic_receipt_field "$rcr_id" 6)" = "$(top_value maker_runtime_task_id)" || \
    fail "critic receipt $rcr_id parent task must match the maker runtime task"
  rcr_agent_id=$(critic_receipt_field "$rcr_id" 7)
  named "$rcr_agent_id" || fail "critic receipt $rcr_id requires a runtime agent ID"
  test "$rcr_agent_id" != "$(top_value maker_runtime_task_id)" || \
    fail "critic receipt $rcr_id cannot reuse the maker runtime task"
  for rcr_date_column in 8 9; do
    critic_receipt_field "$rcr_id" "$rcr_date_column" | \
      grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$' >/dev/null || \
      fail "critic receipt $rcr_id requires UTC RFC3339 start and completion timestamps"
  done
  rcr_started=$(critic_receipt_field "$rcr_id" 8)
  rcr_completed=$(critic_receipt_field "$rcr_id" 9)
  require_timestamp_order "$rcr_started" "$rcr_completed" strict \
    "critic receipt $rcr_id execution"
  rcr_digest=$(critic_receipt_field "$rcr_id" 10)
  echo "$rcr_digest" | grep -E '^[a-fA-F0-9]{64}$' >/dev/null || \
    fail "critic receipt $rcr_id requires an input package SHA-256"
  test "$rcr_digest" = "$rcr_expected_digest" || \
    fail "critic receipt $rcr_id reviewed a different package digest"
  rcr_result_ref=$(critic_receipt_field "$rcr_id" 11)
  test "$rcr_result_ref" = "REVIEW.md#critic-result-$rcr_id" || \
    fail "critic receipt $rcr_id requires a local imported result anchor"
  valid_ref "$rcr_result_ref" "critic receipt $rcr_id result"
  rcr_result_anchor="<!-- kaari-anchor:critic-result-$rcr_id -->"
  rcr_result_anchor_count=$(awk -v anchor="$rcr_result_anchor" '$0 == anchor { count++ } END { print count+0 }' \
    "$ROOT/REVIEW.md")
  test "$rcr_result_anchor_count" -eq 1 || \
    fail "critic result $rcr_id requires exactly one local result anchor"
  rcr_result=$(awk -v anchor="$rcr_result_anchor" '
    $0 == anchor { found=1; next }
    found && NF { print; exit }
  ' "$ROOT/REVIEW.md")
  test "$(printf '%s\n' "$rcr_result" | awk -F'|' '{ print NF }')" -eq 7 || \
    fail "critic result $rcr_id must contain exactly seven bound fields"
  rcr_result_receipt=$(printf '%s\n' "$rcr_result" | critic_result_value receipt_id) || \
    fail "critic result $rcr_id requires exactly one receipt_id field"
  rcr_result_checkpoint=$(printf '%s\n' "$rcr_result" | critic_result_value checkpoint) || \
    fail "critic result $rcr_id requires exactly one checkpoint field"
  rcr_result_agent=$(printf '%s\n' "$rcr_result" | critic_result_value critic_agent_id) || \
    fail "critic result $rcr_id requires exactly one critic_agent_id field"
  rcr_result_digest=$(printf '%s\n' "$rcr_result" | critic_result_value input_package_sha256) || \
    fail "critic result $rcr_id requires exactly one input_package_sha256 field"
  rcr_result_outcome=$(printf '%s\n' "$rcr_result" | critic_result_value outcome) || \
    fail "critic result $rcr_id requires exactly one outcome field"
  rcr_result_findings=$(printf '%s\n' "$rcr_result" | critic_result_value findings) || \
    fail "critic result $rcr_id requires exactly one findings field"
  rcr_result_transcript=$(printf '%s\n' "$rcr_result" | critic_result_value runtime_transcript) || \
    fail "critic result $rcr_id requires exactly one runtime_transcript field"
  test "$rcr_result_receipt" = "$rcr_id" && \
    test "$rcr_result_checkpoint" = "$rcr_checkpoint" && \
    test "$rcr_result_agent" = "$rcr_agent_id" && \
    test "$rcr_result_digest" = "$rcr_digest" || \
    fail "critic result $rcr_id does not bind its receipt, checkpoint, agent, and input digest"
  case "$rcr_result_outcome" in
    passed|changes_required|accepted_with_risk) ;;
    *) fail "critic result $rcr_id has an unsupported or empty outcome" ;;
  esac
  echo "$rcr_result_findings" | \
    grep -E '^(none|FND-[A-Za-z0-9-]+([,;][[:space:]]*FND-[A-Za-z0-9-]+)*)$' >/dev/null || \
    fail "critic result $rcr_id findings must be none or an explicit FND-* set"
  case "$rcr_result_outcome:$rcr_result_findings" in
    changes_required:none|accepted_with_risk:none)
      fail "critic result $rcr_id outcome requires explicit finding IDs"
      ;;
  esac
  if test -n "$rcr_expected_outcome"; then
    test "$rcr_result_outcome" = "$rcr_expected_outcome" || \
      fail "critic result $rcr_id must record outcome $rcr_expected_outcome"
  fi
  rcr_verification=$(critic_receipt_field "$rcr_id" 12)
  case "$rcr_verification" in
    verified_hook)
      case "$rcr_result_transcript" in
        hook://"$rcr_agent_id"/?*) ;;
        *) fail "critic result $rcr_id hook transcript must bind its runtime agent ID" ;;
      esac
      ;;
    runtime_child_thread)
      case "$rcr_result_transcript" in
        runtime://"$rcr_agent_id"/?*) ;;
        *) fail "critic result $rcr_id runtime transcript must bind its child agent ID" ;;
      esac
      ;;
    *) fail "critic receipt $rcr_id requires verified_hook or runtime_child_thread evidence" ;;
  esac
}

check_critic_receipt_uniqueness() {
  awk -F'|' '
    function trim(value) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", value); return value }
    trim($2) ~ /^CRIT-/ {
      receipt=trim($2); agent=trim($8); result=trim($12)
      if (seen_receipt[receipt]++) exit 2
      if (seen_agent[agent]++) exit 3
      if (seen_result[result]++) exit 4
    }
  ' "$ROOT/REVIEW.md" || fail "critic receipt IDs and runtime agent IDs must be unique per launch"
}

check_autonomy_authorization() {
  test "$(top_value autonomy_ever_enabled)" = true || \
    fail "autonomous decisions require autonomy_ever_enabled: true"
  test "$(top_value autonomy_authorization_ref)" = 'PRODUCT.md#autonomy-authorization' || \
    fail "autonomous decisions require PRODUCT.md#autonomy-authorization"
  valid_ref "$(top_value autonomy_authorization_ref)" "autonomous authorization"
  authorizer=$(record_value PRODUCT.md 'Autonomous authorized by')
  external_owner "$authorizer" "autonomous authorization"
  require_record_length PRODUCT.md 'Autonomous authorization source' 8
  require_record_length PRODUCT.md 'Autonomous scope' 8
  require_record_length PRODUCT.md 'Autonomous constraints' 20
  require_record_length PRODUCT.md 'Autonomous rationale' 20
  require_timestamp PRODUCT.md 'Autonomous timestamp'
  exact_marker PRODUCT.md '<!-- kaari-authorization:autonomous status:complete -->' \
    '<!-- kaari-authorization:autonomous ' 'autonomous authorization'
}

check_mode_record() {
  test "$(top_value execution_mode_ref)" = 'PRODUCT.md#execution-mode' || \
    fail "execution mode must use PRODUCT.md#execution-mode"
  valid_ref "$(top_value execution_mode_ref)" "execution mode"

  revision=$(top_value mode_revision)
  effective=$(top_value mode_effective_from_step)
  echo "$revision" | grep -E '^[1-9][0-9]*$' >/dev/null || fail "mode_revision must be a positive integer"
  echo "$effective" | grep -E '^([1-9]|1[0-9])$' >/dev/null || fail "mode_effective_from_step must be 1..19"
  test "$effective" -le "$current_step" || fail "mode switch cannot take effect after the current step"

  test "$(record_value PRODUCT.md 'Execution mode')" = "$execution_mode" || \
    fail "PRODUCT.md execution mode must match KAARI-RUN.yaml"
  test "$(record_value PRODUCT.md 'Mode revision')" = "$revision" || \
    fail "PRODUCT.md mode revision must match KAARI-RUN.yaml"
  test "$(record_value PRODUCT.md 'Effective from step')" = "$effective" || \
    fail "PRODUCT.md effective mode step must match KAARI-RUN.yaml"
  external_owner "$(record_value PRODUCT.md 'Mode authorized by')" "execution mode"
  require_record_length PRODUCT.md 'Authorization source' 8
  require_record_length PRODUCT.md 'Run scope' 8
  require_record_length PRODUCT.md 'Mode rationale' 20
  require_timestamp PRODUCT.md 'Mode timestamp'

  ceiling=$(top_value mode_production_ceiling)
  test "$(record_value PRODUCT.md 'Production ceiling')" = "$ceiling" || \
    fail "PRODUCT.md production ceiling must match KAARI-RUN.yaml"
  case "$execution_mode" in
    human_gated)
      test "$ceiling" = external_release_decision || \
        fail "human_gated mode requires external_release_decision ceiling"
      ;;
    autonomous)
      test "$ceiling" = non_production || fail "autonomous mode requires a non_production ceiling"
      test "$(top_value production_intent)" = non_production || \
        fail "autonomous mode requires production_intent: non_production"
      check_autonomy_authorization
      ;;
  esac

  previous=$(record_value PRODUCT.md 'Previous mode')
  if test "$revision" -eq 1; then
    test "$previous" = none || fail "mode revision 1 must record Previous mode: none"
  else
    case "$previous" in
      human_gated|autonomous) ;;
      *) fail "a mode switch must record the previous mode" ;;
    esac
    test "$previous" != "$execution_mode" || fail "a mode switch must change the mode"
  fi
  awk -F'|' -v expected="$revision" -v current_mode="$execution_mode" \
      -v current_effective="$effective" -v current_previous="$previous" '
    function trim(value) {
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      return value
    }
    /^\| Revision \| Effective from step \|/ { inside=1; next }
    inside && /^\|---/ { next }
    inside && /^### / { inside=0 }
    inside && /^\|/ {
      revision=trim($2)
      if (revision == "") next
      effective=trim($3); from=trim($4); to=trim($5)
      authorization=trim($6); scope=trim($7); rationale=trim($8); timestamp=trim($9)
      count++
      if (revision != count) invalid=1
      if (effective !~ /^([1-9]|1[0-9])$/) invalid=1
      if (count == 1 && effective + 0 != 1) invalid=1
      if (count > 1 && effective + 0 <= previous_effective + 0) invalid=1
      if (to !~ /^(human_gated|autonomous)$/) invalid=1
      if (count == 1 && from != "none") invalid=1
      if (count > 1 && from != previous_to) invalid=1
      if (count > 1 && from == to) invalid=1
      if (authorization == "" || scope == "" || length(rationale) < 20 || timestamp == "") invalid=1
      previous_to=to
      previous_effective=effective
      if (count == expected && (to != current_mode || effective != current_effective || from != current_previous)) invalid=1
    }
    END { if (!inside && count == 0) invalid=1; if (count != expected || invalid) exit 1 }
  ' "$ROOT/PRODUCT.md" || fail "PRODUCT.md mode history must contain sequential, append-only revisions matching the current mode"
  history_has_autonomy=$(awk -F'|' '
    function trim(value) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", value); return value }
    /^\| Revision \| Effective from step \|/ { inside=1; next }
    inside && /^### / { inside=0 }
    inside && /^\|/ && trim($5) == "autonomous" { found=1 }
    END { print found ? "true" : "false" }
  ' "$ROOT/PRODUCT.md")
  test "$history_has_autonomy" = "$(top_value autonomy_ever_enabled)" || \
    fail "autonomy_ever_enabled must match the mode history"
  exact_marker PRODUCT.md "<!-- kaari-mode mode:$execution_mode revision:$revision status:active -->" \
    '<!-- kaari-mode ' 'execution mode'
}

mode_at_step() {
  mas_wanted=$1
  awk -F'|' -v wanted="$mas_wanted" '
    function trim(value) {
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      return value
    }
    /^\| Revision \| Effective from step \|/ { inside=1; next }
    inside && /^\|---/ { next }
    inside && /^### / { inside=0 }
    inside && /^\|/ {
      effective=trim($3); to=trim($5)
      if (effective != "" && effective + 0 <= wanted + 0) resolved=to
    }
    END { print resolved }
  ' "$ROOT/PRODUCT.md"
}

csv_values() {
  printf '%s\n' "$1" | awk -F',' '
    {
      for (i=1; i<=NF; i++) {
        value=$i
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
        if (value != "") print value
      }
    }
  '
}

require_exact_csv_set() {
  recs_actual=$1
  recs_expected=$2
  recs_label=$3
  recs_actual_sorted=$(csv_values "$recs_actual" | sort -u)
  recs_expected_sorted=$(printf '%s\n' "$recs_expected" | awk 'NF' | sort -u)
  recs_actual_count=$(csv_values "$recs_actual" | awk 'NF { n++ } END { print n+0 }')
  recs_unique_count=$(printf '%s\n' "$recs_actual_sorted" | awk 'NF { n++ } END { print n+0 }')
  test "$recs_actual_count" -eq "$recs_unique_count" || fail "$recs_label contains duplicate values"
  test "$recs_actual_sorted" = "$recs_expected_sorted" || fail "$recs_label must bind the exact required set"
}

require_exact_id_set() {
  reis_file=$1
  reis_actual_label=$2
  reis_expected_file=$3
  reis_expected_label=$4
  reis_prefix=$5
  reis_actual=$(record_ids "$reis_file" "$reis_actual_label" "$reis_prefix")
  reis_expected=$(record_ids "$reis_expected_file" "$reis_expected_label" "$reis_prefix")
  test "$reis_actual" = "$reis_expected" || \
    fail "$reis_file $reis_actual_label must match $reis_expected_file $reis_expected_label exactly"
}

check_ratification() {
  test "$(top_value autonomous_decisions_ratified)" = complete || \
    fail "production release after autonomous decisions requires human ratification"
  test "$(top_value autonomous_ratification_ref)" = \
    'PRODUCT.md#autonomous-decision-ratification' || \
    fail "autonomous decision ratification must use PRODUCT.md#autonomous-decision-ratification"
  valid_ref "$(top_value autonomous_ratification_ref)" "autonomous decision ratification"
  external_owner "$(record_value PRODUCT.md 'Ratification owner')" "autonomous decision ratification"
  rat_refs=$(record_value PRODUCT.md 'Ratified decision references')
  csv_values "$rat_refs" | while IFS= read -r rat_ref; do
    valid_ref "$rat_ref" "ratified decision"
  done
  if test "$(mode_at_step 5)" = autonomous; then
    csv_values "$rat_refs" | grep -Fx 'RESEARCH.md#direction-decision' >/dev/null || \
      fail "ratification must include the autonomous direction decision"
  fi
  if test "$(mode_at_step 11)" = autonomous; then
    csv_values "$rat_refs" | grep -Fx 'REVIEW.md#design-readiness-critique' >/dev/null || \
      fail "ratification must include the autonomous design-readiness decision"
  fi
  if test "$(mode_at_step 16)" = autonomous; then
    csv_values "$rat_refs" | grep -Fx 'PRODUCT.md#16a-technical-environment-decision' >/dev/null || \
      fail "ratification must include the autonomous technical decision"
  fi
  require_record_length PRODUCT.md 'Ratification scope' 8
  require_record_length PRODUCT.md 'Ratification rationale' 20
  require_timestamp PRODUCT.md 'Ratification timestamp'
  exact_marker PRODUCT.md '<!-- kaari-ratification status:complete -->' \
    '<!-- kaari-ratification ' 'autonomous decision ratification'
}

verify_content() {
  vc_evidence_file=$1
  vc_content_id=$2
  case "$vc_evidence_file" in
    PRODUCT.md) vc_canonical="$SKILL_DIR/assets/PRODUCT.md" ;;
    REVIEW.md) vc_canonical="$SKILL_DIR/assets/REVIEW.md" ;;
    RESEARCH.md) vc_canonical="$SKILL_DIR/../product-research/assets/RESEARCH.md" ;;
    *) fail "no canonical living-record template for $vc_evidence_file" ;;
  esac
  vc_start="<!-- kaari-content:$vc_content_id:start -->"
  vc_end="<!-- kaari-content:$vc_content_id:end -->"
  test "$(grep -Fxc "$vc_start" "$ROOT/$vc_evidence_file")" -eq 1 && \
    test "$(grep -Fxc "$vc_end" "$ROOT/$vc_evidence_file")" -eq 1 || \
    fail "$vc_evidence_file must contain exactly one $vc_content_id content boundary pair"
  awk -v start="$vc_start" -v end="$vc_end" '
    $0 == start { inside=1; found=1; next }
    $0 == end && inside { inside=0; closed=1; exit }
    inside { print }
    END { if (!found || !closed) exit 2 }
  ' "$ROOT/$vc_evidence_file" >"$CURRENT_BLOCK" || fail "$vc_evidence_file lacks the $vc_content_id content boundary"
  awk -v start="$vc_start" -v end="$vc_end" '
    $0 == start { inside=1; found=1; next }
    $0 == end && inside { inside=0; closed=1; exit }
    inside { print }
    END { if (!found || !closed) exit 2 }
  ' "$vc_canonical" >"$CANONICAL_BLOCK" || fail "canonical template lacks the $vc_content_id content boundary"
  ! grep -Fqx "<!-- kaari-placeholder:$vc_content_id -->" "$CURRENT_BLOCK" || \
    fail "$vc_evidence_file still contains the $vc_content_id placeholder"
  ! cmp -s "$CURRENT_BLOCK" "$CANONICAL_BLOCK" || \
    fail "$vc_evidence_file $vc_content_id content is unchanged from the template"
  vc_added_words=$(diff "$CANONICAL_BLOCK" "$CURRENT_BLOCK" | sed -n 's/^> //p' | grep -v '^<!-- kaari-' | wc -w | tr -d ' ')
  test "$vc_added_words" -ge 20 || \
    fail "$vc_evidence_file $vc_content_id needs at least 20 words of new reviewable evidence"
}

require_source_ids_in() {
  rsi_file=$1
  rsi_label=$2
  rsi_minimum=$3
  rsi_value=$(record_value "$rsi_file" "$rsi_label")
  rsi_ids=$(printf '%s\n' "$rsi_value" | grep -Eo 'SRC-[A-Za-z0-9-]+' | sort -u || true)
  rsi_count=$(printf '%s\n' "$rsi_ids" | awk 'NF { count++ } END { print count+0 }')
  test "$rsi_count" -ge "$rsi_minimum" || fail "$rsi_file $rsi_label requires at least $rsi_minimum source ID(s)"
  printf '%s\n' "$rsi_ids" | while IFS= read -r rsi_source_id; do
    test -n "$rsi_source_id" || continue
    grep -Eq "^  - id: \"?$rsi_source_id\"?$" "$ROOT/SOURCES.yaml" || \
      fail "$rsi_file references missing source ID: $rsi_source_id"
  done
}

require_source_ids() {
  require_source_ids_in RESEARCH.md "$1" "$2"
}

require_distinct_source_publishers() {
  rdsp_file=$1
  rdsp_label=$2
  rdsp_minimum=$3
  rdsp_ids=$(record_value "$rdsp_file" "$rdsp_label" | grep -Eo 'SRC-[A-Za-z0-9-]+' | sort -u || true)
  rdsp_publishers=$(for rdsp_source_id in $rdsp_ids; do
    awk -v wanted="$rdsp_source_id" '
      /^  - id:/ {
        current=$0
        sub(/^  - id:[[:space:]]*/, "", current)
        gsub(/^"|"$/, "", current)
        matched=(current == wanted)
        next
      }
      matched && /^    author_publisher_owner:/ {
        value=$0
        sub(/^    author_publisher_owner:[[:space:]]*/, "", value)
        gsub(/^"|"$/, "", value)
        print value
        exit
      }
    ' "$ROOT/SOURCES.yaml"
  done | awk 'NF' | sort -u)
  rdsp_count=$(printf '%s\n' "$rdsp_publishers" | awk 'NF { count++ } END { print count+0 }')
  test "$rdsp_count" -ge "$rdsp_minimum" || \
    fail "$rdsp_file $rdsp_label requires at least $rdsp_minimum independent publishers/owners"
}

source_field() {
  sf_source_id=$1
  sf_field=$2
  awk -v wanted="$sf_source_id" -v field="$sf_field" '
    /^  - id:/ {
      current=$0
      sub(/^  - id:[[:space:]]*/, "", current)
      gsub(/^"|"$/, "", current)
      matched=(current == wanted)
      next
    }
    matched && $0 ~ ("^    " field ":[[:space:]]*") {
      value=$0
      sub("^    " field ":[[:space:]]*", "", value)
      gsub(/^"|"$/, "", value)
      print value
      exit
    }
  ' "$ROOT/SOURCES.yaml"
}

observation_field() {
  of_id=$1
  of_field=$2
  awk -v wanted="$of_id" -v field="$of_field" '
    $0 == "observations:" { in_observations=1; next }
    $0 == "claims:" { in_observations=0; found=0 }
    in_observations && /^  - id:/ {
      current=$0
      sub(/^  - id:[[:space:]]*/, "", current)
      gsub(/^"|"$/, "", current)
      found=(current == wanted)
      next
    }
    found && $0 ~ ("^    " field ":[[:space:]]*") {
      value=$0
      sub("^    " field ":[[:space:]]*", "", value)
      gsub(/^"|"$/, "", value)
      print value
      exit
    }
  ' "$ROOT/SOURCES.yaml"
}

require_interface_observations_in() {
  rio_file=$1
  rio_label=$2
  rio_minimum=$3
  rio_ids=$(record_ids "$rio_file" "$rio_label" OBS)
  rio_count=$(printf '%s\n' "$rio_ids" | awk 'NF { n++ } END { print n+0 }')
  test "$rio_count" -ge "$rio_minimum" || \
    fail "$rio_file $rio_label requires at least $rio_minimum interface-system observation ID(s)"
  for rio_id in $rio_ids; do
    rio_source=$(observation_field "$rio_id" source_id)
    test -n "$rio_source" || fail "$rio_file references missing observation ID: $rio_id"
    test "$(observation_field "$rio_id" lens)" = interface_system || \
      fail "$rio_file $rio_label includes non-interface-system observation $rio_id"
    test "$(source_field "$rio_source" track)" = interface_system || \
      fail "$rio_id is not grounded in an interface-system source"
  done
}

require_interface_sources() {
  ris_file=$1
  ris_label=$2
  require_source_ids_in "$ris_file" "$ris_label" 3
  require_distinct_source_publishers "$ris_file" "$ris_label" 3
  ris_ids=$(record_ids "$ris_file" "$ris_label" SRC)
  ris_observed=0
  for ris_source_id in $ris_ids; do
    test "$(source_field "$ris_source_id" track)" = interface_system || \
      fail "$ris_file $ris_label includes non-interface-system source $ris_source_id"
    if test "$(source_field "$ris_source_id" source_class)" = observed_product_reference; then
      ris_observed=$((ris_observed + 1))
    fi
  done
  test "$ris_observed" -ge 2 || \
    fail "$ris_file $ris_label requires at least two observed_product_reference sources"
}

require_sources_on_track() {
  rsot_file=$1
  rsot_label=$2
  rsot_track=$3
  rsot_minimum=$4
  require_source_ids_in "$rsot_file" "$rsot_label" "$rsot_minimum"
  rsot_ids=$(record_ids "$rsot_file" "$rsot_label" SRC)
  for rsot_source_id in $rsot_ids; do
    test "$(source_field "$rsot_source_id" track)" = "$rsot_track" || \
      fail "$rsot_file $rsot_label includes $rsot_source_id from the wrong research track"
  done
}

require_interface_benchmark() {
  rib_label=$1
  require_record_length RESEARCH.md "$rib_label" 40
  require_sources_on_track RESEARCH.md "$rib_label" interface_system 1
  require_interface_observations_in RESEARCH.md "$rib_label" 1
  rib_value=$(record_value RESEARCH.md "$rib_label")
  for rib_term in wide narrow state limitation implication; do
    echo "$rib_value" | grep -Ei "$rib_term" >/dev/null || \
      fail "RESEARCH.md $rib_label must record $rib_term evidence"
  done
}

require_territory_sources() {
  rts_label=$1
  require_source_ids "$rts_label" 2
  require_distinct_source_publishers RESEARCH.md "$rts_label" 2
  rts_ids=$(record_ids RESEARCH.md "$rts_label" SRC)
  for rts_source_id in $rts_ids; do
    case $(source_field "$rts_source_id" track) in
      visual|interface_system) ;;
      *) fail "RESEARCH.md $rts_label includes non-visual source $rts_source_id" ;;
    esac
  done
}

record_ids() {
  ri_file=$1
  ri_label=$2
  ri_prefix=$3
  record_value "$ri_file" "$ri_label" | grep -Eo "$ri_prefix-[A-Za-z0-9-]+" | sort -u || true
}

require_record_ids() {
  rri_file=$1
  rri_label=$2
  rri_prefix=$3
  rri_minimum=$4
  rri_ids=$(record_ids "$rri_file" "$rri_label" "$rri_prefix")
  rri_count=$(printf '%s\n' "$rri_ids" | awk 'NF { count++ } END { print count+0 }')
  test "$rri_count" -ge "$rri_minimum" || fail "$rri_file $rri_label requires at least $rri_minimum $rri_prefix ID(s)"
}

canonical_design_ids() {
  awk -F'|' '
    function trim(value) {
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      return value
    }
    trim($2) ~ /^DESIGN-[A-Za-z0-9-]+$/ { print trim($2) }
  ' "$DESIGN_CORPUS" | sort -u
}

canonical_design_digest() {
  cdd_id=$1
  awk -v wanted="$cdd_id" '$2 == wanted { print $1; exit }' "$DESIGN_CORPUS_DIGESTS"
}

canonical_design_path() {
  cdp_id=$1
  awk -v wanted="$cdp_id" '$2 == wanted { print $3; exit }' "$DESIGN_CORPUS_DIGESTS"
}

canonical_design_url() {
  cdu_path=$(canonical_design_path "$1")
  printf 'https://raw.githubusercontent.com/VoltAgent/awesome-design-md/664b3e78fd1a298ba11973822da988483256d4b4/%s\n' "$cdu_path"
}

check_canonical_design_digest_manifest() {
  ccdd_expected=$(awk -F'|' '
    function trim(value) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", value); return value }
    trim($2) ~ /^DESIGN-[A-Za-z0-9-]+$/ {
      print trim($2) "|design-md/" trim($3) "/DESIGN.md"
    }
  ' "$DESIGN_CORPUS" | sort)
  ccdd_actual=$(awk '
    NF == 3 && $1 ~ /^[0-9a-f]{64}$/ && $2 ~ /^DESIGN-[A-Za-z0-9-]+$/ &&
      $3 ~ /^design-md\/[A-Za-z0-9._-]+\/DESIGN\.md$/ {
      print $2 "|" $3
      next
    }
    NF { invalid=1 }
    END { if (invalid) exit 2 }
  ' "$DESIGN_CORPUS_DIGESTS") || fail "design corpus digest manifest contains an invalid row"
  test "$(printf '%s\n' "$ccdd_actual" | awk 'NF { n++ } END { print n+0 }')" -eq 74 || \
    fail "design corpus digest manifest must contain exactly 74 valid rows"
  test "$(printf '%s\n' "$ccdd_actual" | sort -u | awk 'NF { n++ } END { print n+0 }')" -eq 74 || \
    fail "design corpus digest manifest must use unique ID/path mappings"
  test "$(printf '%s\n' "$ccdd_actual" | cut -d'|' -f1 | sort -u | awk 'NF { n++ } END { print n+0 }')" -eq 74 && \
    test "$(printf '%s\n' "$ccdd_actual" | cut -d'|' -f2 | sort -u | awk 'NF { n++ } END { print n+0 }')" -eq 74 || \
    fail "design corpus digest manifest IDs and paths must each be unique"
  test "$(printf '%s\n' "$ccdd_actual" | sort)" = "$ccdd_expected" || \
    fail "design corpus digest manifest must exactly match the pinned corpus ID/path table"
}

require_canonical_design_set() {
  rcds_label=$1
  rcds_actual=$(record_ids RESEARCH.md "$rcds_label" DESIGN)
  rcds_expected=$(canonical_design_ids)
  test "$(printf '%s\n' "$rcds_expected" | awk 'NF { n++ } END { print n+0 }')" -eq 74 || \
    fail "pinned design reference corpus must expose exactly 74 unique IDs"
  test "$rcds_actual" = "$rcds_expected" || \
    fail "RESEARCH.md $rcds_label must record the complete pinned 74-ID design corpus"
}

require_design_dna() {
  rdd_label=$1
  require_record_length RESEARCH.md "$rdd_label" 220
  rdd_value=$(record_value RESEARCH.md "$rdd_label")
  for rdd_term in observed inferred macrostructure hierarchy grid density type color \
    component form trust responsive motion adopt adapt reject; do
    echo "$rdd_value" | grep -Ei "$rdd_term" >/dev/null || \
      fail "RESEARCH.md $rdd_label must address $rdd_term"
  done
}

require_direction_parameters() {
  rdp_file=$1
  rdp_label=$2
  require_record_length "$rdp_file" "$rdp_label" 120
  rdp_value=$(record_value "$rdp_file" "$rdp_label")
  for rdp_term in 'composition variance' 'motion intensity' 'visual density' evidence rationale; do
    echo "$rdp_value" | grep -Ei "$rdp_term" >/dev/null || \
      fail "$rdp_file $rdp_label must record evidence-derived $rdp_term"
  done
}

require_structural_fingerprint() {
  rsf_file=$1
  rsf_label=$2
  require_record_length "$rsf_file" "$rsf_label" 140
  rsf_value=$(record_value "$rsf_file" "$rsf_label")
  for rsf_term in 'navigation|primary decision' 'region|sequence' action responsive; do
    echo "$rsf_value" | grep -Ei "$rsf_term" >/dev/null || \
      fail "$rsf_file $rsf_label must address $rsf_term"
  done
  if echo "$rsf_value" | grep -Ei 'centered[^.]*hero' >/dev/null && \
    echo "$rsf_value" | grep -Ei '(three|3|equal|repetitive)[^.]*card' >/dev/null && \
    echo "$rsf_value" | grep -Ei 'CTA' >/dev/null && \
    echo "$rsf_value" | grep -Ei 'footer' >/dev/null && \
    ! echo "$rsf_value" | grep -Ei 'reject|avoid|depart|instead|evidence requires' >/dev/null; then
    fail "$rsf_file $rsf_label cannot adopt the generic centered-hero/card/CTA/footer fingerprint without evidence"
  fi
}

check_design_corpus() {
  check_canonical_design_digest_manifest
  test "$(record_value RESEARCH.md 'Design corpus manifest')" = \
    'skills/product-research/references/design-md-corpus.md' || \
    fail "RESEARCH.md must pass the canonical design corpus manifest"
  test "$(record_value RESEARCH.md 'Design corpus revision')" = \
    'VoltAgent/awesome-design-md@664b3e78fd1a298ba11973822da988483256d4b4' || \
    fail "RESEARCH.md must pin the audited awesome-design-md revision"
  require_canonical_design_set 'Design corpus inventory IDs'
  cdc_dispositions=$(record_value RESEARCH.md 'Design corpus dispositions')
  cdc_disposition_ids_unsorted=$(printf '%s\n' "$cdc_dispositions" | tr ';' '\n' | awk '
    function trim(value) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", value); return value }
    {
      entry=trim($0)
      if (entry == "") next
      if (entry !~ /^DESIGN-[A-Za-z0-9-]+=(deep_read|scanned_not_selected)$/) exit 2
      split(entry, parts, "=")
      if (seen[parts[1]]++) exit 3
      print parts[1]
    }
  ') || fail "design corpus dispositions require exactly ID=deep_read or ID=scanned_not_selected"
  cdc_disposition_ids=$(printf '%s\n' "$cdc_disposition_ids_unsorted" | sort -u)
  test "$cdc_disposition_ids" = "$(canonical_design_ids)" || \
    fail "design corpus dispositions must bind each canonical ID exactly once"

  cdc_deep_ids=$(record_ids RESEARCH.md 'Design corpus deep-read IDs' DESIGN)
  cdc_deep_count=$(printf '%s\n' "$cdc_deep_ids" | awk 'NF { n++ } END { print n+0 }')
  test "$cdc_deep_count" -ge 6 || fail "design corpus requires at least six deep-read entries"
  cdc_canonical=$(canonical_design_ids)
  for cdc_design_id in $cdc_deep_ids; do
    echo "$cdc_canonical" | grep -Fqx "$cdc_design_id" || \
      fail "deep-read design corpus ID is not in the pinned manifest: $cdc_design_id"
    printf '%s\n' "$cdc_dispositions" | tr ';' '\n' | \
      grep -E "^[[:space:]]*$cdc_design_id=deep_read[[:space:]]*$" >/dev/null || \
      fail "$cdc_design_id must have a deep_read disposition"
  done
  cdc_contexts=$(record_value RESEARCH.md 'Design corpus deep-read contexts')
  test "$(csv_values "$cdc_contexts" | awk 'NF { n++ } END { print n+0 }')" -ge 3 || \
    fail "design corpus deep reads must span at least three recorded contexts"

  require_record_ids RESEARCH.md 'Design corpus deep-read source IDs' SRC 6
  cdc_source_ids=$(record_ids RESEARCH.md 'Design corpus deep-read source IDs' SRC)
  cdc_source_design_ids=''
  for cdc_source_id in $cdc_source_ids; do
    test "$(source_field "$cdc_source_id" source_class)" = visual_inspiration || \
      fail "$cdc_source_id must classify third-party design analysis as visual_inspiration"
    cdc_catalog_id=$(source_field "$cdc_source_id" catalog_id)
    echo "$cdc_canonical" | grep -Fqx "$cdc_catalog_id" || \
      fail "$cdc_source_id must bind a pinned design corpus catalog_id"
    test "$(source_field "$cdc_source_id" catalog_revision)" = \
      664b3e78fd1a298ba11973822da988483256d4b4 || \
      fail "$cdc_source_id must bind the pinned design corpus revision"
    cdc_expected_path=$(canonical_design_path "$cdc_catalog_id")
    cdc_expected_digest=$(canonical_design_digest "$cdc_catalog_id")
    cdc_expected_url=$(canonical_design_url "$cdc_catalog_id")
    test "$(source_field "$cdc_source_id" catalog_path)" = "$cdc_expected_path" || \
      fail "$cdc_source_id catalog path does not match $cdc_catalog_id"
    test "$(source_field "$cdc_source_id" url_or_path)" = "$cdc_expected_url" || \
      fail "$cdc_source_id URL does not match the pinned catalog entry"
    test "$(source_field "$cdc_source_id" content_sha256)" = "$cdc_expected_digest" || \
      fail "$cdc_source_id content digest does not match the pinned catalog entry"
    cdc_receipt=$(source_field "$cdc_source_id" fetch_receipt_path)
    case "$cdc_receipt" in
      research/design-corpus-cache/*) ;;
      *) fail "$cdc_source_id fetch receipt must live under research/design-corpus-cache/" ;;
    esac
    case "$cdc_receipt" in
      /*|../*|*/../*|*/..|*'//'*) fail "$cdc_source_id fetch receipt path is unsafe" ;;
    esac
    test ! -L "$ROOT/research" && test ! -L "$ROOT/research/design-corpus-cache" && \
      test ! -L "$ROOT/$cdc_receipt" && \
      test -s "$ROOT/$cdc_receipt" || \
      fail "$cdc_source_id fetch receipt is missing, empty, or symlinked"
    test "$(source_field "$cdc_source_id" fetch_receipt_sha256)" = \
      "$(file_digest "$ROOT/$cdc_receipt")" || \
      fail "$cdc_source_id fetch receipt digest does not match its local artifact"
    cdc_receipt_text=$(cat "$ROOT/$cdc_receipt")
    for cdc_receipt_token in "$cdc_catalog_id" "$cdc_expected_url" "$cdc_expected_digest" \
      'fetched_at:' 'tool:' 'status: deep_read'; do
      printf '%s\n' "$cdc_receipt_text" | grep -F "$cdc_receipt_token" >/dev/null || \
        fail "$cdc_source_id fetch receipt must bind $cdc_receipt_token"
    done
    cdc_fetched_at=$(awk -F':[[:space:]]*' '$1 == "fetched_at" { count++; value=substr($0, index($0, ":") + 1); sub(/^[[:space:]]*/, "", value) } END { if (count != 1) exit 2; print value }' \
      "$ROOT/$cdc_receipt") || fail "$cdc_source_id fetch receipt requires exactly one fetched_at value"
    echo "$cdc_fetched_at" | grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$' >/dev/null && \
      timestamp_seconds "$cdc_fetched_at" >/dev/null || \
      fail "$cdc_source_id fetch receipt fetched_at must be a valid UTC timestamp"
    cdc_fetch_tool=$(awk -F':[[:space:]]*' '$1 == "tool" { count++; value=substr($0, index($0, ":") + 1); sub(/^[[:space:]]*/, "", value) } END { if (count != 1) exit 2; print value }' \
      "$ROOT/$cdc_receipt") || fail "$cdc_source_id fetch receipt requires exactly one tool value"
    named "$cdc_fetch_tool" || fail "$cdc_source_id fetch receipt requires a named fetch tool/version"
    test "$(awk -F':[[:space:]]*' '$1 == "status" { count++; value=$2 } END { if (count != 1) exit 2; print value }' \
      "$ROOT/$cdc_receipt")" = deep_read || \
      fail "$cdc_source_id fetch receipt requires exactly one deep_read status"
    cdc_underlying_sources=$(source_field "$cdc_source_id" underlying_product_source_ids | \
      grep -Eo 'SRC-[A-Za-z0-9-]+' | sort -u || true)
    cdc_underlying_observations=$(source_field "$cdc_source_id" underlying_product_observation_ids | \
      grep -Eo 'OBS-[A-Za-z0-9-]+' | sort -u || true)
    test "$(printf '%s\n' "$cdc_underlying_sources" | awk 'NF { n++ } END { print n+0 }')" -ge 1 && \
      test "$(printf '%s\n' "$cdc_underlying_observations" | awk 'NF { n++ } END { print n+0 }')" -ge 1 || \
      fail "$cdc_source_id must bind direct underlying-product source and observation IDs"
    for cdc_underlying_source in $cdc_underlying_sources; do
      test "$(source_field "$cdc_underlying_source" source_class)" = observed_product_reference || \
        fail "$cdc_source_id underlying source $cdc_underlying_source is not directly observed"
    done
    for cdc_underlying_observation in $cdc_underlying_observations; do
      cdc_observation_source=$(observation_field "$cdc_underlying_observation" source_id)
      echo "$cdc_underlying_sources" | grep -Fqx "$cdc_observation_source" || \
        fail "$cdc_source_id underlying observation $cdc_underlying_observation is not bound to its source set"
    done
    named "$(source_field "$cdc_source_id" proprietary_font_trademark_trade_dress_constraints)" || \
      fail "$cdc_source_id must record font, trademark, and trade-dress constraints"
    cdc_source_design_ids="$cdc_source_design_ids\n$cdc_catalog_id"
  done
  cdc_source_design_ids=$(printf '%b\n' "$cdc_source_design_ids" | awk 'NF' | sort -u)
  test "$cdc_source_design_ids" = "$cdc_deep_ids" || \
    fail "design corpus deep-read IDs must exactly match their source-register records"

  require_record_length RESEARCH.md 'Design corpus contrast rationale' 140
  cdc_contrast=$(record_value RESEARCH.md 'Design corpus contrast rationale')
  for cdc_term in fit conflict 'not copy|anti-copy' 'single publisher' 'direct observation'; do
    echo "$cdc_contrast" | grep -Ei "$cdc_term" >/dev/null || \
      fail "design corpus contrast rationale must address $cdc_term"
  done
}

check_territory_substance() {
  cts_number=$1
  cts_corpus_label="Territory $cts_number design corpus IDs"
  require_record_ids RESEARCH.md "$cts_corpus_label" DESIGN 3
  cts_corpus_ids=$(record_ids RESEARCH.md "$cts_corpus_label" DESIGN)
  cts_deep_ids=$(record_ids RESEARCH.md 'Design corpus deep-read IDs' DESIGN)
  for cts_design_id in $cts_corpus_ids; do
    echo "$cts_deep_ids" | grep -Fqx "$cts_design_id" || \
      fail "territory $cts_number uses corpus entry without a registered deep read: $cts_design_id"
  done

  cts_direct_label="Territory $cts_number direct-observation source IDs"
  require_record_ids RESEARCH.md "$cts_direct_label" SRC 1
  cts_territory_sources=$(record_ids RESEARCH.md "Territory $cts_number source IDs" SRC)
  cts_direct_sources=$(record_ids RESEARCH.md "$cts_direct_label" SRC)
  for cts_source_id in $cts_direct_sources; do
    echo "$cts_territory_sources" | grep -Fqx "$cts_source_id" || \
      fail "territory $cts_number direct observation must appear in its source set"
    test "$(source_field "$cts_source_id" source_class)" = observed_product_reference || \
      fail "territory $cts_number direct observation $cts_source_id is not observed_product_reference"
    case $(source_field "$cts_source_id" track) in
      visual|interface_system) ;;
      *) fail "territory $cts_number direct observation $cts_source_id is on the wrong track" ;;
    esac
  done

  cts_observation_label="Territory $cts_number direct-observation IDs"
  require_record_ids RESEARCH.md "$cts_observation_label" OBS 1
  cts_direct_observations=$(record_ids RESEARCH.md "$cts_observation_label" OBS)
  cts_observation_sources=''
  for cts_observation_id in $cts_direct_observations; do
    cts_observation_source=$(observation_field "$cts_observation_id" source_id)
    echo "$cts_direct_sources" | grep -Fqx "$cts_observation_source" || \
      fail "territory $cts_number observation $cts_observation_id is not bound to its direct source set"
    case $(observation_field "$cts_observation_id" lens) in
      visual_language|interface_system) ;;
      *) fail "territory $cts_number observation $cts_observation_id uses the wrong visual/interface lens" ;;
    esac
    cts_observation_sources="$cts_observation_sources\n$cts_observation_source"
  done
  cts_observation_sources=$(printf '%b\n' "$cts_observation_sources" | awk 'NF' | sort -u)
  for cts_source_id in $cts_direct_sources; do
    echo "$cts_observation_sources" | grep -Fqx "$cts_source_id" || \
      fail "territory $cts_number direct source $cts_source_id lacks a recorded observation"
  done

  cts_registered_corpus_sources=$(record_ids RESEARCH.md 'Design corpus deep-read source IDs' SRC)
  for cts_design_id in $cts_corpus_ids; do
    cts_matching_corpus_sources=''
    for cts_corpus_source_id in $cts_registered_corpus_sources; do
      if test "$(source_field "$cts_corpus_source_id" catalog_id)" = "$cts_design_id"; then
        cts_matching_corpus_sources="$cts_matching_corpus_sources\n$cts_corpus_source_id"
      fi
    done
    cts_matching_corpus_sources=$(printf '%b\n' "$cts_matching_corpus_sources" | awk 'NF' | sort -u)
    test "$(printf '%s\n' "$cts_matching_corpus_sources" | awk 'NF { n++ } END { print n+0 }')" -eq 1 || \
      fail "territory $cts_number requires exactly one registered deep-read source for $cts_design_id"
    cts_corpus_source_id=$cts_matching_corpus_sources
    cts_expected_sources=$(source_field "$cts_corpus_source_id" underlying_product_source_ids | \
      grep -Eo 'SRC-[A-Za-z0-9-]+' | sort -u || true)
    cts_expected_observations=$(source_field "$cts_corpus_source_id" underlying_product_observation_ids | \
      grep -Eo 'OBS-[A-Za-z0-9-]+' | sort -u || true)
    for cts_expected_source in $cts_expected_sources; do
      echo "$cts_direct_sources" | grep -Fqx "$cts_expected_source" || \
        fail "territory $cts_number selects $cts_design_id without underlying source $cts_expected_source"
    done
    for cts_expected_observation in $cts_expected_observations; do
      echo "$cts_direct_observations" | grep -Fqx "$cts_expected_observation" || \
        fail "territory $cts_number selects $cts_design_id without underlying observation $cts_expected_observation"
    done
  done

  require_design_dna "Territory $cts_number design DNA"
  require_direction_parameters RESEARCH.md "Territory $cts_number direction parameters"
  require_structural_fingerprint RESEARCH.md "Territory $cts_number structural fingerprint"
  require_record_length RESEARCH.md "Territory $cts_number reference differences" 140
  require_exact_id_set RESEARCH.md "Territory $cts_number reference differences" \
    RESEARCH.md "$cts_corpus_label" DESIGN
  cts_differences=$(record_value RESEARCH.md "Territory $cts_number reference differences")
  for cts_term in adopt adapt reject 'product-specific|recompos'; do
    echo "$cts_differences" | grep -Ei "$cts_term" >/dev/null || \
      fail "territory $cts_number reference differences must address $cts_term"
  done
}

require_ids_in_artifacts() {
  ria_ids=$1
  ria_first=$2
  ria_second=$3
  ria_attribute=$4
  ria_label=$5
  for ria_id in $ria_ids; do
    strip_markup_comments "$ROOT/$ria_first" | grep -Eq "$ria_attribute=\"$ria_id\"" || \
      fail "$ria_label wide artifact does not visibly bind $ria_id"
    strip_markup_comments "$ROOT/$ria_second" | grep -Eq "$ria_attribute=\"$ria_id\"" || \
      fail "$ria_label narrow artifact does not visibly bind $ria_id"
  done
}

valid_artifact_path() {
  vap_artifact=$1
  vap_label=$2
  named "$vap_artifact" || fail "$vap_label requires an artifact path"
  case "$vap_artifact" in
    ''|/*|../*|*/../*|*/..|*'//'*) fail "$vap_label has an unsafe artifact path: $vap_artifact" ;;
    KAARI-RUN.yaml|PRODUCT.md|RESEARCH.md|SOURCES.yaml|REVIEW.md) \
      fail "$vap_label must be a dedicated artifact, not a core record" ;;
    *.md|*.html|*.svg|*.png|*.jpg|*.jpeg|*.webp|*.pdf) ;;
    *) fail "$vap_label must be a reviewable md, html, svg, png, jpg, webp, or pdf artifact" ;;
  esac
  echo "$vap_artifact" | grep -E '^[A-Za-z0-9._/-]+$' >/dev/null || \
    fail "$vap_label artifact path contains unsupported characters"
  case "$vap_artifact" in
    design/*) ;;
    *) fail "$vap_label must live under the run's design/ directory" ;;
  esac
  test ! -L "$ROOT/design" && test ! -L "$ROOT/$vap_artifact" || \
    fail "$vap_label cannot use a symbolic-link path"
  test -z "$(find "$ROOT/design" -type l -print -quit 2>/dev/null)" || \
    fail "$vap_label design directory cannot contain symbolic links"
  test -s "$ROOT/$vap_artifact" || fail "$vap_label artifact is missing or empty: $vap_artifact"
  case "$vap_artifact" in
    *.md|*.html|*.svg)
      vap_words=$(wc -w <"$ROOT/$vap_artifact" | tr -d ' ')
      test "$vap_words" -ge 60 || fail "$vap_label text artifact needs at least 60 reviewable words"
      ;;
    *)
      vap_bytes=$(wc -c <"$ROOT/$vap_artifact" | tr -d ' ')
      test "$vap_bytes" -ge 1000 || fail "$vap_label visual artifact is too small to be reviewable"
      ;;
  esac
}

valid_raster_artifact_path() {
  vrap_artifact=$1
  vrap_label=$2
  valid_artifact_path "$vrap_artifact" "$vrap_label"
  case "$vrap_artifact" in
    *.png) ;;
    *) fail "$vrap_label must be PNG so decoded dimensions and pixels can be verified portably" ;;
  esac
  vrap_magic=$(od -An -tx1 -N12 "$ROOT/$vrap_artifact" | tr -d ' \n')
  case "$vrap_artifact:$vrap_magic" in
    *.png:89504e470d0a1a0a*) ;;
    *) fail "$vrap_label does not contain valid raster image magic" ;;
  esac
  vrap_evidence=$(image_evidence "$vrap_artifact") || \
    fail "$vrap_label is not a valid decoded PNG without trailing bytes"
  vrap_unique=$(printf '%s\n' "$vrap_evidence" | cut -d'|' -f4)
  vrap_opaque=$(printf '%s\n' "$vrap_evidence" | cut -d'|' -f5)
  test "$vrap_unique" -ge 3 && test "$vrap_opaque" -ge 1 || \
    fail "$vrap_label must contain nonblank, visible pixel evidence"
}

image_evidence() {
  ie_artifact=$1
  ie_full="$ROOT/$ie_artifact"
  ie_digest=$(file_digest "$ie_full")
  ie_cache="$DIGEST_CACHE/image-$ie_digest"
  if test -s "$ie_cache"; then
    cat "$ie_cache"
    return
  fi
  node "$IMAGE_EVIDENCE" inspect "$ie_full" >"$ie_cache" || return 1
  cat "$ie_cache"
}

image_width() {
  image_evidence "$1" | cut -d'|' -f1
}

image_height() {
  image_evidence "$1" | cut -d'|' -f2
}

image_pixel_digest() {
  image_evidence "$1" | cut -d'|' -f3
}

require_image_viewport() {
  riv_artifact=$1
  riv_viewport=$2
  riv_label=$3
  riv_width=${riv_viewport%x*}
  riv_height=${riv_viewport#*x}
  test "$(image_width "$riv_artifact")" -eq "$riv_width" && \
    test "$(image_height "$riv_artifact")" -eq "$riv_height" || \
    fail "$riv_label decoded dimensions must equal $riv_viewport"
}

file_digest() {
  fd_file=$1
  fd_key=$(printf '%s' "$fd_file" | cksum | awk '{ print $1 }')
  fd_cache="$DIGEST_CACHE/$fd_key"
  if test -s "$fd_cache"; then
    cat "$fd_cache"
    return
  fi
  if command -v sha256sum >/dev/null 2>&1; then
    fd_value=$(sha256sum "$fd_file" | awk '{ print $1 }')
  elif command -v openssl >/dev/null 2>&1; then
    fd_value=$(openssl dgst -sha256 "$fd_file" | awk '{ print $NF }')
  elif command -v shasum >/dev/null 2>&1; then
    fd_value=$(LC_ALL=C LANG=C shasum -a 256 "$fd_file" | awk '{ print $1 }')
  else
    fail "SHA-256 tool is required to bind rendered evidence"
  fi
  printf '%s\n' "$fd_value" >"$fd_cache"
  printf '%s\n' "$fd_value"
}

stream_digest() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum | awk '{ print $1 }'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 | awk '{ print $NF }'
  elif command -v shasum >/dev/null 2>&1; then
    LC_ALL=C LANG=C shasum -a 256 | awk '{ print $1 }'
  else
    fail "SHA-256 tool is required to bind package evidence"
  fi
}

html_root_selector_tokens() {
  hrst_file=$1
  hrst_markup=$(strip_markup_comments "$hrst_file" | tr '\n' ' ')
  hrst_tags=$(printf '%s\n' "$hrst_markup" | \
    grep -Eio '<(html|body|main)([[:space:]][^>]*)?>' || true)
  printf '%s\n' "$hrst_tags" | while IFS= read -r hrst_tag; do
    test -n "$hrst_tag" || continue
    for hrst_attribute in class id; do
      hrst_match=$(printf '%s\n' "$hrst_tag" | \
        grep -Eio "${hrst_attribute}[[:space:]]*=[[:space:]]*(\"[^\"]*\"|'[^']*'|[^[:space:]>]+)" | \
        head -n 1 || true)
      test -n "$hrst_match" || continue
      hrst_value=$(printf '%s\n' "$hrst_match" | \
        sed -E "s/^[^=]*=[[:space:]]*//; s/^[\"']//; s/[\"']$//")
      for hrst_name in $hrst_value; do
        printf '%s\n' "$hrst_name" | grep -E '^[A-Za-z0-9_-]+$' >/dev/null || continue
        case "$hrst_attribute" in
          class) printf '.%s\n' "$hrst_name" ;;
          id) printf '#%s\n' "$hrst_name" ;;
        esac
      done
    done
  done | sort -u
}

reject_nonrendering_surface() {
  rns_source=$1
  rns_label=$2
  case "$rns_source" in
    *.html|*.htm)
      rns_visible=$(strip_markup_comments "$ROOT/$rns_source" | tr '\n' ' ')
      if printf '%s\n' "$rns_visible" | grep -Eiq \
        '<(html|body|main)([[:space:]>])[^>]*(aria-hidden[[:space:]]*=[[:space:]]*"true"|[[:space:]]hidden([[:space:]>])|style[[:space:]]*=[^>]*(display[[:space:]]*:[[:space:]]*none|visibility[[:space:]]*:[[:space:]]*hidden|opacity[[:space:]]*:[[:space:]]*0|scale[[:space:]]*\([[:space:]]*0|filter[[:space:]]*:[^;>]*opacity[[:space:]]*\([[:space:]]*0|clip-path[[:space:]]*:[[:space:]]*inset[[:space:]]*\([[:space:]]*100%))|(^|})[[:space:]]*(html|body|main|:root)[[:space:]]*\{[^}]*(display[[:space:]]*:[[:space:]]*none|visibility[[:space:]]*:[[:space:]]*hidden|opacity[[:space:]]*:[[:space:]]*0|transform[[:space:]]*:[^;}]*scale[[:space:]]*\([[:space:]]*0|filter[[:space:]]*:[^;}]*opacity[[:space:]]*\([[:space:]]*0|clip-path[[:space:]]*:[[:space:]]*inset[[:space:]]*\([[:space:]]*100%)'; then
        fail "$rns_label cannot collapse or fully mask rendered evidence"
      fi
      rns_hidden_declaration='display[[:space:]]*:[[:space:]]*none|visibility[[:space:]]*:[[:space:]]*hidden|opacity[[:space:]]*:[[:space:]]*0|transform[[:space:]]*:[^;}]*scale[[:space:]]*\([[:space:]]*0|filter[[:space:]]*:[^;}]*opacity[[:space:]]*\([[:space:]]*0|clip-path[[:space:]]*:[[:space:]]*inset[[:space:]]*\([[:space:]]*100%'
      rns_root_tokens=$(html_root_selector_tokens "$ROOT/$rns_source")
      for rns_root_token in $rns_root_tokens; do
        rns_root_name=${rns_root_token#?}
        case "$rns_root_token" in
          .*) rns_root_selector="\\.$rns_root_name" ;;
          \#*) rns_root_selector="#$rns_root_name" ;;
          *) continue ;;
        esac
        if printf '%s\n' "$rns_visible" | grep -Eiq \
          "(^|[{}])[^{}]*$rns_root_selector(\\{|[^A-Za-z0-9_-][^{}]*\\{)[^}]*($rns_hidden_declaration)"; then
          fail "$rns_label cannot hide a root html/body/main container through $rns_root_token"
        fi
      done
      ;;
    *.svg)
      rns_visible=$(strip_markup_comments "$ROOT/$rns_source")
      if printf '%s\n' "$rns_visible" | grep -Eiq \
        'display[[:space:]]*([=:][[:space:]]*|=[[:space:]]*"[^";]*;[[:space:]]*)none|visibility[[:space:]]*([=:][[:space:]]*|=[[:space:]]*"[^";]*;[[:space:]]*)hidden|opacity[[:space:]]*([=:][[:space:]]*|=[[:space:]]*"[^";]*;[[:space:]]*)0([.;"[:space:]])|transform[[:space:]]*=[[:space:]]*"[^"]*scale[[:space:]]*\([[:space:]]*0'; then
        fail "$rns_label cannot collapse or fully mask rendered evidence"
      fi
      ;;
  esac
}

require_render_binding_in() {
  rrb_file=$1
  rrb_label=$2
  rrb_source=$3
  rrb_render=$4
  rrb_viewports=$5
  rrb_value=$(record_value "$rrb_file" "$rrb_label")
  require_record_length "$rrb_file" "$rrb_label" 80
  reject_nonrendering_surface "$rrb_source" "$rrb_file $rrb_label source"
  rrb_source_digest=$(file_digest "$ROOT/$rrb_source")
  rrb_render_digest=$(file_digest "$ROOT/$rrb_render")
  for rrb_token in \
    "source:$rrb_source" \
    "source_sha256:$rrb_source_digest" \
    "render:$rrb_render" \
    "render_sha256:$rrb_render_digest" \
    "viewport:$rrb_viewports" \
    'tool:'; do
    echo "$rrb_value" | grep -F "$rrb_token" >/dev/null || \
      fail "$rrb_file $rrb_label must bind $rrb_token"
  done
  echo "$rrb_value" | grep -E 'renderer_version:[A-Za-z0-9._/-]+' >/dev/null || \
    fail "$rrb_file $rrb_label must record a renderer_version"
  echo "$rrb_value" | grep -E 'captured_at:[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(Z|[+-][0-9]{2}:[0-9]{2})' >/dev/null || \
    fail "$rrb_file $rrb_label must record an RFC3339 captured_at timestamp"
}

require_render_binding() {
  require_render_binding_in PRODUCT.md "$1" "$2" "$3" "$4"
}

strip_markup_comments() {
  smc_file=$1
  awk '
    {
      line=$0; output=""
      while (length(line)) {
        if (comment) {
          end=index(line, "-->")
          if (!end) { line=""; break }
          line=substr(line, end+3); comment=0
        } else {
          start=index(line, "<!--")
          if (!start) { output=output line; line=""; break }
          output=output substr(line, 1, start-1)
          line=substr(line, start+4); comment=1
        }
      }
      if (output != "") print output
    }
  ' "$smc_file"
}

html_visible_text() {
  hvt_file=$1
  strip_markup_comments "$hvt_file" | awk '
    {
      line=$0; output=""
      while (length(line)) {
        lower=tolower(line)
        if (hidden != "") {
          closing_tag="</" hidden ">"
          ending=index(lower, closing_tag)
          if (!ending) { line=""; break }
          line=substr(line, ending + length(closing_tag))
          hidden=""
          continue
        }
        script=index(lower, "<script")
        style=index(lower, "<style")
        if (script && (!style || script < style)) {
          output=output substr(line, 1, script - 1)
          line=substr(line, script)
          tag_end=index(line, ">")
          if (!tag_end) { hidden="script"; line=""; break }
          line=substr(line, tag_end + 1)
          hidden="script"
          continue
        }
        if (style) {
          output=output substr(line, 1, style - 1)
          line=substr(line, style)
          tag_end=index(line, ">")
          if (!tag_end) { hidden="style"; line=""; break }
          line=substr(line, tag_end + 1)
          hidden="style"
          continue
        }
        output=output line
        line=""
      }
      if (output != "") print output
    }
  ' | sed 's/<[^>][^>]*>/ /g'
}

reject_internal_ui_scaffolding() {
  rius_file=$1
  rius_label=$2
  rius_text=$(html_visible_text "$ROOT/$rius_file")
  if printf '%s\n' "$rius_text" | grep -Eiq \
    '(^|[^A-Za-z])(STATE|RULE|PAT|ANN|FLOW|OBS|SRC)-[A-Za-z0-9-]+|state lab|simulate loading|debug controls?|test controls?|validator fixture'; then
    fail "$rius_label exposes internal IDs, fixture language, or QA controls to users"
  fi
}

check_visual_territories() {
  cvt_artifacts=''
  cvt_renders=''
  for cvt_number in 1 2 3; do
    cvt_artifact=$(record_value RESEARCH.md "Territory $cvt_number visual artifact")
    cvt_viewport=$(record_value RESEARCH.md "Territory $cvt_number viewport")
    cvt_render=$(record_value RESEARCH.md "Territory $cvt_number render artifact")
    valid_artifact_path "$cvt_artifact" "territory $cvt_number visual board"
    echo "$cvt_viewport" | grep -E '^[0-9]{3,4}x[0-9]{3,4}$' >/dev/null || \
      fail "territory $cvt_number viewport must use WIDTHxHEIGHT"
    valid_raster_artifact_path "$cvt_render" "territory $cvt_number rendered capture"
    require_image_viewport "$cvt_render" "$cvt_viewport" \
      "territory $cvt_number rendered capture"
    require_render_binding_in RESEARCH.md "Territory $cvt_number render binding" \
      "$cvt_artifact" "$cvt_render" "$cvt_viewport"
    cvt_artifacts="$cvt_artifacts $cvt_artifact"
    cvt_renders="$cvt_renders $cvt_render"
  done
  cvt_unique_artifacts=$(printf '%s\n' "$cvt_artifacts" | tr ' ' '\n' | sort -u | awk 'NF { n++ } END { print n+0 }')
  cvt_unique_renders=$(printf '%s\n' "$cvt_renders" | tr ' ' '\n' | sort -u | awk 'NF { n++ } END { print n+0 }')
  test "$cvt_unique_artifacts" -eq 3 && test "$cvt_unique_renders" -eq 3 || \
    fail "three territories require three distinct source boards and capture paths"
  cvt_a1=$(record_value RESEARCH.md 'Territory 1 visual artifact')
  cvt_a2=$(record_value RESEARCH.md 'Territory 2 visual artifact')
  cvt_a3=$(record_value RESEARCH.md 'Territory 3 visual artifact')
  ! cmp -s "$ROOT/$cvt_a1" "$ROOT/$cvt_a2" && \
    ! cmp -s "$ROOT/$cvt_a1" "$ROOT/$cvt_a3" && \
    ! cmp -s "$ROOT/$cvt_a2" "$ROOT/$cvt_a3" || \
    fail "visual territory boards must be materially distinct rendered compositions"
  cvt_r1=$(record_value RESEARCH.md 'Territory 1 render artifact')
  cvt_r2=$(record_value RESEARCH.md 'Territory 2 render artifact')
  cvt_r3=$(record_value RESEARCH.md 'Territory 3 render artifact')
  cvt_p1=$(image_pixel_digest "$cvt_r1")
  cvt_p2=$(image_pixel_digest "$cvt_r2")
  cvt_p3=$(image_pixel_digest "$cvt_r3")
  test "$cvt_p1" != "$cvt_p2" && test "$cvt_p1" != "$cvt_p3" && \
    test "$cvt_p2" != "$cvt_p3" || \
    fail "visual territory captures must have materially distinct decoded pixels"
}

check_wireframe_artifacts() {
  cwa_wide=$(record_value PRODUCT.md 'Wide wireframe artifact')
  cwa_narrow=$(record_value PRODUCT.md 'Narrow wireframe artifact')
  valid_artifact_path "$cwa_wide" "wide wireframe"
  valid_artifact_path "$cwa_narrow" "narrow wireframe"
  case "$cwa_wide:$cwa_narrow" in
    *.svg:*.svg) ;;
    *) fail "wide and narrow wireframes must be inspectable SVG artifacts" ;;
  esac
  test "$cwa_wide" != "$cwa_narrow" || fail "wide and narrow wireframes must be distinct artifacts"
  ! cmp -s "$ROOT/$cwa_wide" "$ROOT/$cwa_narrow" || fail "wide and narrow wireframes cannot be identical"
  cwa_wide_viewport=$(record_value PRODUCT.md 'Wide wireframe viewport')
  cwa_narrow_viewport=$(record_value PRODUCT.md 'Narrow wireframe viewport')
  echo "$cwa_wide_viewport" | grep -E '^[0-9]{3,4}x[0-9]{3,4}$' >/dev/null || \
    fail "wide wireframe viewport must use WIDTHxHEIGHT"
  echo "$cwa_narrow_viewport" | grep -E '^[0-9]{3,4}x[0-9]{3,4}$' >/dev/null || \
    fail "narrow wireframe viewport must use WIDTHxHEIGHT"
  test "$cwa_wide_viewport" != "$cwa_narrow_viewport" || fail "wireframe viewports must differ"
  cwa_wide_render=$(record_value PRODUCT.md 'Wide wireframe render artifact')
  cwa_narrow_render=$(record_value PRODUCT.md 'Narrow wireframe render artifact')
  valid_raster_artifact_path "$cwa_wide_render" "wide wireframe rendered capture"
  valid_raster_artifact_path "$cwa_narrow_render" "narrow wireframe rendered capture"
  require_image_viewport "$cwa_wide_render" "$cwa_wide_viewport" \
    "wide wireframe rendered capture"
  require_image_viewport "$cwa_narrow_render" "$cwa_narrow_viewport" \
    "narrow wireframe rendered capture"
  test "$cwa_wide_render" != "$cwa_narrow_render" || \
    fail "wide and narrow wireframes require distinct rendered capture paths"
  ! cmp -s "$ROOT/$cwa_wide_render" "$ROOT/$cwa_narrow_render" || \
    fail "wide and narrow rendered captures cannot be identical"
  require_render_binding 'Wide wireframe render binding' "$cwa_wide" "$cwa_wide_render" "$cwa_wide_viewport"
  require_render_binding 'Narrow wireframe render binding' "$cwa_narrow" "$cwa_narrow_render" "$cwa_narrow_viewport"
  for cwa_artifact in "$cwa_wide" "$cwa_narrow"; do
    cwa_visible=$(strip_markup_comments "$ROOT/$cwa_artifact")
    printf '%s\n' "$cwa_visible" | grep -Eiq '<defs([[:space:]>])|display[[:space:]]*([=:][[:space:]]*|=[[:space:]]*"[^";]*;[[:space:]]*)none|visibility[[:space:]]*([=:][[:space:]]*|=[[:space:]]*"[^";]*;[[:space:]]*)hidden|opacity[[:space:]]*([=:][[:space:]]*|=[[:space:]]*"[^";]*;[[:space:]]*)0([.;"[:space:]])|(width|height)[[:space:]]*=[[:space:]]*"0"' && \
      fail "$cwa_artifact cannot hide required evidence in definitions or invisible groups"
    printf '%s\n' "$cwa_visible" | grep -Eq '<svg[^>]+(viewBox|width)=' || \
      fail "$cwa_artifact must declare an SVG viewport"
    cwa_primitives=$(printf '%s\n' "$cwa_visible" | grep -Eoc '<(g|rect|line|path|circle|ellipse|polyline|polygon|text)([[:space:]>])' || true)
    test "$cwa_primitives" -ge 12 || \
      fail "$cwa_artifact needs at least twelve visible wireframe primitives"
  done
  require_record_length PRODUCT.md 'Wireframed critical flows' 20
  require_record_length PRODUCT.md 'Wireframed meaningful states' 20
  require_record_length PRODUCT.md 'Constraint annotation coverage' 20
  require_record_ids PRODUCT.md 'Critical flow IDs' FLOW 1
  require_record_ids PRODUCT.md 'Required state IDs' STATE 5
  require_ids_in_artifacts "$(record_ids PRODUCT.md 'Critical flow IDs' FLOW)" \
    "$cwa_wide" "$cwa_narrow" id "wireframe flow"
  require_ids_in_artifacts "$(record_ids PRODUCT.md 'Required state IDs' STATE)" \
    "$cwa_wide" "$cwa_narrow" data-state "wireframe state"
  for cwa_annotation in ANN-DATA ANN-LATENCY ANN-PERMISSION ANN-VALIDATION ANN-FAILURE \
    ANN-RECOVERY ANN-A11Y ANN-RESPONSIVE; do
    strip_markup_comments "$ROOT/$cwa_wide" | grep -Eq "data-annotation=\"$cwa_annotation\"" || \
      fail "wide wireframe is missing visible $cwa_annotation"
    strip_markup_comments "$ROOT/$cwa_narrow" | grep -Eq "data-annotation=\"$cwa_annotation\"" || \
      fail "narrow wireframe is missing visible $cwa_annotation"
  done
}

check_interface_system_artifact() {
  cis_system_artifact=$(record_value PRODUCT.md 'Interface system artifact')
  valid_artifact_path "$cis_system_artifact" "interface system"
  test "$cis_system_artifact" != "$(record_value PRODUCT.md 'Wide wireframe artifact')" && \
    test "$cis_system_artifact" != "$(record_value PRODUCT.md 'Narrow wireframe artifact')" || \
    fail "interface system and wireframes must be distinct artifacts"
  case "$cis_system_artifact" in
    *.md) ;;
    *) fail "interface system artifact must be a Markdown specification" ;;
  esac
  cis_system_words=$(wc -w <"$ROOT/$cis_system_artifact" | tr -d ' ')
  test "$cis_system_words" -ge 300 || fail "interface system artifact needs at least 300 reviewable words"
  for cis_heading in \
    '## Evidence and benchmark' \
    '## Typography' \
    '## Layout and responsive grid' \
    '## Spacing and density' \
    '## Color and semantics' \
    '## Imagery and iconography' \
    '## Components and patterns' \
    '## Forms, errors, and disclosure' \
    '## States and feedback' \
    '## Accessibility' \
    '## Tokens or implementation mapping' \
    '## Rejected alternatives'; do
    cis_count=$(awk -v line="$cis_heading" '$0 == line { count++ } END { print count+0 }' "$ROOT/$cis_system_artifact")
    test "$cis_count" -eq 1 || fail "interface system artifact requires exactly one $cis_heading section"
    cis_section=$(awk -v heading="$cis_heading" '
      $0 == heading { inside=1; next }
      inside && /^## / { exit }
      inside { print }
    ' "$ROOT/$cis_system_artifact")
    cis_section_words=$(printf '%s\n' "$cis_section" | wc -w | tr -d ' ')
    test "$cis_section_words" -ge 20 || fail "$cis_heading needs at least 20 reviewable words"
    case "$cis_heading" in
      '## Evidence and benchmark') cis_terms='SRC-|OBS-|limitation|applicab' ;;
      '## Typography') cis_terms='font|font-size|line-height|measure' ;;
      '## Layout and responsive grid') cis_terms='grid|container|breakpoint|narrow' ;;
      '## Spacing and density') cis_terms='scale|density|gap|rhythm' ;;
      '## Color and semantics') cis_terms='semantic|contrast|token|state' ;;
      '## Imagery and iconography') cis_terms='aspect|crop|alt|icon' ;;
      '## Components and patterns') cis_terms='CTA|trust|support|hierarchy' ;;
      '## Forms, errors, and disclosure') cis_terms='input|validation|error|disclosure' ;;
      '## States and feedback') cis_terms='loading|empty|success|recovery' ;;
      '## Accessibility') cis_terms='focus|keyboard|reduced.motion|contrast' ;;
      '## Tokens or implementation mapping') cis_terms='token|variable|mapping|fallback' ;;
      '## Rejected alternatives') cis_terms='rejected|because|trade.?off|generic' ;;
    esac
    printf '%s\n' "$cis_terms" | tr '|' '\n' | while IFS= read -r cis_term; do
      printf '%s\n' "$cis_section" | grep -Ei "$cis_term" >/dev/null || \
        fail "$cis_heading must define concrete $cis_term evidence"
    done
  done
  require_interface_sources PRODUCT.md 'Interface system research source IDs'
  require_interface_observations_in PRODUCT.md 'Core interface benchmark' 3
  require_record_length PRODUCT.md 'Core interface benchmark' 40
  cis_benchmark=$(record_value PRODUCT.md 'Core interface benchmark')
  echo "$cis_benchmark" | grep -E 'SRC-[A-Za-z0-9-]+' >/dev/null || \
    fail "core interface benchmark must cite source IDs"
  echo "$cis_benchmark" | grep -E 'OBS-[A-Za-z0-9-]+' >/dev/null || \
    fail "core interface benchmark must cite observation IDs"
  cis_system_sources=$(grep -Eo 'SRC-[A-Za-z0-9-]+' "$ROOT/$cis_system_artifact" | sort -u || true)
  cis_system_observations=$(grep -Eo 'OBS-[A-Za-z0-9-]+' "$ROOT/$cis_system_artifact" | sort -u || true)
  cis_system_rules=$(grep -Eo 'RULE-[A-Za-z0-9-]+' "$ROOT/$cis_system_artifact" | sort -u || true)
  test "$(printf '%s\n' "$cis_system_sources" | awk 'NF { n++ } END { print n+0 }')" -ge 3 || \
    fail "interface system artifact must cite at least three source IDs"
  for cis_source in $cis_system_sources; do
    test "$(source_field "$cis_source" track)" = interface_system || \
      fail "interface system artifact cites missing or wrong-track source $cis_source"
  done
  cis_expected_sources=$(record_ids PRODUCT.md 'Interface system research source IDs' SRC)
  test "$cis_system_sources" = "$cis_expected_sources" || \
    fail "interface system specification must cite the exact approved interface-system source set"
  test "$(printf '%s\n' "$cis_system_observations" | awk 'NF { n++ } END { print n+0 }')" -ge 3 || \
    fail "interface system artifact must cite at least three observation IDs"
  for cis_observation in $cis_system_observations; do
    cis_source=$(observation_field "$cis_observation" source_id)
    test "$(observation_field "$cis_observation" lens)" = interface_system && \
      test "$(source_field "$cis_source" track)" = interface_system || \
      fail "interface system artifact cites missing or wrong-lens observation $cis_observation"
  done
  cis_expected_observations=$(record_ids PRODUCT.md 'Core interface benchmark' OBS)
  test "$cis_system_observations" = "$cis_expected_observations" || \
    fail "interface system specification must cite the exact benchmark observation set"
  test "$(printf '%s\n' "$cis_system_rules" | awk 'NF { n++ } END { print n+0 }')" -ge 10 || \
    fail "interface system artifact must define at least ten stable RULE IDs"
  cis_system_patterns=$(grep -Eo 'PAT-[A-Za-z0-9-]+' "$ROOT/$cis_system_artifact" | sort -u || true)
  cis_system_decisions=$(grep -Eo 'DSN-[A-Za-z0-9-]+' "$ROOT/$cis_system_artifact" | sort -u || true)
  test "$(printf '%s\n' "$cis_system_patterns" | awk 'NF { n++ } END { print n+0 }')" -ge 6 || \
    fail "interface system artifact must define at least six stable PAT IDs"
  test "$(printf '%s\n' "$cis_system_decisions" | awk 'NF { n++ } END { print n+0 }')" -ge 3 || \
    fail "interface system artifact must define at least three product-specific DSN IDs"

  cis_specimen=$(record_value PRODUCT.md 'Interface system specimen artifact')
  valid_artifact_path "$cis_specimen" "interface system specimen"
  case "$cis_specimen" in
    *.html) ;;
    *) fail "interface system specimen must be a rendered HTML specimen" ;;
  esac
  test "$cis_specimen" != "$cis_system_artifact" && \
    test "$cis_specimen" != "$(record_value PRODUCT.md 'Wide wireframe artifact')" && \
    test "$cis_specimen" != "$(record_value PRODUCT.md 'Narrow wireframe artifact')" || \
    fail "interface system specimen must be a distinct artifact"
  cis_render=$(record_value PRODUCT.md 'Interface system render artifact')
  cis_narrow_render=$(record_value PRODUCT.md 'Interface system narrow render artifact')
  valid_raster_artifact_path "$cis_render" "interface system rendered capture"
  valid_raster_artifact_path "$cis_narrow_render" "interface system narrow rendered capture"
  require_image_viewport "$cis_render" "$(record_value PRODUCT.md 'Wide wireframe viewport')" \
    "interface system wide rendered capture"
  require_image_viewport "$cis_narrow_render" "$(record_value PRODUCT.md 'Narrow wireframe viewport')" \
    "interface system narrow rendered capture"
  test "$cis_render" != "$cis_narrow_render" && \
    test "$(image_pixel_digest "$cis_render")" != "$(image_pixel_digest "$cis_narrow_render")" || \
    fail "interface system wide and narrow captures must be distinct decoded renders"
  for cis_capture in "$cis_render" "$cis_narrow_render"; do
    test "$cis_capture" != "$(record_value PRODUCT.md 'Wide wireframe render artifact')" && \
      test "$cis_capture" != "$(record_value PRODUCT.md 'Narrow wireframe render artifact')" || \
      fail "interface system requires distinct rendered capture paths"
  done
  test "$(image_pixel_digest "$cis_render")" != \
    "$(image_pixel_digest "$(record_value PRODUCT.md 'Wide wireframe render artifact')")" && \
    test "$(image_pixel_digest "$cis_narrow_render")" != \
    "$(image_pixel_digest "$(record_value PRODUCT.md 'Narrow wireframe render artifact')")" || \
    fail "interface system captures must differ visibly from wireframes"
  require_render_binding 'Interface system render binding' "$cis_specimen" "$cis_render" \
    "$(record_value PRODUCT.md 'Wide wireframe viewport')"
  require_render_binding 'Interface system narrow render binding' "$cis_specimen" \
    "$cis_narrow_render" "$(record_value PRODUCT.md 'Narrow wireframe viewport')"
  cis_visible_html=$(strip_markup_comments "$ROOT/$cis_specimen")
  for cis_specimen_term in typography spacing density color CTA trust form error disclosure focus narrow; do
    printf '%s\n' "$cis_visible_html" | grep -Ei "$cis_specimen_term" >/dev/null || \
      fail "interface system specimen does not visibly expose $cis_specimen_term"
  done
  for cis_html_pattern in '<style([[:space:]>])' --custom-property '@media' ':focus' \
    'prefers-reduced-motion' '<main([[:space:]>])' '<form([[:space:]>])' '<input([[:space:]>])' \
    '<button([[:space:]>])' '<details([[:space:]>])' '<summary([[:space:]>])'; do
    case "$cis_html_pattern" in
      --custom-property) printf '%s\n' "$cis_visible_html" | grep -E -- '--[A-Za-z0-9-]+[[:space:]]*:' >/dev/null ;;
      *) printf '%s\n' "$cis_visible_html" | grep -Ei "$cis_html_pattern" >/dev/null ;;
    esac || fail "interface system specimen lacks rendered pattern: $cis_html_pattern"
  done
  cis_element_count=$(printf '%s\n' "$cis_visible_html" | grep -Eo '<(main|header|nav|section|article|form|label|input|button|details|summary|h[1-6]|p)([[:space:]>])' | wc -l | tr -d ' ')
  test "$cis_element_count" -ge 20 || fail "interface system specimen needs at least twenty visible semantic elements"
  test "$(printf '%s\n' "$cis_visible_html" | grep -Eo '(RULE|PAT)-[A-Za-z0-9-]+' | sort -u | awk 'NF { n++ } END { print n+0 }')" -ge 5 || \
    fail "interface system specimen must trace at least five RULE/PAT IDs"
}

check_structural_design_contract() {
  require_direction_parameters PRODUCT.md 'Visual direction parameters'
  require_structural_fingerprint PRODUCT.md 'Structural fingerprint'
  require_record_length PRODUCT.md 'Locked visual system' 180
  csdc_lock=$(record_value PRODUCT.md 'Locked visual system')
  for csdc_term in palette type spacing grid density radii icon imagery motion component \
    token state responsive; do
    echo "$csdc_lock" | grep -Ei "$csdc_term" >/dev/null || \
      fail "PRODUCT.md locked visual system must address $csdc_term"
  done
  require_record_length PRODUCT.md 'Reference differences and anti-copy rules' 160
  require_record_ids PRODUCT.md 'Reference differences and anti-copy rules' DESIGN 3
  csdc_difference=$(record_value PRODUCT.md 'Reference differences and anti-copy rules')
  for csdc_term in adopt adapt reject 'product-specific|recompos' 'not copy|anti-copy'; do
    echo "$csdc_difference" | grep -Ei "$csdc_term" >/dev/null || \
      fail "PRODUCT.md reference differences must address $csdc_term"
  done
  require_record_length PRODUCT.md 'Proof integrity and product-chrome audit' 120
  csdc_proof=$(record_value PRODUCT.md 'Proof integrity and product-chrome audit')
  for csdc_term in metric logo testimonial 'fabricat|verified' 'fake chrome|browser|device' \
    'fixture|debug|QA'; do
    echo "$csdc_proof" | grep -Ei "$csdc_term" >/dev/null || \
      fail "PRODUCT.md proof/chrome audit must address $csdc_term"
  done
  csdc_comp=$(record_value PRODUCT.md 'Generated visual comp evidence')
  named "$csdc_comp" || fail "PRODUCT.md must record generated visual comp evidence or none"
  if test "$csdc_comp" != none; then
    require_record_ids PRODUCT.md 'Generated visual comp evidence' SRC 1
    for csdc_source_id in $(record_ids PRODUCT.md 'Generated visual comp evidence' SRC); do
      test "$(source_field "$csdc_source_id" source_class)" = ai_generated_material || \
        fail "generated visual comps must remain classified as ai_generated_material"
    done
    echo "$csdc_comp" | grep -Ei 'analysis|hierarchy|spacing|typography' >/dev/null || \
      fail "generated visual comp evidence requires a pre-code visual analysis"
  fi
}

check_representative_product_screen() {
  crps_source=$(record_value PRODUCT.md 'Representative product screen artifact')
  valid_artifact_path "$crps_source" "representative product screen"
  case "$crps_source" in
    *.html) ;;
    *) fail "representative product screen must be inspectable HTML" ;;
  esac
  test "$crps_source" != "$(record_value PRODUCT.md 'Interface system specimen artifact')" || \
    fail "a component specimen cannot substitute for the representative product screen"
  crps_wide=$(record_value PRODUCT.md 'Representative wide render artifact')
  crps_narrow=$(record_value PRODUCT.md 'Representative narrow render artifact')
  valid_raster_artifact_path "$crps_wide" "representative wide product capture"
  valid_raster_artifact_path "$crps_narrow" "representative narrow product capture"
  require_image_viewport "$crps_wide" "$(record_value PRODUCT.md 'Wide wireframe viewport')" \
    "representative wide product capture"
  require_image_viewport "$crps_narrow" "$(record_value PRODUCT.md 'Narrow wireframe viewport')" \
    "representative narrow product capture"
  test "$crps_wide" != "$crps_narrow" && ! cmp -s "$ROOT/$crps_wide" "$ROOT/$crps_narrow" || \
    fail "representative wide and narrow product captures must be distinct"
  require_render_binding 'Representative wide render binding' "$crps_source" "$crps_wide" \
    "$(record_value PRODUCT.md 'Wide wireframe viewport')"
  require_render_binding 'Representative narrow render binding' "$crps_source" "$crps_narrow" \
    "$(record_value PRODUCT.md 'Narrow wireframe viewport')"
  crps_visible=$(strip_markup_comments "$ROOT/$crps_source")
  for crps_pattern in '<main([[:space:]>])' '<h1([[:space:]>])' '<(button|a)([[:space:]>])'; do
    printf '%s\n' "$crps_visible" | grep -Ei "$crps_pattern" >/dev/null || \
      fail "representative product screen lacks $crps_pattern"
  done
  crps_elements=$(printf '%s\n' "$crps_visible" | grep -Eo '<(main|header|nav|section|article|form|label|input|select|textarea|button|a|h[1-6]|p|figure|img)([[:space:]>])' | wc -l | tr -d ' ' || true)
  test "$crps_elements" -ge 16 || \
    fail "representative product screen needs a substantive product composition"
  crps_visible_words=$(html_visible_text "$ROOT/$crps_source" | wc -w | tr -d ' ')
  test "$crps_visible_words" -ge 40 || \
    fail "representative product screen needs substantive user-facing content"
  for crps_flow in $(record_ids PRODUCT.md 'Critical flow IDs' FLOW); do
    printf '%s\n' "$crps_visible" | grep -Eq "data-flow=\"$crps_flow\"" || \
      fail "representative product screen must bind critical flow $crps_flow"
  done
  reject_internal_ui_scaffolding "$crps_source" "representative product screen"
}

design_package_digest() {
  for dpd_label in \
    'Wide wireframe artifact' \
    'Wide wireframe render artifact' \
    'Narrow wireframe artifact' \
    'Narrow wireframe render artifact' \
    'Interface system artifact' \
    'Interface system specimen artifact' \
    'Interface system render artifact' \
    'Interface system narrow render artifact' \
    'Representative product screen artifact' \
    'Representative wide render artifact' \
    'Representative narrow render artifact'; do
    dpd_path=$(record_value PRODUCT.md "$dpd_label")
    printf '%s:%s\n' "$dpd_label" "$(file_digest "$ROOT/$dpd_path")"
  done | LC_ALL=C sort -u | stream_digest
}

design_review_package_digest() {
  drpd_artifact_digest=$1
  printf '%s:%s\n' \
    'design-artifacts' "$drpd_artifact_digest" \
    'research-record' "$(file_digest "$ROOT/RESEARCH.md")" \
    'source-register' "$(file_digest "$ROOT/SOURCES.yaml")" \
    'design-corpus' "$(file_digest "$DESIGN_CORPUS")" \
    'design-corpus-digests' "$(file_digest "$DESIGN_CORPUS_DIGESTS")" \
    'product-design-skill' "$(file_digest "$SKILL_DIR/../product-design/SKILL.md")" \
    'visual-reasoning' "$(file_digest "$SKILL_DIR/../product-design/references/visual-and-component-reasoning.md")" \
    'structural-quality' "$(file_digest "$SKILL_DIR/../product-design/references/structural-quality.md")" \
    | LC_ALL=C sort -u | stream_digest
}

content_block_digest() {
  cbd_file=$1
  cbd_id=$2
  awk -v start="<!-- kaari-content:$cbd_id:start -->" \
      -v end="<!-- kaari-content:$cbd_id:end -->" '
    $0 == start { inside=1; found=1; next }
    $0 == end && inside { closed=1; exit }
    inside { print }
    END { if (!found || !closed) exit 2 }
  ' "$ROOT/$cbd_file" | stream_digest
}

implementation_tree_digest() {
  itd_path=$(top_value implementation_path)
  test -d "$ROOT/$itd_path" || fail "implementation package path is missing: $itd_path"
  find "$ROOT/$itd_path" -type f -print | LC_ALL=C sort | while IFS= read -r itd_file; do
    itd_relative=${itd_file#"$ROOT/"}
    printf '%s:%s\n' "$itd_relative" "$(file_digest "$itd_file")"
  done | stream_digest
}

checkpoint_package_digest() {
  cpd_checkpoint=$1
  case "$cpd_checkpoint" in
    research_synthesis_critique)
      printf '%s:%s\n' \
        RESEARCH.md "$(file_digest "$ROOT/RESEARCH.md")" \
        SOURCES.yaml "$(file_digest "$ROOT/SOURCES.yaml")" \
        product-research-skill "$(file_digest "$SKILL_DIR/../product-research/SKILL.md")" \
        design-corpus "$(file_digest "$DESIGN_CORPUS")" \
        design-corpus-digests "$(file_digest "$DESIGN_CORPUS_DIGESTS")" \
        | LC_ALL=C sort -u | stream_digest
      ;;
    assumption_challenge)
      printf '%s:%s\n' \
        feature-intent "$(content_block_digest PRODUCT.md feature_intent)" \
        context-memory "$(content_block_digest PRODUCT.md context_memory)" \
        ux-model "$(content_block_digest PRODUCT.md ux_model)" \
        research "$(file_digest "$ROOT/RESEARCH.md")" \
        sources "$(file_digest "$ROOT/SOURCES.yaml")" \
        assumption-reference "$(file_digest "$SKILL_DIR/../product-design/references/assumption-challenge.md")" \
        | LC_ALL=C sort -u | stream_digest
      ;;
    accessibility)
      printf '%s:%s\n' \
        design-review "$(design_review_package_digest "$(design_package_digest)")" \
        components "$(content_block_digest PRODUCT.md component_reasoning)" \
        states "$(content_block_digest PRODUCT.md state_generation)" \
        accessibility-reference "$(file_digest "$SKILL_DIR/../product-design/references/accessibility-review.md")" \
        | LC_ALL=C sort -u | stream_digest
      ;;
    review_and_evaluation)
      printf '%s:%s\n' \
        implementation "$(implementation_tree_digest)" \
        implementation-verification "$(content_block_digest PRODUCT.md implementation_verification)" \
        deployment-plan "$(content_block_digest PRODUCT.md deployment_planning)" \
        design-review "$(design_review_package_digest "$(design_package_digest)")" \
        evaluation-reference "$(file_digest "$SKILL_DIR/../product-review/references/evaluation.md")" \
        | LC_ALL=C sort -u | stream_digest
      ;;
    release_decision)
      printf '%s:%s\n' \
        evaluation-package "$(checkpoint_package_digest review_and_evaluation)" \
        evaluation-result "$(content_block_digest REVIEW.md review_and_evaluation)" \
        release-reference "$(file_digest "$SKILL_DIR/../product-review/references/release.md")" \
        | LC_ALL=C sort -u | stream_digest
      ;;
    *) fail "unknown critic checkpoint package: $cpd_checkpoint" ;;
  esac
}

check_first_pass_wireframes() {
  fpw_wide=$1
  fpw_narrow=$2
  fpw_wide_viewport=$3
  fpw_narrow_viewport=$4
  test "$fpw_wide" != "$fpw_narrow" && ! cmp -s "$ROOT/$fpw_wide" "$ROOT/$fpw_narrow" || \
    fail "first-pass wide and narrow wireframes must be distinct SVG sources"
  for fpw_source in "$fpw_wide" "$fpw_narrow"; do
    reject_nonrendering_surface "$fpw_source" "first-pass wireframe $fpw_source"
    fpw_visible=$(strip_markup_comments "$ROOT/$fpw_source")
    if printf '%s\n' "$fpw_visible" | grep -Eiq \
      '<defs([[:space:]>])|display[[:space:]]*([=:][[:space:]]*|=[[:space:]]*"[^";]*;[[:space:]]*)none|visibility[[:space:]]*([=:][[:space:]]*|=[[:space:]]*"[^";]*;[[:space:]]*)hidden|opacity[[:space:]]*([=:][[:space:]]*|=[[:space:]]*"[^";]*;[[:space:]]*)0([.;"[:space:]])|(width|height)[[:space:]]*=[[:space:]]*"0"'; then
      fail "first-pass wireframe $fpw_source cannot hide evidence in definitions or invisible groups"
    fi
    fpw_svg_open=$(printf '%s\n' "$fpw_visible" | grep -Eo '<svg[^>]*>' | head -n 1 || true)
    named "$fpw_svg_open" || fail "first-pass wireframe $fpw_source must declare an SVG root"
    fpw_primitives=$(printf '%s\n' "$fpw_visible" | \
      grep -Eoc '<(g|rect|line|path|circle|ellipse|polyline|polygon|text)([[:space:]>])' || true)
    test "$fpw_primitives" -ge 12 || \
      fail "first-pass wireframe $fpw_source needs at least twelve visible primitives"
  done
  fpw_wide_width=${fpw_wide_viewport%x*}
  fpw_wide_height=${fpw_wide_viewport#*x}
  fpw_narrow_width=${fpw_narrow_viewport%x*}
  fpw_narrow_height=${fpw_narrow_viewport#*x}
  fpw_wide_open=$(strip_markup_comments "$ROOT/$fpw_wide" | grep -Eo '<svg[^>]*>' | head -n 1 || true)
  fpw_narrow_open=$(strip_markup_comments "$ROOT/$fpw_narrow" | grep -Eo '<svg[^>]*>' | head -n 1 || true)
  printf '%s\n' "$fpw_wide_open" | grep -Eq "width=\"$fpw_wide_width\"" && \
    printf '%s\n' "$fpw_wide_open" | grep -Eq "height=\"$fpw_wide_height\"" || \
    fail "first-pass wide wireframe SVG dimensions must match $fpw_wide_viewport"
  printf '%s\n' "$fpw_narrow_open" | grep -Eq "width=\"$fpw_narrow_width\"" && \
    printf '%s\n' "$fpw_narrow_open" | grep -Eq "height=\"$fpw_narrow_height\"" || \
    fail "first-pass narrow wireframe SVG dimensions must match $fpw_narrow_viewport"
  require_ids_in_artifacts "$(record_ids PRODUCT.md 'Critical flow IDs' FLOW)" \
    "$fpw_wide" "$fpw_narrow" id "first-pass wireframe flow"
  require_ids_in_artifacts "$(record_ids PRODUCT.md 'Required state IDs' STATE)" \
    "$fpw_wide" "$fpw_narrow" data-state "first-pass wireframe state"
  for fpw_annotation in ANN-DATA ANN-LATENCY ANN-PERMISSION ANN-VALIDATION ANN-FAILURE \
    ANN-RECOVERY ANN-A11Y ANN-RESPONSIVE; do
    strip_markup_comments "$ROOT/$fpw_wide" | \
      grep -Eq "data-annotation=\"$fpw_annotation\"" || \
      fail "first-pass wide wireframe is missing visible $fpw_annotation"
    strip_markup_comments "$ROOT/$fpw_narrow" | \
      grep -Eq "data-annotation=\"$fpw_annotation\"" || \
      fail "first-pass narrow wireframe is missing visible $fpw_annotation"
  done
}

check_first_pass_interface_system() {
  fpis_artifact=$1
  fpis_visible=$(strip_markup_comments "$ROOT/$fpis_artifact")
  fpis_words=$(printf '%s\n' "$fpis_visible" | wc -w | tr -d ' ')
  test "$fpis_words" -ge 300 || \
    fail "first-pass interface system needs at least 300 visible reviewable words"
  for fpis_heading in \
    '## Evidence and benchmark' \
    '## Typography' \
    '## Layout and responsive grid' \
    '## Spacing and density' \
    '## Color and semantics' \
    '## Imagery and iconography' \
    '## Components and patterns' \
    '## Forms, errors, and disclosure' \
    '## States and feedback' \
    '## Accessibility' \
    '## Tokens or implementation mapping' \
    '## Rejected alternatives'; do
    fpis_count=$(printf '%s\n' "$fpis_visible" | \
      awk -v line="$fpis_heading" '$0 == line { count++ } END { print count+0 }')
    test "$fpis_count" -eq 1 || \
      fail "first-pass interface system requires exactly one $fpis_heading section"
    fpis_section=$(printf '%s\n' "$fpis_visible" | awk -v heading="$fpis_heading" '
      $0 == heading { inside=1; next }
      inside && /^## / { exit }
      inside { print }
    ')
    fpis_section_words=$(printf '%s\n' "$fpis_section" | wc -w | tr -d ' ')
    test "$fpis_section_words" -ge 20 || \
      fail "first-pass interface-system $fpis_heading needs at least 20 reviewable words"
    case "$fpis_heading" in
      '## Evidence and benchmark') fpis_terms='SRC-|OBS-|limitation|applicab' ;;
      '## Typography') fpis_terms='font|font-size|line-height|measure' ;;
      '## Layout and responsive grid') fpis_terms='grid|container|breakpoint|narrow' ;;
      '## Spacing and density') fpis_terms='scale|density|gap|rhythm' ;;
      '## Color and semantics') fpis_terms='semantic|contrast|token|state' ;;
      '## Imagery and iconography') fpis_terms='aspect|crop|alt|icon' ;;
      '## Components and patterns') fpis_terms='CTA|trust|support|hierarchy' ;;
      '## Forms, errors, and disclosure') fpis_terms='input|validation|error|disclosure' ;;
      '## States and feedback') fpis_terms='loading|empty|success|recovery' ;;
      '## Accessibility') fpis_terms='focus|keyboard|reduced.motion|contrast' ;;
      '## Tokens or implementation mapping') fpis_terms='token|variable|mapping|fallback' ;;
      '## Rejected alternatives') fpis_terms='rejected|because|trade.?off|generic' ;;
    esac
    printf '%s\n' "$fpis_terms" | tr '|' '\n' | while IFS= read -r fpis_term; do
      printf '%s\n' "$fpis_section" | grep -Ei "$fpis_term" >/dev/null || \
        fail "first-pass interface-system $fpis_heading lacks concrete $fpis_term evidence"
    done
  done
  fpis_sources=$(printf '%s\n' "$fpis_visible" | grep -Eo 'SRC-[A-Za-z0-9-]+' | sort -u || true)
  fpis_observations=$(printf '%s\n' "$fpis_visible" | grep -Eo 'OBS-[A-Za-z0-9-]+' | sort -u || true)
  fpis_rules=$(printf '%s\n' "$fpis_visible" | grep -Eo 'RULE-[A-Za-z0-9-]+' | sort -u || true)
  fpis_patterns=$(printf '%s\n' "$fpis_visible" | grep -Eo 'PAT-[A-Za-z0-9-]+' | sort -u || true)
  fpis_decisions=$(printf '%s\n' "$fpis_visible" | grep -Eo 'DSN-[A-Za-z0-9-]+' | sort -u || true)
  test "$fpis_sources" = "$(record_ids PRODUCT.md 'Interface system research source IDs' SRC)" || \
    fail "first-pass interface system must cite the exact approved interface-system source set"
  test "$fpis_observations" = "$(record_ids PRODUCT.md 'Core interface benchmark' OBS)" || \
    fail "first-pass interface system must cite the exact approved benchmark observations"
  for fpis_source in $fpis_sources; do
    test "$(source_field "$fpis_source" track)" = interface_system || \
      fail "first-pass interface system cites missing or wrong-track source $fpis_source"
  done
  for fpis_observation in $fpis_observations; do
    fpis_observation_source=$(observation_field "$fpis_observation" source_id)
    test "$(observation_field "$fpis_observation" lens)" = interface_system && \
      test "$(source_field "$fpis_observation_source" track)" = interface_system || \
      fail "first-pass interface system cites missing or wrong-lens observation $fpis_observation"
  done
  test "$(printf '%s\n' "$fpis_rules" | awk 'NF { n++ } END { print n+0 }')" -ge 10 || \
    fail "first-pass interface system must define at least ten stable RULE IDs"
  test "$(printf '%s\n' "$fpis_patterns" | awk 'NF { n++ } END { print n+0 }')" -ge 6 || \
    fail "first-pass interface system must define at least six stable PAT IDs"
  test "$(printf '%s\n' "$fpis_decisions" | awk 'NF { n++ } END { print n+0 }')" -ge 3 || \
    fail "first-pass interface system must define at least three product-specific DSN IDs"
}

check_first_pass_specimen() {
  fps_artifact=$1
  reject_nonrendering_surface "$fps_artifact" "first-pass interface-system specimen"
  fps_visible=$(strip_markup_comments "$ROOT/$fps_artifact")
  for fps_term in typography spacing density color CTA trust form error disclosure focus narrow; do
    printf '%s\n' "$fps_visible" | grep -Ei "$fps_term" >/dev/null || \
      fail "first-pass interface-system specimen does not visibly expose $fps_term"
  done
  for fps_pattern in '<style([[:space:]>])' --custom-property '@media' ':focus' \
    'prefers-reduced-motion' '<main([[:space:]>])' '<form([[:space:]>])' \
    '<input([[:space:]>])' '<button([[:space:]>])' '<details([[:space:]>])' \
    '<summary([[:space:]>])'; do
    case "$fps_pattern" in
      --custom-property) printf '%s\n' "$fps_visible" | grep -E -- '--[A-Za-z0-9-]+[[:space:]]*:' >/dev/null ;;
      *) printf '%s\n' "$fps_visible" | grep -Ei "$fps_pattern" >/dev/null ;;
    esac || fail "first-pass interface-system specimen lacks rendered pattern: $fps_pattern"
  done
  fps_elements=$(printf '%s\n' "$fps_visible" | \
    grep -Eo '<(main|header|nav|section|article|form|label|input|button|details|summary|h[1-6]|p)([[:space:]>])' | \
    wc -l | tr -d ' ')
  test "$fps_elements" -ge 20 || \
    fail "first-pass interface-system specimen needs at least twenty visible semantic elements"
  fps_words=$(html_visible_text "$ROOT/$fps_artifact" | wc -w | tr -d ' ')
  test "$fps_words" -ge 60 || \
    fail "first-pass interface-system specimen needs substantive visible content"
  test "$(printf '%s\n' "$fps_visible" | grep -Eo '(RULE|PAT)-[A-Za-z0-9-]+' | \
    sort -u | awk 'NF { n++ } END { print n+0 }')" -ge 5 || \
    fail "first-pass interface-system specimen must visibly trace at least five RULE/PAT IDs"
}

check_first_pass_product_screen() {
  fpps_artifact=$1
  reject_nonrendering_surface "$fpps_artifact" "first-pass representative product screen"
  fpps_visible=$(strip_markup_comments "$ROOT/$fpps_artifact")
  for fpps_pattern in '<main([[:space:]>])' '<h1([[:space:]>])' '<(button|a)([[:space:]>])'; do
    printf '%s\n' "$fpps_visible" | grep -Ei "$fpps_pattern" >/dev/null || \
      fail "first-pass representative product screen lacks $fpps_pattern"
  done
  fpps_elements=$(printf '%s\n' "$fpps_visible" | \
    grep -Eo '<(main|header|nav|section|article|form|label|input|select|textarea|button|a|h[1-6]|p|figure|img)([[:space:]>])' | \
    wc -l | tr -d ' ' || true)
  test "$fpps_elements" -ge 16 || \
    fail "first-pass representative product screen needs a substantive product composition"
  fpps_words=$(html_visible_text "$ROOT/$fpps_artifact" | wc -w | tr -d ' ')
  test "$fpps_words" -ge 40 || \
    fail "first-pass representative product screen needs substantive user-facing content"
  for fpps_flow in $(record_ids PRODUCT.md 'Critical flow IDs' FLOW); do
    printf '%s\n' "$fpps_visible" | grep -Eq "data-flow=\"$fpps_flow\"" || \
      fail "first-pass representative product screen must bind critical flow $fpps_flow"
  done
  reject_internal_ui_scaffolding "$fpps_artifact" "first-pass representative product screen"
}

check_first_pass_render_row() {
  fprr_label=$1
  fprr_expected_source_role=$2
  fprr_source_path=$3
  fprr_row=$(printf '%s\n' "$fpp_rows" | \
    awk -F'|' -v wanted="$fprr_label" '$1 == wanted { print; exit }')
  fprr_render_path=$(printf '%s\n' "$fprr_row" | cut -d'|' -f2)
  fprr_source_role=$(printf '%s\n' "$fprr_row" | cut -d'|' -f4)
  fprr_source_digest=$(printf '%s\n' "$fprr_row" | cut -d'|' -f5)
  fprr_viewport=$(printf '%s\n' "$fprr_row" | cut -d'|' -f6)
  fprr_tool=$(printf '%s\n' "$fprr_row" | cut -d'|' -f7)
  fprr_version=$(printf '%s\n' "$fprr_row" | cut -d'|' -f8)
  fprr_captured=$(printf '%s\n' "$fprr_row" | cut -d'|' -f9)
  test "$fprr_source_role" = "$fprr_expected_source_role" || \
    fail "$fprr_label must bind source role $fprr_expected_source_role"
  test "$fprr_source_digest" = "$(file_digest "$ROOT/$fprr_source_path")" || \
    fail "$fprr_label source digest does not match archived $fprr_source_path"
  echo "$fprr_viewport" | grep -E '^[0-9]{3,4}x[0-9]{3,4}$' >/dev/null || \
    fail "$fprr_label viewport must use WIDTHxHEIGHT"
  echo "$fprr_tool" | grep -E '^[A-Za-z0-9][A-Za-z0-9._/-]*$' >/dev/null || \
    fail "$fprr_label must record a concrete render tool identifier"
  echo "$fprr_version" | grep -E '^[A-Za-z0-9][A-Za-z0-9._/-]*$' >/dev/null || \
    fail "$fprr_label must record a concrete renderer version"
  echo "$fprr_captured" | \
    grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(Z|[+-][0-9]{2}:[0-9]{2})$' >/dev/null && \
    timestamp_seconds "$fprr_captured" >/dev/null || \
    fail "$fprr_label must record a valid RFC3339 capture timestamp"
  valid_raster_artifact_path "$fprr_render_path" "first-pass $fprr_label"
  require_image_viewport "$fprr_render_path" "$fprr_viewport" "first-pass $fprr_label"
}

first_pass_package_digest() {
  fpp_manifest=$(record_value REVIEW.md 'First-pass design package manifest artifact')
  valid_artifact_path "$fpp_manifest" "first-pass design package manifest"
  case "$fpp_manifest" in
    *.md) ;;
    *) fail "first-pass design package manifest must be Markdown" ;;
  esac
  awk -F'|' '
    function trim(value) {
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      return value
    }
    /^[[:space:]]*\|/ {
      role=trim($2)
      if (role == "Package role") { header++; if (NF != 11) exit 2; next }
      if (role ~ /^-+$/) { separator++; if (NF != 11) exit 3; next }
      if (role != "") { rows++; if (NF != 11) exit 4 }
    }
    END { if (header != 1 || separator != 1 || rows != 11) exit 5 }
  ' "$ROOT/$fpp_manifest" || \
    fail "first-pass package manifest requires one exact nine-column table with eleven rows"
  fpp_rows=$(awk -F'|' '
    function trim(value) {
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      return value
    }
    /^[[:space:]]*\|/ {
      role=trim($2)
      if (role != "" && role != "Package role" && role !~ /^-+$/) {
        print role "|" trim($3) "|" trim($4) "|" trim($5) "|" trim($6) "|" \
          trim($7) "|" trim($8) "|" trim($9) "|" trim($10)
      }
    }
  ' "$ROOT/$fpp_manifest")
  test "$(printf '%s\n' "$fpp_rows" | awk 'NF { n++ } END { print n+0 }')" -eq 11 || \
    fail "first-pass package manifest must contain all eleven design package roles exactly once"
  test "$(printf '%s\n' "$fpp_rows" | cut -d'|' -f1 | sort -u | awk 'NF { n++ } END { print n+0 }')" -eq 11 || \
    fail "first-pass package manifest contains duplicate roles"
  test "$(printf '%s\n' "$fpp_rows" | cut -d'|' -f2 | sort -u | awk 'NF { n++ } END { print n+0 }')" -eq 11 || \
    fail "first-pass package manifest must use eleven distinct archived paths"

  fpp_changed=0
  fpp_digest_lines="first-pass-manifest:$(file_digest "$ROOT/$fpp_manifest")"
  fpp_wide_wireframe=''
  fpp_wide_wireframe_render=''
  fpp_narrow_wireframe=''
  fpp_narrow_wireframe_render=''
  fpp_interface_system=''
  fpp_interface_specimen=''
  fpp_interface_render=''
  fpp_interface_narrow_render=''
  fpp_product_screen=''
  fpp_product_wide_render=''
  fpp_product_narrow_render=''
  for fpp_label in \
    'Wide wireframe artifact' \
    'Wide wireframe render artifact' \
    'Narrow wireframe artifact' \
    'Narrow wireframe render artifact' \
    'Interface system artifact' \
    'Interface system specimen artifact' \
    'Interface system render artifact' \
    'Interface system narrow render artifact' \
    'Representative product screen artifact' \
    'Representative wide render artifact' \
    'Representative narrow render artifact'; do
    fpp_row=$(printf '%s\n' "$fpp_rows" | awk -F'|' -v wanted="$fpp_label" '$1 == wanted { print; exit }')
    fpp_path=$(printf '%s\n' "$fpp_row" | cut -d'|' -f2)
    fpp_declared=$(printf '%s\n' "$fpp_row" | cut -d'|' -f3)
    fpp_source_role=$(printf '%s\n' "$fpp_row" | cut -d'|' -f4)
    fpp_source_digest=$(printf '%s\n' "$fpp_row" | cut -d'|' -f5)
    fpp_viewport=$(printf '%s\n' "$fpp_row" | cut -d'|' -f6)
    fpp_tool=$(printf '%s\n' "$fpp_row" | cut -d'|' -f7)
    fpp_renderer_version=$(printf '%s\n' "$fpp_row" | cut -d'|' -f8)
    fpp_captured_at=$(printf '%s\n' "$fpp_row" | cut -d'|' -f9)
    case "$fpp_path" in
      design/first-pass/*) ;;
      *) fail "first-pass snapshot must live under design/first-pass/: $fpp_path" ;;
    esac
    case "$fpp_label" in
      'Wide wireframe artifact'|'Narrow wireframe artifact')
        case "$fpp_path" in *.svg) ;; *) fail "$fpp_label must archive an SVG source" ;; esac
        ;;
      'Interface system artifact')
        case "$fpp_path" in *.md) ;; *) fail "$fpp_label must archive a Markdown specification" ;; esac
        ;;
      'Interface system specimen artifact'|'Representative product screen artifact')
        case "$fpp_path" in *.html) ;; *) fail "$fpp_label must archive an HTML source" ;; esac
        ;;
      *)
        case "$fpp_path" in *.png) ;; *) fail "$fpp_label must archive a PNG render" ;; esac
        ;;
    esac
    valid_artifact_path "$fpp_path" "first-pass $fpp_label"
    echo "$fpp_declared" | grep -E '^[a-f0-9]{64}$' >/dev/null || \
      fail "first-pass $fpp_label must declare a lowercase SHA-256"
    fpp_actual=$(file_digest "$ROOT/$fpp_path")
    test "$fpp_declared" = "$fpp_actual" || \
      fail "first-pass manifest digest does not match $fpp_path"
    case "$fpp_label" in
      'Wide wireframe artifact') fpp_wide_wireframe=$fpp_path ;;
      'Wide wireframe render artifact') fpp_wide_wireframe_render=$fpp_path ;;
      'Narrow wireframe artifact') fpp_narrow_wireframe=$fpp_path ;;
      'Narrow wireframe render artifact') fpp_narrow_wireframe_render=$fpp_path ;;
      'Interface system artifact') fpp_interface_system=$fpp_path ;;
      'Interface system specimen artifact') fpp_interface_specimen=$fpp_path ;;
      'Interface system render artifact') fpp_interface_render=$fpp_path ;;
      'Interface system narrow render artifact') fpp_interface_narrow_render=$fpp_path ;;
      'Representative product screen artifact') fpp_product_screen=$fpp_path ;;
      'Representative wide render artifact') fpp_product_wide_render=$fpp_path ;;
      'Representative narrow render artifact') fpp_product_narrow_render=$fpp_path ;;
    esac
    case "$fpp_label" in
      'Wide wireframe artifact'|'Narrow wireframe artifact'|'Interface system artifact'|\
      'Interface system specimen artifact'|'Representative product screen artifact')
        test "$fpp_source_role" = not_applicable && \
          test "$fpp_source_digest" = not_applicable && \
          test "$fpp_viewport" = not_applicable && \
          test "$fpp_tool" = not_applicable && \
          test "$fpp_renderer_version" = not_applicable && \
          test "$fpp_captured_at" = not_applicable || \
          fail "first-pass source row $fpp_label must mark render-only metadata not_applicable"
        ;;
    esac
    fpp_final_path=$(record_value PRODUCT.md "$fpp_label")
    if ! cmp -s "$ROOT/$fpp_path" "$ROOT/$fpp_final_path"; then
      fpp_changed=$((fpp_changed + 1))
    fi
    fpp_digest_lines="$fpp_digest_lines\n$fpp_label|path:$fpp_path|sha256:$fpp_actual|source-role:$fpp_source_role|source-sha256:$fpp_source_digest|viewport:$fpp_viewport|tool:$fpp_tool|renderer-version:$fpp_renderer_version|captured-at:$fpp_captured_at"
  done
  test "$fpp_changed" -ge 1 || \
    fail "autonomous design revision must change at least one archived package artifact"

  check_first_pass_render_row 'Wide wireframe render artifact' \
    'Wide wireframe artifact' "$fpp_wide_wireframe"
  fpp_wide_viewport=$fprr_viewport
  check_first_pass_render_row 'Narrow wireframe render artifact' \
    'Narrow wireframe artifact' "$fpp_narrow_wireframe"
  fpp_narrow_viewport=$fprr_viewport
  test "$fpp_wide_viewport" != "$fpp_narrow_viewport" && \
    test "${fpp_wide_viewport%x*}" -gt "${fpp_narrow_viewport%x*}" || \
    fail "first-pass wide and narrow render viewports must be materially different"
  check_first_pass_render_row 'Interface system render artifact' \
    'Interface system specimen artifact' "$fpp_interface_specimen"
  test "$fprr_viewport" = "$fpp_wide_viewport" || \
    fail "first-pass wide interface render must use the wide wireframe viewport"
  check_first_pass_render_row 'Interface system narrow render artifact' \
    'Interface system specimen artifact' "$fpp_interface_specimen"
  test "$fprr_viewport" = "$fpp_narrow_viewport" || \
    fail "first-pass narrow interface render must use the narrow wireframe viewport"
  check_first_pass_render_row 'Representative wide render artifact' \
    'Representative product screen artifact' "$fpp_product_screen"
  test "$fprr_viewport" = "$fpp_wide_viewport" || \
    fail "first-pass representative wide render must use the wide wireframe viewport"
  check_first_pass_render_row 'Representative narrow render artifact' \
    'Representative product screen artifact' "$fpp_product_screen"
  test "$fprr_viewport" = "$fpp_narrow_viewport" || \
    fail "first-pass representative narrow render must use the narrow wireframe viewport"

  check_first_pass_wireframes "$fpp_wide_wireframe" "$fpp_narrow_wireframe" \
    "$fpp_wide_viewport" "$fpp_narrow_viewport"
  check_first_pass_interface_system "$fpp_interface_system"
  check_first_pass_specimen "$fpp_interface_specimen"
  check_first_pass_product_screen "$fpp_product_screen"

  fpp_render_pixel_count=$(printf '%s\n' \
    "$(image_pixel_digest "$fpp_wide_wireframe_render")" \
    "$(image_pixel_digest "$fpp_narrow_wireframe_render")" \
    "$(image_pixel_digest "$fpp_interface_render")" \
    "$(image_pixel_digest "$fpp_interface_narrow_render")" \
    "$(image_pixel_digest "$fpp_product_wide_render")" \
    "$(image_pixel_digest "$fpp_product_narrow_render")" | \
    sort -u | awk 'NF { n++ } END { print n+0 }')
  test "$fpp_render_pixel_count" -eq 6 || \
    fail "all six first-pass render roles must contain distinct decoded pixels"
  fpp_artifact_digest=$(printf '%b\n' "$fpp_digest_lines" | awk 'NF' | LC_ALL=C sort -u | stream_digest)
  design_review_package_digest "$fpp_artifact_digest"
}

require_quality_score() {
  rqs_file=$1
  rqs_label=$2
  rqs_value=$(record_value "$rqs_file" "$rqs_label")
  echo "$rqs_value" | grep -E '^[45]/5([[:space:]]*[-:—][[:space:]]*).{30,}$' >/dev/null || \
    fail "$rqs_file $rqs_label must be 4/5 or 5/5 with location-specific visible evidence"
}

check_risk_decision() {
  crd_kind=$1
  crd_file=$2
  crd_label=$3
  crd_ref_key=$4
  crd_canonical_ref=$5
  crd_marker_status=$6
  case "$crd_kind" in
    domain) crd_step=5 ;;
    assumption) crd_step=7 ;;
    accessibility) crd_step=14 ;;
    evaluation) crd_step=18 ;;
    *) fail "unknown risk decision kind: $crd_kind" ;;
  esac
  test "$(mode_at_step "$crd_step")" = human_gated || \
    fail "$crd_label cannot be accepted under autonomous authority; resolve, descope, or switch modes prospectively"
  external_owner "$(top_value risk_owner)" "$crd_label"
  test "$(top_value "$crd_ref_key")" = "$crd_canonical_ref" || \
    fail "$crd_label must use $crd_canonical_ref"
  valid_ref "$(top_value "$crd_ref_key")" "$crd_label"
  test "$(record_value "$crd_file" "$crd_label owner")" = "$(top_value risk_owner)" || \
    fail "$crd_file $crd_label owner must match risk_owner"
  crd_finding_ids=$(record_value "$crd_file" "$crd_label finding IDs")
  echo "$crd_finding_ids" | grep -E 'FND-[A-Za-z0-9-]+' >/dev/null || \
    fail "$crd_file $crd_label must name accepted finding IDs"
  require_record_length "$crd_file" "$crd_label scope" 8
  require_record_length "$crd_file" "$crd_label rationale" 20
  require_timestamp "$crd_file" "$crd_label timestamp"
  case "$crd_kind" in
    domain) crd_receipt_label='Research critic receipt ID' ;;
    assumption) crd_receipt_label='Assumption critic receipt ID' ;;
    accessibility) crd_receipt_label='Accessibility critic receipt ID' ;;
    evaluation) crd_receipt_label='Evaluation critic receipt ID' ;;
  esac
  crd_receipt_id=$(record_value REVIEW.md "$crd_receipt_label")
  named "$crd_receipt_id" || fail "$crd_file $crd_label requires its critic receipt"
  require_timestamp_order "$(critic_receipt_field "$crd_receipt_id" 9)" \
    "$(record_value "$crd_file" "$crd_label timestamp")" nondecreasing \
    "$crd_file $crd_label decision sequencing"
  exact_marker "$crd_file" "<!-- kaari-risk:$crd_kind status:$crd_marker_status -->" \
    "<!-- kaari-risk:$crd_kind " "$crd_file $crd_label"
}

check_research_execution() {
  test -s "$ROOT/SOURCES.yaml" || fail "step 4 requires the claim-level SOURCES.yaml register"
  grep -Fqx '  status: complete' "$ROOT/SOURCES.yaml" || \
    fail "step 4 requires SOURCES.yaml register status complete"
  sh "$SKILL_DIR/../product-research/scripts/check-sources.sh" "$ROOT/SOURCES.yaml" >/dev/null || \
    fail "step 4 source register failed substantive validation"
  while IFS='|' read -r track label; do
    marker=$(awk -v prefix="<!-- kaari-track:$track " 'index($0, prefix) == 1 { print }' "$ROOT/RESEARCH.md")
    marker_count=$(printf '%s\n' "$marker" | awk 'NF { count++ } END { print count+0 }')
    test "$marker_count" -eq 1 || fail "step 4 requires exactly one disposition for research track: $track"
    echo "$marker" | grep -E "^<!-- kaari-track:$track status:(complete|not_applicable) -->$" >/dev/null || \
      fail "step 4 has an invalid disposition for research track: $track"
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
interface_system|Interface system
EOF
  exact_marker RESEARCH.md '<!-- kaari-track:interface_system status:complete -->' \
    '<!-- kaari-track:interface_system ' 'interface system research track'
  require_interface_sources RESEARCH.md 'Interface system track source IDs'
  for benchmark in \
    'Typography and hierarchy benchmark' \
    'Layout, spacing, density, and editorial benchmark' \
    'Responsive and mobile IA benchmark' \
    'Forms, validation, and errors benchmark' \
    'Disclosure and FAQ benchmark' \
    'Trust, proof, and constraints benchmark'; do
    require_interface_benchmark "$benchmark"
  done
  check_design_corpus
}

maker=$(top_value maker_identity)
critic=$(top_value critic_identity)
execution_mode=$(top_value execution_mode)
case "$execution_mode" in
  human_gated|autonomous) ;;
  *) fail "execution_mode must be human_gated or autonomous" ;;
esac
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
      exact_marker "$evidence_file" "<!-- kaari-step:$id status:complete -->" \
        "<!-- kaari-step:$id " "step $order evidence"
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

if test "$completed" -gt 0; then
  runtime_kind=$(top_value runtime_kind)
  case "$runtime_kind" in
    codex|claude_code) ;;
    custom-*)
      echo "$runtime_kind" | grep -E '^custom-[a-z0-9]+(-[a-z0-9]+)*$' >/dev/null || \
        fail "completed work requires a lowercase hyphen-delimited custom runtime slug"
      ;;
    *) fail "completed work requires codex, claude_code, or a named custom-* instruction runtime" ;;
  esac
  named "$(top_value maker_runtime_task_id)" || \
    fail "completed work requires the maker runtime task/session ID"
fi
check_critic_receipt_uniqueness

case $(top_value autonomy_ever_enabled) in
  true) check_autonomy_authorization ;;
  false)
    test "$(top_value autonomy_authorization_ref)" = not_applicable || \
      fail "autonomy_authorization_ref must be not_applicable until autonomy is enabled"
    ;;
  *) fail "autonomy_ever_enabled must be true or false" ;;
esac

if test "$(status_at 1)" = complete || test "$execution_mode" = autonomous || \
  test "$(top_value mode_revision)" -gt 1; then
  check_mode_record
fi

if test "$(status_at 2)" = complete; then
  named "$(top_value domain)" || fail "step 2 requires a resolved domain"
  named "$(top_value jurisdiction)" || fail "step 2 requires a resolved jurisdiction"
  case $(top_value risk_tier) in
    low|medium|high|critical) ;;
    *) fail "step 2 requires risk_tier: low, medium, high, or critical" ;;
  esac
  case $(top_value production_intent) in
    non_production|production_bound) ;;
    *) fail "step 2 requires production_intent: non_production or production_bound" ;;
  esac
  if test "$(mode_at_step 2)" = autonomous; then
    case $(top_value risk_tier) in
      low|medium) ;;
      *) fail "autonomous mode is limited to low/medium-risk non-production work; switch modes" ;;
    esac
  fi
  case $(top_value risk_tier) in
    high|critical)
      cr_step=2
      while test "$cr_step" -le "$current_step"; do
        test "$(mode_at_step "$cr_step")" != autonomous || \
          fail "high/critical work cannot enter autonomous mode after risk classification"
        cr_step=$((cr_step + 1))
      done
      ;;
  esac
fi

if test "$(status_at 4)" = complete; then
  check_research_execution
fi

if test "$(status_at 5)" = complete; then
  research_gate=$(top_value research_gate)
  research_authority=$(top_value research_decision_authority)
  research_actor=$(top_value research_decision_actor)
  external_owner "$(top_value decision_owner)" "step 5 accountable"
  case "$research_authority" in
    named_human)
      case "$research_gate" in
        approved|approved_with_uncertainty) ;;
        *) fail "step 5 named_human authority requires approved or approved_with_uncertainty" ;;
      esac
      test "$research_actor" = "$(top_value decision_owner)" || \
        fail "step 5 human decision actor must match decision_owner"
      ;;
    delegated_autonomy)
      case "$research_gate" in
        selected_for_run|selected_for_run_with_uncertainty) ;;
        *) fail "step 5 delegated autonomy requires a selected_for_run outcome" ;;
      esac
      test "$research_actor" = "$maker" || fail "step 5 autonomous decision actor must be the maker"
      check_autonomy_authorization
      if test "$(top_value production_intent)" != non_production; then
        test "$execution_mode" = human_gated || \
          fail "autonomous direction selection is limited to non-production work"
        check_ratification
      fi
      case $(top_value risk_tier) in
        low|medium) ;;
        *) fail "autonomous direction selection cannot resolve high/critical risk" ;;
      esac
      ;;
    *) fail "step 5 has invalid research_decision_authority: $research_authority" ;;
  esac
  case "$(mode_at_step 5):$research_authority" in
    human_gated:named_human|autonomous:delegated_autonomy) ;;
    *) fail "step 5 decision authority does not match the mode timeline at step 5" ;;
  esac
  test "$(top_value research_decision_ref)" = 'RESEARCH.md#direction-decision' || \
    fail "step 5 decision must use RESEARCH.md#direction-decision"
  valid_ref "$(top_value research_decision_ref)" "step 5 decision"
  test "$(record_value RESEARCH.md 'Gate decision owner')" = "$(top_value decision_owner)" || \
    fail "RESEARCH.md gate owner must match decision_owner"
  test "$(record_value RESEARCH.md 'Gate decision authority')" = "$research_authority" || \
    fail "RESEARCH.md gate authority must match research_decision_authority"
  test "$(record_value RESEARCH.md 'Gate decision actor')" = "$research_actor" || \
    fail "RESEARCH.md gate actor must match research_decision_actor"
  require_record_length RESEARCH.md 'Gate scope' 8
  require_record_length RESEARCH.md 'Gate rationale' 20
  require_timestamp RESEARCH.md 'Gate timestamp'
  exact_marker RESEARCH.md \
    "<!-- kaari-decision:research authority:$research_authority status:$research_gate by:$research_actor -->" \
    '<!-- kaari-decision:research ' 'step 5 direction decision'
  test "$(top_value research_critic_review)" = passed || \
    fail "step 5 requires the independent research synthesis critique"
  exact_marker REVIEW.md \
    "<!-- kaari-checkpoint:research_synthesis_critique status:complete by:$critic -->" \
    '<!-- kaari-checkpoint:research_synthesis_critique ' 'step 5 critic checkpoint'
  verify_content REVIEW.md research_synthesis_critique
  research_critic_receipt_id=$(record_value REVIEW.md 'Research critic receipt ID')
  require_critic_receipt "$research_critic_receipt_id" \
    research_synthesis_critique "$(checkpoint_package_digest research_synthesis_critique)"
  require_timestamp_order "$(critic_receipt_field "$research_critic_receipt_id" 9)" \
    "$(record_value RESEARCH.md 'Gate timestamp')" nondecreasing \
    'research direction decision sequencing'
  crr_manifest=$(record_value REVIEW.md 'Reviewed design corpus manifest and revision')
  echo "$crr_manifest" | grep -F 'skills/product-research/references/design-md-corpus.md' >/dev/null && \
    echo "$crr_manifest" | grep -F '664b3e78fd1a298ba11973822da988483256d4b4' >/dev/null || \
    fail "research critic must review the canonical pinned design corpus"
  require_record_length REVIEW.md 'Design corpus coverage audit' 120
  crr_coverage=$(record_value REVIEW.md 'Design corpus coverage audit')
  for crr_term in 74 manifest 'single publisher' 'direct observation' complete; do
    echo "$crr_coverage" | grep -Ei "$crr_term" >/dev/null || \
      fail "research critic design corpus coverage audit must address $crr_term"
  done
  require_record_length REVIEW.md 'Design corpus deep-read digest audit' 120
  require_exact_id_set REVIEW.md 'Design corpus deep-read digest audit' RESEARCH.md \
    'Design corpus deep-read source IDs' SRC
  echo "$(record_value REVIEW.md 'Design corpus deep-read digest audit')" | \
    grep -Ei 'SHA-?256|digest' >/dev/null || \
    fail "research critic must verify the selected design-corpus source digests"
  require_record_length REVIEW.md 'Territory DNA and independence audit' 160
  crr_territory_audit=$(record_value REVIEW.md 'Territory DNA and independence audit')
  crr_expected_design_ids=$(for crr_number in 1 2 3; do \
    record_ids RESEARCH.md "Territory $crr_number design corpus IDs" DESIGN; \
  done | sort -u)
  test "$(record_ids REVIEW.md 'Territory DNA and independence audit' DESIGN)" = \
    "$crr_expected_design_ids" || \
    fail "research critic must audit every design-corpus entry used by the territories"
  for crr_term in DNA independent publisher direct observation anti-copy; do
    echo "$crr_territory_audit" | grep -Ei "$crr_term" >/dev/null || \
      fail "research critic territory audit must address $crr_term"
  done
  check_research_execution
  for territory in 1 2 3; do
    exact_marker RESEARCH.md "<!-- kaari-territory:$territory status:complete -->" \
      "<!-- kaari-territory:$territory " "visual territory $territory"
    require_territory_sources "Territory $territory source IDs"
    check_territory_substance "$territory"
  done
  territory_1=$(record_ids RESEARCH.md 'Territory 1 source IDs' SRC | tr '\n' ' ')
  territory_2=$(record_ids RESEARCH.md 'Territory 2 source IDs' SRC | tr '\n' ' ')
  territory_3=$(record_ids RESEARCH.md 'Territory 3 source IDs' SRC | tr '\n' ' ')
  test "$territory_1" != "$territory_2" && test "$territory_1" != "$territory_3" && \
    test "$territory_2" != "$territory_3" || \
    fail "visual territories must not reuse identical source sets"
  territory_corpus_1=$(record_ids RESEARCH.md 'Territory 1 design corpus IDs' DESIGN | tr '\n' ' ')
  territory_corpus_2=$(record_ids RESEARCH.md 'Territory 2 design corpus IDs' DESIGN | tr '\n' ' ')
  territory_corpus_3=$(record_ids RESEARCH.md 'Territory 3 design corpus IDs' DESIGN | tr '\n' ' ')
  test "$territory_corpus_1" != "$territory_corpus_2" && \
    test "$territory_corpus_1" != "$territory_corpus_3" && \
    test "$territory_corpus_2" != "$territory_corpus_3" || \
    fail "visual territories must not reuse identical design-corpus sets"
  check_visual_territories
fi

if test "$(status_at 7)" = complete; then
  require_critic_receipt "$(record_value REVIEW.md 'Assumption critic receipt ID')" \
    assumption_challenge "$(checkpoint_package_digest assumption_challenge)"
  case $(top_value assumption_review) in
    passed) ;;
    accepted_with_risk)
      check_risk_decision assumption REVIEW.md 'Assumption risk' assumption_risk_ref \
        'REVIEW.md#assumption-risk-decision' accepted
      ;;
    *) fail "step 7 requires an independent assumption review outcome" ;;
  esac
fi

if test "$(status_at 6)" = complete; then
  require_record_ids PRODUCT.md 'Critical flow IDs' FLOW 1
fi

if test "$(status_at 8)" = complete; then
  require_record_ids PRODUCT.md 'Required state IDs' STATE 5
fi

if test "$(status_at 10)" = complete; then
  check_wireframe_artifacts
fi

check_design_readiness() {
  check_wireframe_artifacts
  check_interface_system_artifact
  check_representative_product_screen
  check_structural_design_contract
  design_gate=$(top_value design_readiness_gate)
  design_authority=$(top_value design_readiness_decision_authority)
  design_actor=$(top_value design_readiness_decision_actor)
  case "$design_authority" in
    named_human)
      test "$design_gate" = approved || \
        fail "human-gated design readiness requires an approved decision"
      external_owner "$(top_value decision_owner)" "design readiness accountable"
      test "$design_actor" = "$(top_value decision_owner)" || \
        fail "human design-readiness actor must match decision_owner"
      test "$(top_value design_readiness_decision_ref)" = \
        'PRODUCT.md#11-design-readiness-decision' || \
        fail "human design readiness must use PRODUCT.md#11-design-readiness-decision"
      valid_ref "$(top_value design_readiness_decision_ref)" "design readiness decision"
      test "$(record_value PRODUCT.md 'Design readiness authority')" = named_human || \
        fail "PRODUCT.md design readiness authority must be named_human"
      test "$(record_value PRODUCT.md 'Design readiness actor')" = "$design_actor" || \
        fail "PRODUCT.md design readiness actor does not match run state"
      test "$(record_value PRODUCT.md 'Design readiness owner')" = "$(top_value decision_owner)" || \
        fail "PRODUCT.md design readiness owner must match decision_owner"
      dr_artifact_scope=$(record_value PRODUCT.md 'Design readiness artifact scope')
      dr_expected_artifacts=$(printf '%s\n' \
        "$(record_value PRODUCT.md 'Wide wireframe artifact')" \
        "$(record_value PRODUCT.md 'Wide wireframe render artifact')" \
        "$(record_value PRODUCT.md 'Narrow wireframe artifact')" \
        "$(record_value PRODUCT.md 'Narrow wireframe render artifact')" \
        "$(record_value PRODUCT.md 'Interface system artifact')" \
        "$(record_value PRODUCT.md 'Interface system specimen artifact')" \
        "$(record_value PRODUCT.md 'Interface system render artifact')" \
        "$(record_value PRODUCT.md 'Interface system narrow render artifact')" \
        "$(record_value PRODUCT.md 'Representative product screen artifact')" \
        "$(record_value PRODUCT.md 'Representative wide render artifact')" \
        "$(record_value PRODUCT.md 'Representative narrow render artifact')")
      require_exact_csv_set "$dr_artifact_scope" "$dr_expected_artifacts" \
        'human design readiness artifact scope'
      require_interface_sources PRODUCT.md 'Design readiness source scope'
      require_exact_id_set PRODUCT.md 'Design readiness source scope' PRODUCT.md \
        'Interface system research source IDs' SRC
      require_record_length PRODUCT.md 'Design readiness rationale' 40
      require_timestamp PRODUCT.md 'Design readiness timestamp'
      exact_marker PRODUCT.md \
        "<!-- kaari-decision:design_readiness authority:named_human status:approved by:$design_actor -->" \
        '<!-- kaari-decision:design_readiness ' 'human design readiness decision'
      test "$(top_value design_readiness_critic_review)" = not_applicable || \
        fail "human design readiness must mark critic review not_applicable"
      exact_marker REVIEW.md \
        '<!-- kaari-checkpoint:design_readiness_critique status:pending by:unresolved -->' \
        '<!-- kaari-checkpoint:design_readiness_critique ' 'human design readiness checkpoint'
      ;;
    independent_critic)
      test "$design_gate" = passed || fail "autonomous design readiness requires critic pass"
      test "$design_actor" = "$critic" || fail "autonomous design readiness actor must be the critic"
      test "$(top_value design_readiness_decision_ref)" = \
        'REVIEW.md#design-readiness-critique' || \
        fail "autonomous design readiness must use REVIEW.md#design-readiness-critique"
      valid_ref "$(top_value design_readiness_decision_ref)" "design readiness critique"
      test "$(top_value design_readiness_critic_review)" = passed || \
        fail "autonomous design readiness requires a passed critic review"
      exact_marker REVIEW.md \
        "<!-- kaari-checkpoint:design_readiness_critique status:complete by:$critic -->" \
        '<!-- kaari-checkpoint:design_readiness_critique ' 'design readiness critic checkpoint'
      verify_content REVIEW.md design_readiness_critique
      dr_wide=$(record_value PRODUCT.md 'Wide wireframe artifact')
      dr_narrow=$(record_value PRODUCT.md 'Narrow wireframe artifact')
      dr_reviewed_wireframes=$(record_value REVIEW.md 'Reviewed wireframe artifacts')
      dr_expected_wireframes=$(printf '%s\n' "$dr_wide" "$dr_narrow")
      require_exact_csv_set "$dr_reviewed_wireframes" "$dr_expected_wireframes" \
        'critic reviewed wireframe artifacts'
      dr_reviewed_wireframe_renders=$(record_value REVIEW.md 'Reviewed wireframe render artifacts')
      dr_expected_wireframe_renders=$(printf '%s\n' \
        "$(record_value PRODUCT.md 'Wide wireframe render artifact')" \
        "$(record_value PRODUCT.md 'Narrow wireframe render artifact')")
      require_exact_csv_set "$dr_reviewed_wireframe_renders" "$dr_expected_wireframe_renders" \
        'critic reviewed wireframe render artifacts'
      test "$(record_value REVIEW.md 'Reviewed interface system artifact')" = \
        "$(record_value PRODUCT.md 'Interface system artifact')" || \
        fail "critic review does not name the interface system artifact"
      test "$(record_value REVIEW.md 'Reviewed interface system specimen')" = \
        "$(record_value PRODUCT.md 'Interface system specimen artifact')" || \
        fail "critic review does not name the interface system specimen"
      test "$(record_value REVIEW.md 'Reviewed interface system render')" = \
        "$(record_value PRODUCT.md 'Interface system render artifact')" || \
        fail "critic review does not name the interface system rendered capture"
      test "$(record_value REVIEW.md 'Reviewed interface system narrow render')" = \
        "$(record_value PRODUCT.md 'Interface system narrow render artifact')" || \
        fail "critic review does not name the narrow interface-system capture"
      test "$(record_value REVIEW.md 'Reviewed representative screen artifact')" = \
        "$(record_value PRODUCT.md 'Representative product screen artifact')" || \
        fail "critic review does not name the representative product screen"
      dr_reviewed_rep_renders=$(record_value REVIEW.md 'Reviewed representative render artifacts')
      dr_expected_rep_renders=$(printf '%s\n' \
        "$(record_value PRODUCT.md 'Representative wide render artifact')" \
        "$(record_value PRODUCT.md 'Representative narrow render artifact')")
      require_exact_csv_set "$dr_reviewed_rep_renders" "$dr_expected_rep_renders" \
        'critic reviewed representative product renders'
      dr_ind_wide=$(record_value REVIEW.md 'Independent wide render artifact')
      dr_ind_narrow=$(record_value REVIEW.md 'Independent narrow render artifact')
      dr_ind_interface=$(record_value REVIEW.md 'Independent interface render artifact')
      dr_ind_interface_narrow=$(record_value REVIEW.md 'Independent interface narrow render artifact')
      dr_ind_rep_wide=$(record_value REVIEW.md 'Independent representative wide render artifact')
      dr_ind_rep_narrow=$(record_value REVIEW.md 'Independent representative narrow render artifact')
      valid_raster_artifact_path "$dr_ind_wide" "critic independent wide render"
      valid_raster_artifact_path "$dr_ind_narrow" "critic independent narrow render"
      valid_raster_artifact_path "$dr_ind_interface" "critic independent interface render"
      valid_raster_artifact_path "$dr_ind_interface_narrow" "critic independent narrow interface render"
      valid_raster_artifact_path "$dr_ind_rep_wide" "critic independent representative wide render"
      valid_raster_artifact_path "$dr_ind_rep_narrow" "critic independent representative narrow render"
      require_image_viewport "$dr_ind_wide" "$(record_value PRODUCT.md 'Wide wireframe viewport')" \
        "critic independent wide wireframe render"
      require_image_viewport "$dr_ind_narrow" "$(record_value PRODUCT.md 'Narrow wireframe viewport')" \
        "critic independent narrow wireframe render"
      require_image_viewport "$dr_ind_interface" "$(record_value PRODUCT.md 'Wide wireframe viewport')" \
        "critic independent wide interface render"
      require_image_viewport "$dr_ind_interface_narrow" "$(record_value PRODUCT.md 'Narrow wireframe viewport')" \
        "critic independent narrow interface render"
      require_image_viewport "$dr_ind_rep_wide" "$(record_value PRODUCT.md 'Wide wireframe viewport')" \
        "critic independent representative wide render"
      require_image_viewport "$dr_ind_rep_narrow" "$(record_value PRODUCT.md 'Narrow wireframe viewport')" \
        "critic independent representative narrow render"
      for dr_independent_path in "$dr_ind_wide" "$dr_ind_narrow" "$dr_ind_interface" \
        "$dr_ind_interface_narrow" "$dr_ind_rep_wide" "$dr_ind_rep_narrow"; do
        test "$dr_independent_path" != "$(record_value PRODUCT.md 'Wide wireframe render artifact')" && \
          test "$dr_independent_path" != "$(record_value PRODUCT.md 'Narrow wireframe render artifact')" && \
          test "$dr_independent_path" != "$(record_value PRODUCT.md 'Interface system render artifact')" && \
          test "$dr_independent_path" != "$(record_value PRODUCT.md 'Interface system narrow render artifact')" && \
          test "$dr_independent_path" != "$(record_value PRODUCT.md 'Representative wide render artifact')" && \
          test "$dr_independent_path" != "$(record_value PRODUCT.md 'Representative narrow render artifact')" || \
          fail "critic must create independent render evidence, not reuse a maker capture path"
      done
      require_render_binding_in REVIEW.md 'Independent wide render binding' "$dr_wide" \
        "$dr_ind_wide" "$(record_value PRODUCT.md 'Wide wireframe viewport')"
      require_render_binding_in REVIEW.md 'Independent narrow render binding' "$dr_narrow" \
        "$dr_ind_narrow" "$(record_value PRODUCT.md 'Narrow wireframe viewport')"
      require_render_binding_in REVIEW.md 'Independent interface render binding' \
        "$(record_value PRODUCT.md 'Interface system specimen artifact')" "$dr_ind_interface" \
        "$(record_value PRODUCT.md 'Wide wireframe viewport')"
      require_render_binding_in REVIEW.md 'Independent interface narrow render binding' \
        "$(record_value PRODUCT.md 'Interface system specimen artifact')" "$dr_ind_interface_narrow" \
        "$(record_value PRODUCT.md 'Narrow wireframe viewport')"
      require_render_binding_in REVIEW.md 'Independent representative wide render binding' \
        "$(record_value PRODUCT.md 'Representative product screen artifact')" "$dr_ind_rep_wide" \
        "$(record_value PRODUCT.md 'Wide wireframe viewport')"
      require_render_binding_in REVIEW.md 'Independent representative narrow render binding' \
        "$(record_value PRODUCT.md 'Representative product screen artifact')" "$dr_ind_rep_narrow" \
        "$(record_value PRODUCT.md 'Narrow wireframe viewport')"
      require_record_length REVIEW.md 'Independent render tool/command' 20
      record_value REVIEW.md 'Independent render tool/command' | grep -Ei '(browser|render|screenshot|capture)' >/dev/null || \
        fail "critic must record the independent browser/render command"
      require_record_length REVIEW.md 'Independent render comparison' 80
      dr_ind_comparison=$(record_value REVIEW.md 'Independent render comparison')
      for dr_ind_token in "$dr_ind_wide" "$dr_ind_narrow" "$dr_ind_interface" \
        "$dr_ind_interface_narrow" "$dr_ind_rep_wide" "$dr_ind_rep_narrow" \
        blank stale mismatch; do
        echo "$dr_ind_comparison" | grep -Fi "$dr_ind_token" >/dev/null || \
          fail "critic independent render comparison must address $dr_ind_token"
      done
      require_interface_sources REVIEW.md 'Research source coverage'
      require_exact_id_set REVIEW.md 'Research source coverage' PRODUCT.md \
        'Interface system research source IDs' SRC
      require_interface_observations_in REVIEW.md 'Research observation coverage' 3
      for dr_review_field in \
        'Generic relabel challenge' \
        'Wide/narrow structural comparison' \
        'Wireframe render inspection' \
        'Core-pattern coverage' \
        'Rendered specimen inspection' \
        'Representative screen inspection' \
        'Structural fingerprint audit' \
        'Honest copy and proof audit' \
        'Token lock and fake-chrome audit' \
        'Finding recheck evidence'; do
        require_record_length REVIEW.md "$dr_review_field" 40
      done
      dr_relabel=$(record_value REVIEW.md 'Generic relabel challenge')
      echo "$dr_relabel" | grep -Ei '(failed|rejected).*(generic|relabel)|(generic|relabel).*(failed|rejected)' >/dev/null || \
        fail "critic must record why a generic relabel fails"
      dr_compare=$(record_value REVIEW.md 'Wide/narrow structural comparison')
      if ! { echo "$dr_compare" | grep -Ei 'wide' >/dev/null && \
        echo "$dr_compare" | grep -Ei 'narrow' >/dev/null; }; then
        fail "critic must compare wide and narrow structure"
      fi
      dr_wireframe_render=$(record_value REVIEW.md 'Wireframe render inspection')
      for dr_render_token in "$dr_wide" "$dr_narrow" \
        "$(record_value PRODUCT.md 'Wide wireframe render artifact')" \
        "$(record_value PRODUCT.md 'Narrow wireframe render artifact')" \
        "$(record_value PRODUCT.md 'Wide wireframe viewport')" \
        "$(record_value PRODUCT.md 'Narrow wireframe viewport')"; do
        echo "$dr_wireframe_render" | grep -F "$dr_render_token" >/dev/null || \
          fail "critic wireframe render inspection must bind $dr_render_token"
      done
      echo "$dr_wireframe_render" | grep -Ei '(render|open|inspect)' >/dev/null || \
        fail "critic must record an observed render inspection of both wireframes"
      dr_patterns=$(record_value REVIEW.md 'Core-pattern coverage')
      for dr_term in form error disclosure trust CTA state; do
        echo "$dr_patterns" | grep -Ei "$dr_term" >/dev/null || \
          fail "critic core-pattern coverage must address $dr_term"
      done
      dr_specimen_review=$(record_value REVIEW.md 'Rendered specimen inspection')
      echo "$dr_specimen_review" | grep -F "$(record_value PRODUCT.md 'Interface system specimen artifact')" >/dev/null || \
        fail "critic rendered specimen inspection must bind the exact specimen path"
      for dr_specimen_capture in \
        "$(record_value PRODUCT.md 'Interface system render artifact')" \
        "$(record_value PRODUCT.md 'Interface system narrow render artifact')" \
        "$dr_ind_interface" "$dr_ind_interface_narrow"; do
        echo "$dr_specimen_review" | grep -F "$dr_specimen_capture" >/dev/null || \
          fail "critic rendered specimen inspection must bind $dr_specimen_capture"
      done
      echo "$dr_specimen_review" | grep -Ei '(render|viewport|focus)' >/dev/null || \
        fail "critic rendered specimen inspection must describe an observed rendering check"
      dr_rep_review=$(record_value REVIEW.md 'Representative screen inspection')
      for dr_rep_token in \
        "$(record_value PRODUCT.md 'Representative product screen artifact')" \
        "$(record_value PRODUCT.md 'Representative wide render artifact')" \
        "$(record_value PRODUCT.md 'Representative narrow render artifact')" \
        "$dr_ind_rep_wide" "$dr_ind_rep_narrow"; do
        echo "$dr_rep_review" | grep -F "$dr_rep_token" >/dev/null || \
          fail "critic representative screen inspection must bind $dr_rep_token"
      done
      dr_structural=$(record_value REVIEW.md 'Structural fingerprint audit')
      for dr_structural_term in structure fingerprint hero card CTA footer responsive \
        'single-brand|imitation' finding location correction acceptance; do
        echo "$dr_structural" | grep -Ei "$dr_structural_term" >/dev/null || \
          fail "critic structural fingerprint audit must address $dr_structural_term"
      done
      dr_copy=$(record_value REVIEW.md 'Honest copy and proof audit')
      for dr_copy_term in metric logo testimonial proof fabricated location correction acceptance; do
        echo "$dr_copy" | grep -Ei "$dr_copy_term" >/dev/null || \
          fail "critic honest-copy audit must address $dr_copy_term"
      done
      dr_token=$(record_value REVIEW.md 'Token lock and fake-chrome audit')
      for dr_token_term in token palette typography spacing component 'fake chrome|browser|device' \
        'fixture|debug|QA' location correction acceptance; do
        echo "$dr_token" | grep -Ei "$dr_token_term" >/dev/null || \
          fail "critic token/fake-chrome audit must address $dr_token_term"
      done
      dr_first_digest=$(record_value REVIEW.md 'First-pass design package SHA-256')
      dr_final_digest=$(record_value REVIEW.md 'Final design package SHA-256')
      echo "$dr_first_digest" | grep -E '^[a-fA-F0-9]{64}$' >/dev/null || \
        fail "autonomous design review requires the first-pass package SHA-256"
      echo "$dr_final_digest" | grep -E '^[a-fA-F0-9]{64}$' >/dev/null || \
        fail "autonomous design review requires the final package SHA-256"
      dr_archived_digest=$(first_pass_package_digest)
      test "$dr_first_digest" = "$dr_archived_digest" || \
        fail "first-pass design package digest does not match the archived manifest"
      test "$dr_first_digest" != "$dr_final_digest" || \
        fail "autonomous design review requires a real package revision"
      test "$dr_final_digest" = "$(design_review_package_digest "$(design_package_digest)")" || \
        fail "final design package digest does not match the reviewed artifacts"
      test "$(record_value REVIEW.md 'First-pass outcome')" = changes_required || \
        fail "autonomous design readiness requires a first-pass changes_required outcome"
      require_record_ids REVIEW.md 'First-pass finding IDs' FND 1
      require_exact_id_set REVIEW.md 'Resolved revision finding IDs' REVIEW.md \
        'First-pass finding IDs' FND
      require_record_length REVIEW.md 'Revision evidence' 60
      dr_revision=$(record_value REVIEW.md 'Revision evidence')
      for dr_revision_id in $(record_ids REVIEW.md 'First-pass finding IDs' FND); do
        echo "$dr_revision" | grep -F "$dr_revision_id" >/dev/null || \
          fail "revision evidence must close $dr_revision_id"
      done
      dr_first_receipt_id=$(record_value REVIEW.md 'First-pass critic receipt ID')
      dr_recheck_receipt_id=$(record_value REVIEW.md 'Recheck critic receipt ID')
      require_critic_receipt "$dr_first_receipt_id" \
        design_readiness_first_pass "$dr_first_digest" changes_required
      require_critic_receipt "$dr_recheck_receipt_id" \
        design_readiness_recheck "$dr_final_digest" passed
      dr_first_result=$(awk -v anchor="<!-- kaari-anchor:critic-result-$dr_first_receipt_id -->" '
        $0 == anchor { found=1; next }
        found && NF { print; exit }
      ' "$ROOT/REVIEW.md")
      dr_first_result_findings=$(printf '%s\n' "$dr_first_result" | critic_result_value findings)
      dr_expected_first_findings=$(record_ids REVIEW.md 'First-pass finding IDs' FND)
      dr_actual_first_findings=$(printf '%s\n' "$dr_first_result_findings" | \
        grep -Eo 'FND-[A-Za-z0-9-]+' | sort -u || true)
      test "$dr_actual_first_findings" = "$dr_expected_first_findings" || \
        fail "first-pass changes_required result must bind the exact recorded finding set"
      require_timestamp_order "$(critic_receipt_field "$dr_first_receipt_id" 9)" \
        "$(critic_receipt_field "$dr_recheck_receipt_id" 8)" strict \
        'autonomous maker revision interval'
      for dr_score in \
        'Hierarchy quality score' \
        'Composition and rhythm quality score' \
        'Typography quality score' \
        'Distinctiveness quality score' \
        'Emotional and product fit quality score' \
        'Content voice quality score' \
        'Imagery or data-visualization fitness score' \
        'Responsive craft quality score'; do
        require_quality_score REVIEW.md "$dr_score"
      done
      dr_findings=$(record_value REVIEW.md 'Critical and major finding IDs')
      test "$dr_findings" = none || \
        fail "critic review must be rerun until open critical/major findings are none"
      test "$(record_value REVIEW.md 'Review outcome')" = passed || \
        fail "critic design-readiness outcome must be passed"
      require_timestamp REVIEW.md 'Review timestamp'
      require_timestamp_order "$(critic_receipt_field "$dr_recheck_receipt_id" 9)" \
        "$(record_value REVIEW.md 'Review timestamp')" nondecreasing \
        'autonomous design review completion'
      check_autonomy_authorization
      exact_marker PRODUCT.md \
        '<!-- kaari-decision:design_readiness authority:pending status:pending by:unresolved -->' \
        '<!-- kaari-decision:design_readiness ' 'autonomous design readiness decision placeholder'
      ;;
    *) fail "step 11 has invalid design_readiness_decision_authority: $design_authority" ;;
  esac
  case "$(mode_at_step 11):$design_authority" in
    human_gated:named_human|autonomous:independent_critic) ;;
    *) fail "design readiness authority does not match the mode timeline at step 11" ;;
  esac
}

if test "$(status_at 11)" = complete; then
  check_design_readiness
fi

if test "$(status_at 14)" = complete; then
  require_critic_receipt "$(record_value REVIEW.md 'Accessibility critic receipt ID')" \
    accessibility "$(checkpoint_package_digest accessibility)"
  case $(top_value accessibility_review) in
    passed) ;;
    accepted_with_risk)
      check_risk_decision accessibility REVIEW.md 'Accessibility risk' accessibility_risk_ref \
        'REVIEW.md#accessibility-risk-decision' accepted
      ;;
    *) fail "step 14 requires an independent accessibility review outcome" ;;
  esac
  check_design_readiness
fi

if test "$(status_at 13)" = complete; then
  require_record_ids PRODUCT.md 'Generated state IDs' STATE 5
  required_states=$(record_ids PRODUCT.md 'Required state IDs' STATE)
  generated_states=$(record_ids PRODUCT.md 'Generated state IDs' STATE)
  for state_id in $required_states; do
    echo "$generated_states" | grep -Fqx "$state_id" || \
      fail "step 13 does not generate required state $state_id"
  done
fi

check_technical_decision() {
  test "$(status_at 11)" = complete || fail "implementation requires completed design readiness"
  check_design_readiness
  technical_gate=$(top_value technical_gate)
  technical_authority=$(top_value technical_decision_authority)
  technical_actor=$(top_value technical_decision_actor)
  external_owner "$(top_value technical_owner)" "step 16 accountable"
  case "$technical_authority" in
    named_human)
      case "$technical_gate" in
        approved|existing_stack_confirmed) ;;
        *) fail "step 16 named_human authority requires an approved technical decision" ;;
      esac
      test "$technical_actor" = "$(top_value technical_owner)" || \
        fail "step 16 human decision actor must match technical_owner"
      ;;
    delegated_autonomy)
      case "$technical_gate" in
        selected_for_run|existing_stack_selected_for_run) ;;
        *) fail "step 16 delegated autonomy requires a selected_for_run technical outcome" ;;
      esac
      test "$technical_actor" = "$maker" || fail "step 16 autonomous decision actor must be the maker"
      check_autonomy_authorization
      if test "$(top_value production_intent)" != non_production; then
        test "$execution_mode" = human_gated || \
          fail "autonomous implementation is limited to non-production work"
        check_ratification
      fi
      ;;
    *) fail "step 16 has invalid technical_decision_authority: $technical_authority" ;;
  esac
  case "$(mode_at_step 16):$technical_authority" in
    human_gated:named_human|autonomous:delegated_autonomy) ;;
    *) fail "step 16 decision authority does not match the mode timeline at step 16" ;;
  esac
  test "$(top_value technical_decision_ref)" = 'PRODUCT.md#16a-technical-environment-decision' || \
    fail "step 16 decision must use PRODUCT.md#16a-technical-environment-decision"
  valid_ref "$(top_value technical_decision_ref)" "step 16 decision"
  test "$(record_value PRODUCT.md 'Technical gate owner')" = "$(top_value technical_owner)" || \
    fail "PRODUCT.md technical gate owner must match technical_owner"
  test "$(record_value PRODUCT.md 'Technical gate authority')" = "$technical_authority" || \
    fail "PRODUCT.md technical authority must match technical_decision_authority"
  test "$(record_value PRODUCT.md 'Technical gate actor')" = "$technical_actor" || \
    fail "PRODUCT.md technical actor must match technical_decision_actor"
  require_record_length PRODUCT.md 'Technical gate scope' 8
  require_record_length PRODUCT.md 'Technical gate rationale' 20
  require_timestamp PRODUCT.md 'Technical gate timestamp'
  exact_marker PRODUCT.md \
    "<!-- kaari-decision:technical authority:$technical_authority status:$technical_gate by:$technical_actor -->" \
    '<!-- kaari-decision:technical ' 'step 16 technical decision'
}

require_state_coverage() {
  rsc_file=$1
  rsc_label=$2
  rsc_actual=$(record_ids "$rsc_file" "$rsc_label" STATE)
  rsc_required=$(record_ids PRODUCT.md 'Required state IDs' STATE)
  for rsc_state in $rsc_required; do
    printf '%s\n' "$rsc_actual" | grep -Fqx "$rsc_state" || \
      fail "$rsc_file $rsc_label does not cover required $rsc_state"
  done
}

check_implementation_verification() {
  civ_impl=$(top_value implementation_path)
  civ_entry=$(record_value PRODUCT.md 'Implementation entry artifact')
  case "$civ_entry" in
    "$civ_impl"/*) ;;
    *) fail "implementation entry artifact must live under $civ_impl" ;;
  esac
  case "$civ_entry" in
    ''|/*|../*|*/../*|*/..|*'//'*) fail "implementation entry artifact path is unsafe" ;;
  esac
  test ! -L "$ROOT/$civ_entry" && test -s "$ROOT/$civ_entry" || \
    fail "implementation entry artifact is missing, empty, or symlinked: $civ_entry"
  civ_bytes=$(wc -c <"$ROOT/$civ_entry" | tr -d ' ')
  test "$civ_bytes" -ge 200 || fail "implementation entry artifact is too small to be a working slice"
  case "$civ_entry" in
    *.html|*.htm)
      reject_nonrendering_surface "$civ_entry" "implementation entry"
      civ_visible=$(strip_markup_comments "$ROOT/$civ_entry")
      for civ_pattern in '<main([[:space:]>])' '<(button|a)([[:space:]>])' '<(input|select|textarea)([[:space:]>])'; do
        printf '%s\n' "$civ_visible" | grep -Ei "$civ_pattern" >/dev/null || \
          fail "HTML implementation entry lacks working structure: $civ_pattern"
      done
      civ_elements=$(printf '%s\n' "$civ_visible" | grep -Eo '<(main|header|nav|section|article|form|label|input|select|textarea|button|a|h[1-6]|p)([[:space:]>])' | wc -l | tr -d ' ' || true)
      test "$civ_elements" -ge 10 || \
        fail "HTML implementation entry needs at least ten visible semantic or interactive elements"
      reject_internal_ui_scaffolding "$civ_entry" "implementation entry"
      ;;
    *.js|*.jsx|*.ts|*.tsx|*.vue|*.svelte)
      civ_code_lines=$(awk '
        /^[[:space:]]*$/ || /^[[:space:]]*\/\// || /^[[:space:]]*\/\*/ || /^[[:space:]]*\*/ { next }
        { n++ }
        END { print n+0 }
      ' "$ROOT/$civ_entry")
      test "$civ_code_lines" -ge 10 || \
        fail "implementation entry needs at least ten non-comment source lines"
      ;;
    *) fail "implementation entry artifact must be an inspectable HTML or UI source entry" ;;
  esac
  require_record_length PRODUCT.md 'Verification commands and results' 40
  record_value PRODUCT.md 'Verification commands and results' | grep -Ei '(pass|exit 0|succeed)' >/dev/null || \
    fail "implementation verification must record successful command results"
  require_state_coverage PRODUCT.md 'Verified behavior and state IDs'
  require_record_length PRODUCT.md 'Responsive verification evidence' 40
  civ_responsive=$(record_value PRODUCT.md 'Responsive verification evidence')
  if ! { echo "$civ_responsive" | grep -Ei 'wide' >/dev/null && \
    echo "$civ_responsive" | grep -Ei 'narrow' >/dev/null; }; then
    fail "implementation verification must cover wide and narrow behavior"
  fi
  require_record_length PRODUCT.md 'Accessibility verification evidence' 40
  civ_a11y=$(record_value PRODUCT.md 'Accessibility verification evidence')
  for civ_term in keyboard focus contrast; do
    echo "$civ_a11y" | grep -Ei "$civ_term" >/dev/null || \
      fail "implementation accessibility evidence must address $civ_term"
  done
  require_record_length PRODUCT.md 'Design fidelity verification evidence' 140
  civ_fidelity=$(record_value PRODUCT.md 'Design fidelity verification evidence')
  for civ_term in structure typography spacing density component 'section rhythm' token \
    responsive 'approved|step-11|capture' 'match|drift'; do
    echo "$civ_fidelity" | grep -Ei "$civ_term" >/dev/null || \
      fail "implementation design-fidelity evidence must address $civ_term"
  done
  test "$(record_value PRODUCT.md 'Build and static-analysis result')" = passed || \
    fail "build and static-analysis result must be passed"
  test "$(record_value PRODUCT.md 'Open implementation findings')" = none || \
    fail "critical implementation findings must be resolved before step 16 completes"
}

check_independent_evaluation() {
  cie_entry=$(record_value REVIEW.md 'Running product artifact')
  test "$cie_entry" = "$(record_value PRODUCT.md 'Implementation entry artifact')" || \
    fail "independent evaluation must bind the exact implementation entry artifact"
  test -s "$ROOT/$cie_entry" || fail "evaluated running product artifact is missing"
  require_record_length REVIEW.md 'Evaluation commands and results' 40
  record_value REVIEW.md 'Evaluation commands and results' | grep -Ei '(pass|exit 0|succeed)' >/dev/null || \
    fail "independent evaluation must record rerunnable successful results"
  require_state_coverage REVIEW.md 'Evaluated behavior and state IDs'
  cie_viewports=$(record_value REVIEW.md 'Evaluated viewports')
  cie_required_widths=$(printf '%s\n' 320 390 768 1440)
  require_exact_csv_set "$cie_viewports" "$cie_required_widths" \
    'independent browser-evaluation viewport widths'
  cie_captures=$(record_value REVIEW.md 'Full-page browser capture artifacts')
  cie_capture_count=$(csv_values "$cie_captures" | awk 'NF { n++ } END { print n+0 }')
  cie_capture_unique=$(csv_values "$cie_captures" | sort -u | awk 'NF { n++ } END { print n+0 }')
  test "$cie_capture_count" -eq 4 && test "$cie_capture_unique" -eq 4 || \
    fail "independent evaluation requires four unique full-page browser captures"
  cie_capture_digests=''
  csv_values "$cie_captures" | while IFS= read -r cie_capture; do
    valid_raster_artifact_path "$cie_capture" "independent full-page browser capture"
  done
  for cie_width in 320 390 768 1440; do
    cie_width_capture=$(csv_values "$cie_captures" | grep -E "(^|[^0-9])${cie_width}([^0-9]|$)" | head -n 1)
    named "$cie_width_capture" || \
      fail "full-page browser captures must visibly map a path to width $cie_width"
    test "$(image_width "$cie_width_capture")" -eq "$cie_width" || \
      fail "full-page browser capture decoded width must equal $cie_width"
    test "$(image_height "$cie_width_capture")" -ge 200 || \
      fail "full-page browser capture at $cie_width is too short to be reviewable"
  done
  for cie_capture in $(csv_values "$cie_captures"); do
    cie_capture_digests="$cie_capture_digests $(image_pixel_digest "$cie_capture")"
  done
  test "$(printf '%s\n' "$cie_capture_digests" | tr ' ' '\n' | sort -u | awk 'NF { n++ } END { print n+0 }')" -eq 4 || \
    fail "viewport captures must show distinct rendered output"
  require_record_length REVIEW.md 'DOM overflow and overlap evidence' 100
  cie_dom=$(record_value REVIEW.md 'DOM overflow and overlap evidence')
  for cie_term in 320 390 768 1440 scrollWidth clientWidth overlap clipping reflow; do
    echo "$cie_dom" | grep -Fi "$cie_term" >/dev/null || \
      fail "DOM evaluation evidence must address $cie_term"
  done
  require_record_length REVIEW.md 'Critical browser outcome evidence' 80
  require_exact_id_set REVIEW.md 'Critical browser outcome evidence' PRODUCT.md \
    'Critical flow IDs' FLOW
  echo "$(record_value REVIEW.md 'Critical browser outcome evidence')" | grep -Ei '(browser|click|type|submit|navigate).*(pass|succeed|complete)' >/dev/null || \
    fail "critical outcomes must be performed through browser behavior"
  require_record_length REVIEW.md 'Structural quality and design-drift recheck' 180
  cie_structural=$(record_value REVIEW.md 'Structural quality and design-drift recheck')
  for cie_term in fingerprint hierarchy typography spacing density component 'section rhythm' \
    responsive 'generic|template' proof token 'fake chrome|fixture|debug' location acceptance; do
    echo "$cie_structural" | grep -Ei "$cie_term" >/dev/null || \
      fail "running-product structural quality recheck must address $cie_term"
  done
  for cie_score in \
    'Evaluation hierarchy score' \
    'Evaluation composition and rhythm score' \
    'Evaluation typography score' \
    'Evaluation distinctiveness score' \
    'Evaluation emotional and product fit score' \
    'Evaluation content voice score' \
    'Evaluation imagery or data-visualization fitness score' \
    'Evaluation responsive craft score'; do
    require_quality_score REVIEW.md "$cie_score"
  done
  test "$(record_value REVIEW.md 'Responsive evaluation result')" = passed || \
    fail "responsive evaluation result must be passed"
  test "$(record_value REVIEW.md 'Accessibility evaluation result')" = passed || \
    fail "accessibility evaluation result must be passed"
  test "$(record_value REVIEW.md 'Evaluation finding IDs')" = none || \
    fail "independent evaluation must resolve critical/major findings before passing"
  require_record_length REVIEW.md 'Evaluation recheck evidence' 40
}

if test "$(status_at 16)" = complete; then
  check_technical_decision
  test "$(top_value implementation_verification)" = passed || \
    fail "step 16 requires passed implementation verification, not environment approval alone"
  test "$(top_value implementation_verification_ref)" = 'PRODUCT.md#16b-implementation-and-verification' || \
    fail "implementation verification must use PRODUCT.md#16b-implementation-and-verification"
  valid_ref "$(top_value implementation_verification_ref)" "implementation verification"
  verify_content PRODUCT.md implementation_verification
  check_implementation_verification
fi

if test "$(status_at 18)" = complete; then
  require_critic_receipt "$(record_value REVIEW.md 'Evaluation critic receipt ID')" \
    review_and_evaluation "$(checkpoint_package_digest review_and_evaluation)"
  case $(top_value independent_evaluation) in
    passed) ;;
    accepted_with_risk)
      check_risk_decision evaluation REVIEW.md 'Evaluation risk' evaluation_risk_ref \
        'REVIEW.md#evaluation-risk-decision' accepted
      ;;
    *) fail "step 18 requires an independent evaluation outcome" ;;
  esac
  check_independent_evaluation
fi

if test "$(status_at 19)" = complete; then
  release_critic_receipt_id=$(record_value REVIEW.md 'Release critic receipt ID')
  require_critic_receipt "$release_critic_receipt_id" \
    release_decision "$(checkpoint_package_digest release_decision)"
  release_gate=$(top_value release_gate)
  release_authority=$(top_value release_decision_authority)
  release_actor=$(top_value release_decision_actor)
  external_owner "$(top_value release_owner)" "step 19 accountable"
  case "$release_authority" in
    named_human)
      case "$release_gate" in
        ready|partial_rollout|hold) ;;
        *) fail "step 19 named_human authority requires ready, partial_rollout, or hold" ;;
      esac
      test "$release_actor" = "$(top_value release_owner)" || \
        fail "step 19 human decision actor must match release_owner"
      if test "$release_gate" != hold && { \
        test "$(mode_at_step 5)" = autonomous || \
        test "$(mode_at_step 11)" = autonomous || \
        test "$(mode_at_step 16)" = autonomous; \
      }; then
        check_ratification
      fi
      ;;
    autonomy_policy)
      test "$release_gate" = non_production_only || \
        fail "autonomous step 19 must terminate as non_production_only"
      test "$release_actor" = "$critic" || \
        fail "autonomous step 19 policy outcome must be recorded by the critic"
      check_autonomy_authorization
      test "$(top_value production_intent)" = non_production || \
        fail "autonomous release decision cannot authorize production"
      ;;
    *) fail "step 19 has invalid release_decision_authority: $release_authority" ;;
  esac
  case "$(mode_at_step 19):$release_authority" in
    human_gated:named_human|autonomous:autonomy_policy) ;;
    *) fail "step 19 decision authority does not match the mode timeline at step 19" ;;
  esac
  test "$(top_value release_decision_ref)" = 'REVIEW.md#19-release-decision' || \
    fail "step 19 decision must use REVIEW.md#19-release-decision"
  valid_ref "$(top_value release_decision_ref)" "step 19 decision"
  test "$(record_value REVIEW.md 'Release gate owner')" = "$(top_value release_owner)" || \
    fail "REVIEW.md release gate owner must match release_owner"
  test "$(record_value REVIEW.md 'Release gate authority')" = "$release_authority" || \
    fail "REVIEW.md release authority must match release_decision_authority"
  test "$(record_value REVIEW.md 'Release gate actor')" = "$release_actor" || \
    fail "REVIEW.md release actor must match release_decision_actor"
  require_record_length REVIEW.md 'Release gate scope' 8
  require_record_length REVIEW.md 'Release gate rationale' 20
  require_timestamp REVIEW.md 'Release gate timestamp'
  require_timestamp_order "$(critic_receipt_field "$release_critic_receipt_id" 9)" \
    "$(record_value REVIEW.md 'Release gate timestamp')" nondecreasing \
    'release decision sequencing'
  exact_marker REVIEW.md \
    "<!-- kaari-decision:release authority:$release_authority status:$release_gate by:$release_actor -->" \
    '<!-- kaari-decision:release ' 'step 19 release decision'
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
  ''|unknown|unresolved|/*|../*|*/../*|*/..|*'/./'*|*'//'*) fail "implementation_path is missing or unsafe" ;;
esac
echo "$implementation_path" | grep -E '^[A-Za-z0-9._/-]+$' >/dev/null || \
  fail "implementation_path contains unsupported characters"

case "$mode" in
  isolated)
    echo "$implementation_path" | grep -E '^[A-Za-z0-9][A-Za-z0-9._-]*$' >/dev/null || \
      fail "isolated implementation_path must be one safe dedicated top-level directory name"
    case "$implementation_path" in
      .|*/*|.git|design|research|references|inputs|verification|KAARI-RUN.yaml|PRODUCT.md|RESEARCH.md|SOURCES.yaml|REVIEW.md|README.md|.gitignore) \
        fail "isolated work roots require a dedicated non-reserved implementation directory" ;;
    esac
    while IFS= read -r iso_entry; do
      iso_base=$(basename "$iso_entry")
      case "$iso_base" in
        KAARI-RUN.yaml|PRODUCT.md|RESEARCH.md|SOURCES.yaml|REVIEW.md|README.md|.gitignore|.git|inputs|research|design|references|"$implementation_path") ;;
        *) fail "isolated work root contains an unregistered top-level path: $iso_base" ;;
      esac
    done <<EOF
$(find "$ROOT" -mindepth 1 -maxdepth 1 -print)
EOF
    test ! -L "$ROOT/$implementation_path" || \
      fail "implementation directory cannot be a symbolic link"
    if test -e "$ROOT/$implementation_path"; then
      test -d "$ROOT/$implementation_path" || fail "implementation_path must be a directory"
      test -z "$(find "$ROOT/$implementation_path" -type l -print -quit)" || \
        fail "implementation directory cannot contain symbolic links"
    fi
    implementation_has_any_files=false
    implementation_has_product_files=false
    if test -d "$ROOT/$implementation_path" && \
      test -n "$(find "$ROOT/$implementation_path" -type f -size +0c -print -quit)"; then
      implementation_has_any_files=true
    fi
    if test -d "$ROOT/$implementation_path" && \
      test -n "$(find "$ROOT/$implementation_path" -type f ! -name '.*' -size +0c -print -quit)"; then
      implementation_has_product_files=true
    fi
    if test "$implementation_has_any_files" = true; then
      test "$current_step" -ge 16 || fail "implementation files exist before step 16"
      check_technical_decision
    fi
    if test "$(status_at 16)" = complete; then
      test "$implementation_has_product_files" = true || \
        fail "step 16 cannot complete without a non-hidden product file under $implementation_path"
    fi
    ;;
  existing_repository)
    if test "$(status_at 2)" = complete; then
      named "$(top_value repository_baseline)" || fail "existing_repository mode requires repository_baseline by step 2"
      test "$(top_value repository_baseline_ref)" = 'PRODUCT.md#repository-baseline' || \
        fail "repository baseline must use PRODUCT.md#repository-baseline"
      valid_ref "$(top_value repository_baseline_ref)" "repository baseline"
      require_record_length PRODUCT.md 'Repository baseline' 20
      test "$(record_value PRODUCT.md 'Repository baseline')" = "$(top_value repository_baseline)" || \
        fail "PRODUCT.md repository baseline must exactly match KAARI-RUN.yaml"
      require_record_length PRODUCT.md 'Pre-gate implementation guard' 20
      require_record_length PRODUCT.md 'Pre-gate guard evidence' 20
      er_git_root=$(git -C "$ROOT" rev-parse --show-toplevel 2>/dev/null) || \
        fail "existing_repository mode requires an inspectable Git repository"
      er_root=$(CDPATH='' cd "$ROOT" && pwd -P)
      er_git_root=$(CDPATH='' cd "$er_git_root" && pwd -P)
      test "$er_root" = "$er_git_root" || \
        fail "existing_repository run root must be the Git repository root"
      git -C "$ROOT" rev-parse --verify "$(top_value repository_baseline)^{commit}" >/dev/null 2>&1 || \
        fail "repository_baseline must resolve to a Git commit"
      record_value PRODUCT.md 'Pre-gate guard evidence' | \
        grep -F "$(top_value repository_baseline)" >/dev/null || \
        fail "pre-gate guard evidence must bind the exact repository baseline"
      if test "$(status_at 16)" != complete; then
        er_early_paths=$({
          git -C "$ROOT" diff --name-only "$(top_value repository_baseline)" -- .
          git -C "$ROOT" ls-files --others --exclude-standard -- .
        } | awk '
          !/^(KAARI-RUN\.yaml|PRODUCT\.md|RESEARCH\.md|SOURCES\.yaml|REVIEW\.md|README\.md|design\/|research\/|references\/|inputs\/)/ { print }
        ' | sort -u)
        test -z "$er_early_paths" || \
          fail "implementation-scoped files changed before the step 16 technical gate: $er_early_paths"
      fi
    fi
    if test "$(status_at 16)" = complete; then
      test "$(top_value implementation_diff_ref)" = 'PRODUCT.md#implementation-diff' || \
        fail "implementation diff must use PRODUCT.md#implementation-diff"
      valid_ref "$(top_value implementation_diff_ref)" "implementation diff"
      require_record_length PRODUCT.md 'Implementation diff base' 4
      test "$(record_value PRODUCT.md 'Implementation diff base')" = "$(top_value repository_baseline)" || \
        fail "implementation diff base must exactly match the approved repository baseline"
      require_record_length PRODUCT.md 'Implementation changed paths' 4
      require_record_length PRODUCT.md 'Implementation diff evidence' 8
      er_baseline=$(top_value repository_baseline)
      er_actual_paths=$({
        git -C "$ROOT" diff --name-only "$er_baseline" -- .
        git -C "$ROOT" ls-files --others --exclude-standard -- .
      } | awk '
        !/^(KAARI-RUN\.yaml|PRODUCT\.md|RESEARCH\.md|SOURCES\.yaml|REVIEW\.md|README\.md|design\/|research\/|references\/|inputs\/)/ { print }
      ' | sort -u)
      test -n "$er_actual_paths" || fail "step 16 requires an actual implementation diff from the approved baseline"
      er_recorded_paths=$(csv_values "$(record_value PRODUCT.md 'Implementation changed paths')" | sort -u)
      test "$er_recorded_paths" = "$er_actual_paths" || \
        fail "Implementation changed paths must exactly match the Git diff from repository_baseline"
      record_value PRODUCT.md 'Implementation diff evidence' | grep -F "$er_baseline" >/dev/null || \
        fail "implementation diff evidence must bind the exact repository baseline"
    fi
    ;;
  *) fail "work_root_mode must be isolated or existing_repository" ;;
esac

echo "kaari flow valid: $completed/19 complete; current step $current_step"
