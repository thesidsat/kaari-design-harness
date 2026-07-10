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
  work_root_mode implementation_path maker_identity critic_identity decision_owner \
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
test "$flow_version" = 3.0.0 || fail "canonical flow version must be 3.0.0"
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
    *.png|*.jpg|*.jpeg|*.webp) ;;
    *) fail "$vrap_label must be a PNG, JPEG, or WebP rendered capture" ;;
  esac
  vrap_magic=$(od -An -tx1 -N12 "$ROOT/$vrap_artifact" | tr -d ' \n')
  case "$vrap_artifact:$vrap_magic" in
    *.png:89504e470d0a1a0a*) ;;
    *.jpg:ffd8ff*|*.jpeg:ffd8ff*) ;;
    *.webp:52494646????????57454250*) ;;
    *) fail "$vrap_label does not contain valid raster image magic" ;;
  esac
  if command -v file >/dev/null 2>&1; then
    file -b "$ROOT/$vrap_artifact" | grep -Ei '(PNG|JPEG|Web/P) image' >/dev/null || \
      fail "$vrap_label is not a decodable raster image"
  fi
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

require_render_binding_in() {
  rrb_file=$1
  rrb_label=$2
  rrb_source=$3
  rrb_render=$4
  rrb_viewports=$5
  rrb_value=$(record_value "$rrb_file" "$rrb_label")
  require_record_length "$rrb_file" "$rrb_label" 80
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
  valid_raster_artifact_path "$cis_render" "interface system rendered capture"
  test "$cis_render" != "$(record_value PRODUCT.md 'Wide wireframe render artifact')" && \
    test "$cis_render" != "$(record_value PRODUCT.md 'Narrow wireframe render artifact')" || \
    fail "interface system requires a distinct rendered capture path"
  if cmp -s "$ROOT/$cis_render" "$ROOT/$(record_value PRODUCT.md 'Wide wireframe render artifact')" || \
    cmp -s "$ROOT/$cis_render" "$ROOT/$(record_value PRODUCT.md 'Narrow wireframe render artifact')"; then
    fail "interface system rendered capture must differ from both wireframe captures"
  fi
  cis_render_viewports="$(record_value PRODUCT.md 'Wide wireframe viewport'),$(record_value PRODUCT.md 'Narrow wireframe viewport')"
  require_render_binding 'Interface system render binding' "$cis_specimen" "$cis_render" "$cis_render_viewports"
  cis_visible_html=$(strip_markup_comments "$ROOT/$cis_specimen")
  printf '%s\n' "$cis_visible_html" | grep -Eiq 'display[[:space:]]*:[[:space:]]*none|visibility[[:space:]]*:[[:space:]]*hidden|content-visibility[[:space:]]*:[[:space:]]*hidden|opacity[[:space:]]*:[[:space:]]*0([.;}[:space:]])|aria-hidden[[:space:]]*=[[:space:]]*"true"|<[A-Za-z0-9]+[^>]*[[:space:]]hidden([[:space:]>])' && \
    fail "interface system specimen cannot hide its required rendered evidence"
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
  check_research_execution
  for territory in 1 2 3; do
    exact_marker RESEARCH.md "<!-- kaari-territory:$territory status:complete -->" \
      "<!-- kaari-territory:$territory " "visual territory $territory"
    require_territory_sources "Territory $territory source IDs"
  done
  territory_1=$(record_ids RESEARCH.md 'Territory 1 source IDs' SRC | tr '\n' ' ')
  territory_2=$(record_ids RESEARCH.md 'Territory 2 source IDs' SRC | tr '\n' ' ')
  territory_3=$(record_ids RESEARCH.md 'Territory 3 source IDs' SRC | tr '\n' ' ')
  test "$territory_1" != "$territory_2" && test "$territory_1" != "$territory_3" && \
    test "$territory_2" != "$territory_3" || \
    fail "visual territories must not reuse identical source sets"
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
        "$(record_value PRODUCT.md 'Interface system render artifact')")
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
      dr_ind_wide=$(record_value REVIEW.md 'Independent wide render artifact')
      dr_ind_narrow=$(record_value REVIEW.md 'Independent narrow render artifact')
      dr_ind_interface=$(record_value REVIEW.md 'Independent interface render artifact')
      valid_raster_artifact_path "$dr_ind_wide" "critic independent wide render"
      valid_raster_artifact_path "$dr_ind_narrow" "critic independent narrow render"
      valid_raster_artifact_path "$dr_ind_interface" "critic independent interface render"
      for dr_independent_path in "$dr_ind_wide" "$dr_ind_narrow" "$dr_ind_interface"; do
        test "$dr_independent_path" != "$(record_value PRODUCT.md 'Wide wireframe render artifact')" && \
          test "$dr_independent_path" != "$(record_value PRODUCT.md 'Narrow wireframe render artifact')" && \
          test "$dr_independent_path" != "$(record_value PRODUCT.md 'Interface system render artifact')" || \
          fail "critic must create independent render evidence, not reuse a maker capture path"
      done
      require_render_binding_in REVIEW.md 'Independent wide render binding' "$dr_wide" \
        "$dr_ind_wide" "$(record_value PRODUCT.md 'Wide wireframe viewport')"
      require_render_binding_in REVIEW.md 'Independent narrow render binding' "$dr_narrow" \
        "$dr_ind_narrow" "$(record_value PRODUCT.md 'Narrow wireframe viewport')"
      require_render_binding_in REVIEW.md 'Independent interface render binding' \
        "$(record_value PRODUCT.md 'Interface system specimen artifact')" "$dr_ind_interface" \
        "$(record_value PRODUCT.md 'Wide wireframe viewport'),$(record_value PRODUCT.md 'Narrow wireframe viewport')"
      require_record_length REVIEW.md 'Independent render tool/command' 20
      record_value REVIEW.md 'Independent render tool/command' | grep -Ei '(browser|render|screenshot|capture)' >/dev/null || \
        fail "critic must record the independent browser/render command"
      require_record_length REVIEW.md 'Independent render comparison' 80
      dr_ind_comparison=$(record_value REVIEW.md 'Independent render comparison')
      for dr_ind_token in "$dr_ind_wide" "$dr_ind_narrow" "$dr_ind_interface" \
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
      echo "$dr_specimen_review" | grep -F "$(record_value PRODUCT.md 'Interface system render artifact')" >/dev/null || \
        fail "critic rendered specimen inspection must bind the exact rendered capture"
      echo "$dr_specimen_review" | grep -Ei '(render|viewport|focus)' >/dev/null || \
        fail "critic rendered specimen inspection must describe an observed rendering check"
      dr_findings=$(record_value REVIEW.md 'Critical and major finding IDs')
      test "$dr_findings" = none || \
        fail "critic review must be rerun until open critical/major findings are none"
      test "$(record_value REVIEW.md 'Review outcome')" = passed || \
        fail "critic design-readiness outcome must be passed"
      require_timestamp REVIEW.md 'Review timestamp'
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
      civ_visible=$(strip_markup_comments "$ROOT/$civ_entry")
      printf '%s\n' "$civ_visible" | grep -Eiq 'display[[:space:]]*:[[:space:]]*none|visibility[[:space:]]*:[[:space:]]*hidden|content-visibility[[:space:]]*:[[:space:]]*hidden|opacity[[:space:]]*:[[:space:]]*0([.;}[:space:]])|aria-hidden[[:space:]]*=[[:space:]]*"true"|<[A-Za-z0-9]+[^>]*[[:space:]]hidden([[:space:]>])' && \
        fail "implementation entry artifact hides its working interface"
      for civ_pattern in '<main([[:space:]>])' '<(button|a)([[:space:]>])' '<(input|select|textarea)([[:space:]>])'; do
        printf '%s\n' "$civ_visible" | grep -Ei "$civ_pattern" >/dev/null || \
          fail "HTML implementation entry lacks working structure: $civ_pattern"
      done
      civ_elements=$(printf '%s\n' "$civ_visible" | grep -Eo '<(main|header|nav|section|article|form|label|input|select|textarea|button|a|h[1-6]|p)([[:space:]>])' | wc -l | tr -d ' ' || true)
      test "$civ_elements" -ge 10 || \
        fail "HTML implementation entry needs at least ten visible semantic or interactive elements"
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
  if ! { echo "$cie_viewports" | grep -F "$(record_value PRODUCT.md 'Wide wireframe viewport')" >/dev/null && \
    echo "$cie_viewports" | grep -F "$(record_value PRODUCT.md 'Narrow wireframe viewport')" >/dev/null; }; then
    fail "independent evaluation must cover the recorded wide and narrow viewports"
  fi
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
