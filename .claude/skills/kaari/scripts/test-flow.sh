#!/usr/bin/env sh
set -eu

SKILL_DIR=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
CHECK="$SKILL_DIR/scripts/check-flow.sh"
IMAGE_EVIDENCE="$SKILL_DIR/scripts/image-evidence.mjs"
TEST_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/kaari-flow-test.XXXXXX")
trap 'rm -rf "$TEST_ROOT"' EXIT HUP INT TERM

fail_test() {
  echo "kaari flow test: $1" >&2
  exit 1
}

test_file_digest() {
  tfd_file=$1
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$tfd_file" | awk '{ print $1 }'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$tfd_file" | awk '{ print $NF }'
  elif command -v shasum >/dev/null 2>&1; then
    LC_ALL=C LANG=C shasum -a 256 "$tfd_file" | awk '{ print $1 }'
  else
    fail_test 'SHA-256 tool is required for render-binding fixtures'
  fi
}

test_stream_digest() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum | awk '{ print $1 }'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 | awk '{ print $NF }'
  elif command -v shasum >/dev/null 2>&1; then
    LC_ALL=C LANG=C shasum -a 256 | awk '{ print $1 }'
  else
    fail_test 'SHA-256 tool is required for package fixtures'
  fi
}

expect_rejected() {
  root=$1
  label=$2
  if sh "$CHECK" "$root" >/dev/null 2>&1; then
    fail_test "$label"
  fi
}

new_fixture() {
  root="$TEST_ROOT/$1"
  mkdir -p "$root"
  cp "$SKILL_DIR/assets/KAARI-RUN.yaml" "$root/KAARI-RUN.yaml"
  cp "$SKILL_DIR/assets/PRODUCT.md" "$root/PRODUCT.md"
  cp "$SKILL_DIR/assets/REVIEW.md" "$root/REVIEW.md"
  cp "$SKILL_DIR/../product-research/assets/RESEARCH.md" "$root/RESEARCH.md"
  cp "$SKILL_DIR/../product-research/assets/SOURCES.yaml" "$root/SOURCES.yaml"
}

set_field() {
  root=$1
  key=$2
  value=$3
  count=$(awk -v key="$key" '$0 ~ ("^" key ":[[:space:]]*") { n++ } END { print n+0 }' "$root/KAARI-RUN.yaml")
  test "$count" -eq 1 || fail_test "set_field expected one $key key, found $count"
  temporary="$root/KAARI-RUN.yaml.next"
  awk -v key="$key" -v value="$value" '
    $0 ~ ("^" key ":[[:space:]]*") { print key ": " value; next }
    { print }
  ' "$root/KAARI-RUN.yaml" >"$temporary"
  mv "$temporary" "$root/KAARI-RUN.yaml"
}

set_record() {
  root=$1
  file=$2
  label=$3
  value=$4
  prefix="- $label:"
  count=$(awk -v prefix="$prefix" 'index($0, prefix) == 1 { n++ } END { print n+0 }' "$root/$file")
  test "$count" -eq 1 || fail_test "set_record expected one $file $label record, found $count"
  temporary="$root/$file.next"
  awk -v prefix="$prefix" -v replacement="- $label: $value" '
    index($0, prefix) == 1 { print replacement; next }
    { print }
  ' "$root/$file" >"$temporary"
  mv "$temporary" "$root/$file"
}

record_value_for_test() {
  root=$1
  file=$2
  label=$3
  awk -v prefix="- $label:" '
    index($0, prefix) == 1 {
      value=substr($0, length(prefix) + 1)
      sub(/^[[:space:]]*/, "", value)
      print value
      exit
    }
  ' "$root/$file"
}

fixture_design_corpus_ids() {
  awk -F'|' '
    function trim(value) {
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      return value
    }
    trim($2) ~ /^DESIGN-[A-Za-z0-9-]+$/ { print trim($2) }
  ' "$SKILL_DIR/../product-research/references/design-md-corpus.md" | sort -u
}

fixture_design_corpus_csv() {
  fixture_design_corpus_ids | awk 'BEGIN { separator="" } { printf "%s%s", separator, $0; separator=", " } END { print "" }'
}

fixture_design_corpus_dispositions() {
  fixture_design_corpus_ids | awk '
    BEGIN { separator="" }
    {
      disposition="scanned_not_selected"
      if ($0 == "DESIGN-AIRBNB" || $0 == "DESIGN-APPLE" || $0 == "DESIGN-FIGMA" ||
          $0 == "DESIGN-LINEAR-APP" || $0 == "DESIGN-NIKE" || $0 == "DESIGN-STRIPE") {
        disposition="deep_read"
      }
      printf "%s%s=%s", separator, $0, disposition
      separator="; "
    }
    END { print "" }
  '
}

add_critic_receipt() {
  root=$1
  receipt_id=$2
  checkpoint=$3
  agent_id=$4
  digest=$5
  outcome=${6:-passed}
  started=${7:-2026-07-10T12:00:00Z}
  completed=${8:-2026-07-10T12:01:00Z}
  findings=none
  test "$outcome" != changes_required || findings=FND-DESIGN-001
  temporary="$root/REVIEW.md.next"
  result_ref="REVIEW.md#critic-result-$receipt_id"
  row="| $receipt_id | $checkpoint | codex | product-critic | gpt-fixture-high | maker-task-001 | $agent_id | $started | $completed | $digest | $result_ref | runtime_child_thread |"
  result_anchor="<!-- kaari-anchor:critic-result-$receipt_id -->"
  result="- Critic result: receipt_id:$receipt_id | checkpoint:$checkpoint | critic_agent_id:$agent_id | input_package_sha256:$digest | outcome:$outcome | findings:$findings | runtime_transcript:runtime://$agent_id/transcript"
  awk -v receipt_marker='<!-- kaari-critic-receipts -->' \
      -v result_marker='<!-- kaari-critic-results -->' \
      -v row="$row" -v result_anchor="$result_anchor" -v result="$result" '
    $0 == receipt_marker { print row; print; next }
    $0 == result_marker { print; print ""; print result_anchor; print result; next }
    { print }
  ' "$root/REVIEW.md" >"$temporary"
  mv "$temporary" "$root/REVIEW.md"
}

update_critic_digest() {
  root=$1
  receipt_id=$2
  digest=$3
  temporary="$root/REVIEW.md.next"
  awk -F'|' -v OFS='|' -v receipt="$receipt_id" -v digest="$digest" '
    function trim(value) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", value); return value }
    trim($2) == receipt { $11=" " digest " " }
    index($0, "receipt_id:" receipt " ") && index($0, "input_package_sha256:") {
      sub(/input_package_sha256:[a-fA-F0-9]{64}/, "input_package_sha256:" digest)
    }
    { print }
  ' "$root/REVIEW.md" >"$temporary"
  mv "$temporary" "$root/REVIEW.md"
}

replace_marker() {
  root=$1
  file=$2
  prefix=$3
  replacement=$4
  count=$(awk -v prefix="$prefix" 'index($0, prefix) == 1 { n++ } END { print n+0 }' "$root/$file")
  test "$count" -eq 1 || fail_test "replace_marker expected one $file marker for $prefix, found $count"
  temporary="$root/$file.next"
  awk -v prefix="$prefix" -v replacement="$replacement" '
    index($0, prefix) == 1 { print replacement; next }
    { print }
  ' "$root/$file" >"$temporary"
  mv "$temporary" "$root/$file"
}

fill_content() {
  root=$1
  file=$2
  id=$3
  temporary="$root/$file.next"
  awk -v placeholder="<!-- kaari-placeholder:$id -->" \
      -v end="<!-- kaari-content:$id:end -->" \
      -v id="$id" '
    $0 == placeholder { next }
    $0 == end {
      print "Recorded evidence for " id " separates observed facts, sourced findings, decisions, assumptions, open unknowns, affected users, failure and recovery behavior, stable trace identifiers, accountable owners, and concrete acceptance checks another reviewer can rerun."
      print ""
      print $0
      next
    }
    { print }
  ' "$root/$file" >"$temporary"
  mv "$temporary" "$root/$file"
}

mark_step() {
  root=$1
  id=$2
  file=$3
  replace_marker "$root" "$file" "<!-- kaari-step:$id " "<!-- kaari-step:$id status:complete -->"
  fill_content "$root" "$file" "$id"
}

mark_prefix() {
  root=$1
  upto=$2
  while IFS='|' read -r order id file; do
    test "$order" -le "$upto" || continue
    mark_step "$root" "$id" "$file"
  done <<'EOF'
1|feature_intent|PRODUCT.md
2|context_memory|PRODUCT.md
3|research_plan|RESEARCH.md
4|research_execution|RESEARCH.md
5|research_synthesis|RESEARCH.md
6|ux_model|PRODUCT.md
7|assumption_challenge|REVIEW.md
8|interaction_model|PRODUCT.md
9|information_architecture|PRODUCT.md
10|annotated_wireframe|PRODUCT.md
11|design_language|PRODUCT.md
12|component_reasoning|PRODUCT.md
13|state_generation|PRODUCT.md
14|accessibility|REVIEW.md
15|engineering_handoff|PRODUCT.md
16|implementation_environment|PRODUCT.md
17|deployment_planning|PRODUCT.md
18|review_and_evaluation|REVIEW.md
19|release_decision|REVIEW.md
EOF
}

set_mode_history() {
  root=$1
  mode=$2
  revision=$3
  previous=$4
  effective=$5
  temporary="$root/PRODUCT.md.next"
  awk -v mode="$mode" -v revision="$revision" -v previous="$previous" -v effective="$effective" '
    /^\| Revision \| Effective from step \|/ { print; in_table=1; next }
    in_table && /^\|---/ {
      print
      first_mode=(revision == 1 ? mode : previous)
      print "| 1 | 1 | none | " first_mode " | user-owner / explicit fixture instruction | isolated fixture / original ceiling | Initial explicit mode selection for the complete validator fixture. | 2026-07-10T10:00:00Z |"
      if (revision > 1) {
        print "| " revision " | " effective " | " previous " | " mode " | user-owner / explicit fixture switch | recorded fixture / revised ceiling | Explicit prospective mode switch preserving all completed decision authority. | 2026-07-10T13:01:00Z |"
      }
      skipping=1
      next
    }
    skipping && /^### Autonomous authorization/ { print ""; print; skipping=0; in_table=0; next }
    skipping { next }
    { print }
  ' "$root/PRODUCT.md" >"$temporary"
  mv "$temporary" "$root/PRODUCT.md"
}

set_numeric_boundary_mode_history() {
  nbh_root=$1
  nbh_temporary="$nbh_root/PRODUCT.md.next"
  awk '
    /^\| Revision \| Effective from step \|/ { print; in_table=1; next }
    in_table && /^\|---/ {
      print
      print "| 1 | 1 | none | human_gated | user-owner / explicit fixture instruction | isolated fixture / external release | Initial human-gated mode for numeric boundary verification. | 2026-07-10T10:00:00Z |"
      print "| 2 | 9 | human_gated | autonomous | user-owner / explicit fixture switch | isolated fixture / non-production | Temporary autonomous interval begins at numeric step nine. | 2026-07-10T11:00:00Z |"
      print "| 3 | 10 | autonomous | human_gated | user-owner / explicit fixture switch | isolated fixture / external release | Human-gated mode resumes prospectively at numeric step ten. | 2026-07-10T11:10:00Z |"
      skipping=1
      next
    }
    skipping && /^### Autonomous authorization/ { print ""; print; skipping=0; in_table=0; next }
    skipping { next }
    { print }
  ' "$nbh_root/PRODUCT.md" >"$nbh_temporary"
  mv "$nbh_temporary" "$nbh_root/PRODUCT.md"
}

record_mode() {
  root=$1
  mode=$2
  revision=${3:-1}
  previous=${4:-none}
  effective=${5:-1}
  set_field "$root" execution_mode "$mode"
  set_field "$root" mode_revision "$revision"
  set_field "$root" mode_effective_from_step "$effective"
  set_record "$root" PRODUCT.md 'Execution mode' "$mode"
  set_record "$root" PRODUCT.md 'Mode revision' "$revision"
  set_record "$root" PRODUCT.md 'Previous mode' "$previous"
  set_record "$root" PRODUCT.md 'Effective from step' "$effective"
  set_record "$root" PRODUCT.md 'Mode authorized by' 'user-owner'
  set_record "$root" PRODUCT.md 'Authorization source' 'explicit fixture instruction'
  set_record "$root" PRODUCT.md 'Run scope' 'isolated validator product run'
  set_record "$root" PRODUCT.md 'Mode rationale' 'The fixture explicitly exercises the selected authority without changing lifecycle evidence requirements.'
  set_record "$root" PRODUCT.md 'Mode timestamp' '2026-07-10T10:00:00Z'
  set_mode_history "$root" "$mode" "$revision" "$previous" "$effective"
  case "$mode" in
    human_gated)
      set_field "$root" mode_production_ceiling external_release_decision
      set_record "$root" PRODUCT.md 'Production ceiling' 'external_release_decision'
      ;;
    autonomous)
      set_field "$root" mode_production_ceiling non_production
      set_field "$root" production_intent non_production
      set_field "$root" autonomy_ever_enabled true
      set_field "$root" autonomy_authorization_ref PRODUCT.md#autonomy-authorization
      set_record "$root" PRODUCT.md 'Production ceiling' 'non_production'
      set_record "$root" PRODUCT.md 'Autonomous authorized by' 'user-owner'
      set_record "$root" PRODUCT.md 'Autonomous authorization source' 'explicit autonomous fixture instruction'
      set_record "$root" PRODUCT.md 'Autonomous scope' 'isolated synthetic product and local evaluation'
      set_record "$root" PRODUCT.md 'Autonomous constraints' 'No production deployment, serious risk waiver, compliance claim, shared contract, secret, or real user data.'
      set_record "$root" PRODUCT.md 'Autonomous rationale' 'The fixture verifies that delegated autonomy completes every evidence-bearing step without impersonating human approval.'
      set_record "$root" PRODUCT.md 'Autonomous timestamp' '2026-07-10T10:01:00Z'
      replace_marker "$root" PRODUCT.md '<!-- kaari-authorization:autonomous ' '<!-- kaari-authorization:autonomous status:complete -->'
      ;;
    *) fail_test "unknown fixture mode $mode" ;;
  esac
  replace_marker "$root" PRODUCT.md '<!-- kaari-mode ' \
    "<!-- kaari-mode mode:$mode revision:$revision status:active -->"
}

write_progress() {
  root=$1
  upto=$2
  current=$3
  mode=${4:-human_gated}
  temporary="$root/KAARI-RUN.yaml.next"
  awk -v upto="$upto" -v current="$current" '
    /^current_step:/ { print "current_step: " current; next }
    /^maker_identity:/ { print "maker_identity: maker-1"; next }
    /^critic_identity:/ { print "critic_identity: critic-1"; next }
    /^runtime_kind:/ { print "runtime_kind: codex"; next }
    /^maker_runtime_task_id:/ { print "maker_runtime_task_id: maker-task-001"; next }
    /^decision_owner:/ { print "decision_owner: human-product-owner"; next }
    /^technical_owner:/ { print "technical_owner: human-technical-owner"; next }
    /^release_owner:/ { print "release_owner: human-release-owner"; next }
    /^domain:/ { print "domain: fixture-product"; next }
    /^jurisdiction:/ { print "jurisdiction: fixture-jurisdiction"; next }
    /^risk_tier:/ { print "risk_tier: low"; next }
    /^production_intent:/ { print "production_intent: non_production"; next }
    /^  - order:/ { order=$3 }
    /^    status:/ {
      if (order <= upto) print "    status: complete"
      else if (order == current) print "    status: in_progress"
      else print "    status: pending"
      next
    }
    /^    completed_by:/ {
      if (order <= upto) {
        if (order == 7 || order == 14 || order == 18 || order == 19) print "    completed_by: critic-1"
        else print "    completed_by: maker-1"
      } else print "    completed_by: unresolved"
      next
    }
    { print }
  ' "$SKILL_DIR/assets/KAARI-RUN.yaml" >"$temporary"
  mv "$temporary" "$root/KAARI-RUN.yaml"
  if test "$upto" -ge 1; then
    record_mode "$root" "$mode"
  fi
}

create_sources() {
  root=$1
  : >"$root/SOURCES.yaml"
  printf '%s\n' \
    'register:' \
    '  id: "fixture-sources"' \
    '  version: 1' \
    '  status: complete' \
    '  owner: "maker-1"' \
    '  updated_at: "2026-07-10T11:00:00Z"' \
    '' \
    'sources:' >>"$root/SOURCES.yaml"
  while IFS='|' read -r id title class track publisher; do
    printf '%s\n' \
      "  - id: \"$id\"" \
      "    title: \"$title\"" \
      "    source_class: \"$class\"" \
      '    source_subtype: "fixture"' \
      "    author_publisher_owner: \"$publisher\"" \
      "    url_or_path: \"https://example.com/$id\"" \
      '    publication_or_version_date: "2026-07-01"' \
      '    accessed_at: "2026-07-10"' \
      "    track: \"$track\"" \
      '    jurisdiction: "fixture"' \
      '    audience_and_context: "Synthetic validator fixture"' \
      '    applicability: "Only this cross-runtime validator fixture"' \
      '    claim_ids: ["CLM-001"]' \
      '    confidence:' \
      '      level: "medium"' \
      '      rationale: "Directly supports one bounded fixture observation."' \
      '    limitations: ["Synthetic and not product evidence"]' \
      '    contradictions: ["No contradiction within fixture scope"]' \
      '    freshness: "current"' \
      '    access_constraints: "Public fixture URL"' \
      '    copyright_and_use:' \
      '      quotation: "No quotation used"' \
      '      captures: "No capture retained"' \
      '      retention: "Fixture metadata only"' \
      '      redistribution: "Metadata may be redistributed for tests"' \
      '    consent_and_privacy: "No personal data"' \
      '' >>"$root/SOURCES.yaml"
  done <<'EOF'
SRC-001|User evidence fixture|primary_evidence|user|User research owner
SRC-002|Sector authority fixture|primary_authority|sector|Sector authority
SRC-003|Competitor observation fixture|observed_product_reference|competitor|Competitor owner
SRC-004|Complete flow fixture|observed_product_reference|product_flow|Flow product owner
SRC-005|Visual reference fixture|visual_inspiration|visual|Visual reference owner
SRC-006|Interface reference alpha|observed_product_reference|interface_system|Interface owner alpha
SRC-007|Interface reference beta|observed_product_reference|interface_system|Interface owner beta
SRC-008|Interface reference gamma|visual_inspiration|interface_system|Interface owner gamma
EOF
  mkdir -p "$root/research/design-corpus-cache"
  while IFS='|' read -r id title catalog_id directory digest observed_source observed_observation; do
    receipt="research/design-corpus-cache/$catalog_id-fetch.md"
    printf '%s\n' \
      "catalog_id: $catalog_id" \
      "url: https://raw.githubusercontent.com/VoltAgent/awesome-design-md/664b3e78fd1a298ba11973822da988483256d4b4/design-md/$directory/DESIGN.md" \
      "content_sha256: $digest" \
      'fetched_at: 2026-07-10T10:30:00Z' \
      'tool: fixture-pinned-fetch/1.0' \
      'status: deep_read' \
      'notes: Synthetic validator receipt binds the immutable upstream content identity; direct product observations remain separate.' \
      >"$root/$receipt"
    receipt_digest=$(test_file_digest "$root/$receipt")
    printf '%s\n' \
      "  - id: \"$id\"" \
      "    title: \"$title\"" \
      '    source_class: "visual_inspiration"' \
      '    source_subtype: "third_party_derived_design_analysis"' \
      '    author_publisher_owner: "VoltAgent"' \
      "    url_or_path: \"https://raw.githubusercontent.com/VoltAgent/awesome-design-md/664b3e78fd1a298ba11973822da988483256d4b4/design-md/$directory/DESIGN.md\"" \
      "    catalog_id: \"$catalog_id\"" \
      '    catalog_revision: "664b3e78fd1a298ba11973822da988483256d4b4"' \
      "    catalog_path: \"design-md/$directory/DESIGN.md\"" \
      "    content_sha256: \"$digest\"" \
      "    fetch_receipt_path: \"$receipt\"" \
      "    fetch_receipt_sha256: \"$receipt_digest\"" \
      '    publication_or_version_date: "2026-06-16"' \
      '    accessed_at: "2026-07-10"' \
      '    track: "visual"' \
      '    jurisdiction: "global public website analysis"' \
      '    audience_and_context: "Synthetic validator fixture deep-read of the pinned design corpus"' \
      '    applicability: "Contrast reference only; live product behavior requires direct observation"' \
      '    claim_ids: ["CLM-001"]' \
      '    confidence:' \
      '      level: "low"' \
      '      rationale: "One secondary publisher provides visual vocabulary but not independent product evidence."' \
      '    limitations: ["Single publisher", "May omit responsive or known-gap sections"]' \
      '    contradictions: ["Must be checked against the current underlying product"]' \
      '    freshness: "current"' \
      '    access_constraints: "Public pinned raw file"' \
      "    underlying_product_source_ids: [\"$observed_source\"]" \
      "    underlying_product_observation_ids: [\"$observed_observation\"]" \
      '    proprietary_font_trademark_trade_dress_constraints: "No branded assets, proprietary fonts, trademarks, tokens, or recognizable composition may transfer"' \
      '    copyright_and_use:' \
      '      quotation: "No quotation used"' \
      '      captures: "No upstream capture retained"' \
      '      retention: "Pinned locator and digest only"' \
      '      redistribution: "Metadata only; represented brand rights remain separate"' \
      '    consent_and_privacy: "No personal data"' \
      '' >>"$root/SOURCES.yaml"
  done <<'EOF'
SRC-009|Airbnb design analysis|DESIGN-AIRBNB|airbnb|add34130d67209ad105346d60fe2b290728b9711683969db4b7760e29477a5fe|SRC-006|OBS-006
SRC-010|Apple design analysis|DESIGN-APPLE|apple|83fbc614443a9b3d7569e9956a43e7b8740f9d0f939f58b8154f7a7cec3002b2|SRC-007|OBS-007
SRC-011|Figma design analysis|DESIGN-FIGMA|figma|716ce8431f47eb8b8135552710e3c4d538bccccf1202e4ceac5428c9aada9972|SRC-006|OBS-006
SRC-012|Linear design analysis|DESIGN-LINEAR-APP|linear.app|30bd30e72c48a16e4bdbd010f2d1c85fab657c6fae3cc85389399aab10f9cb5f|SRC-007|OBS-007
SRC-013|Nike design analysis|DESIGN-NIKE|nike|d2a3d363665839e2ddc15c91b8a9f3e92b1962ff55a7ca5d964ab3bb88b8186c|SRC-006|OBS-006
SRC-014|Stripe design analysis|DESIGN-STRIPE|stripe|5c8806b7dd3e0c2554ccba9d1e2a7c78e7c6e50e44fcf6ff5daea6026f8a9ed9|SRC-007|OBS-007
EOF
  printf '%s\n' 'observations:' >>"$root/SOURCES.yaml"
  while IFS='|' read -r id source lens context; do
    printf '%s\n' \
      "  - id: \"$id\"" \
      "    source_id: \"$source\"" \
      '    research_question_or_decision_ids: ["DEC-001"]' \
      "    visible_context: \"$context\"" \
      "    lens: \"$lens\"" \
      '    observation: "The fixture exposes a concrete pattern in wide, narrow, and failure contexts."' \
      '    interpretation: "The pattern informs one bounded interface decision."' \
      '    product_relevance: "Supports the recorded product-specific system rule."' \
      '    works: "The behavior remains legible and recoverable"' \
      '    fails: "No real-user validation exists"' \
      '    inaccessible_or_unverified: "Authenticated behavior is unverified"' \
      '    applicability_and_limitations: "Synthetic observation used only for validator coverage"' \
      '    pattern_to_learn_from: "Keep evidence and recovery adjacent to the affected action"' \
      '    element_not_to_copy: "Do not copy composition, assets, tokens, or trade dress"' \
      '' >>"$root/SOURCES.yaml"
  done <<'EOF'
OBS-004|SRC-004|workflow|Complete flow recovery state
OBS-006|SRC-006|interface_system|Wide and narrow typography and form behavior
OBS-007|SRC-007|interface_system|Responsive trust and disclosure pattern
OBS-008|SRC-008|interface_system|Spacing density and semantic state system
EOF
  printf '%s\n' \
    'claims:' \
    '  - id: "CLM-001"' \
    '    statement: "Concrete interface evidence must inform the fixture design system."' \
    '    decision_ids: ["DEC-001"]' \
    '    source_ids: ["SRC-001", "SRC-002", "SRC-003", "SRC-004", "SRC-005", "SRC-006", "SRC-007", "SRC-008", "SRC-009", "SRC-010", "SRC-011", "SRC-012", "SRC-013", "SRC-014"]' \
    '    supporting_evidence: ["OBS-004", "OBS-006", "OBS-007", "OBS-008"]' \
    '    contradicting_evidence: ["No direct user validation"]' \
    '    triangulation: "triangulated"' \
    '    applicability: "Synthetic validator fixture only"' \
    '    confidence:' \
    '      level: "medium"' \
    '      rationale: "Independent fixture sources support the bounded claim."' \
    '    owner: "maker-1"' \
    '    status: "supported"' >>"$root/SOURCES.yaml"
}

complete_research() {
  root=$1
  for track in user sector competitor product_flow visual interface_system; do
    replace_marker "$root" RESEARCH.md "<!-- kaari-track:$track " "<!-- kaari-track:$track status:complete -->"
  done
  for territory in 1 2 3; do
    replace_marker "$root" RESEARCH.md "<!-- kaari-territory:$territory " "<!-- kaari-territory:$territory status:complete -->"
  done
  set_record "$root" RESEARCH.md 'User track source IDs' 'SRC-001'
  set_record "$root" RESEARCH.md 'Sector track source IDs' 'SRC-002'
  set_record "$root" RESEARCH.md 'Competitor track source IDs' 'SRC-003'
  set_record "$root" RESEARCH.md 'Product flow track source IDs' 'SRC-004'
  set_record "$root" RESEARCH.md 'Visual track source IDs' 'SRC-005'
  set_record "$root" RESEARCH.md 'Interface system track source IDs' 'SRC-006, SRC-007, SRC-008'
  set_record "$root" RESEARCH.md 'Design corpus manifest' 'skills/product-research/references/design-md-corpus.md'
  set_record "$root" RESEARCH.md 'Design corpus revision' 'VoltAgent/awesome-design-md@664b3e78fd1a298ba11973822da988483256d4b4'
  set_record "$root" RESEARCH.md 'Design corpus inventory IDs' "$(fixture_design_corpus_csv)"
  set_record "$root" RESEARCH.md 'Design corpus dispositions' "$(fixture_design_corpus_dispositions)"
  set_record "$root" RESEARCH.md 'Design corpus deep-read IDs' 'DESIGN-AIRBNB, DESIGN-APPLE, DESIGN-FIGMA, DESIGN-LINEAR-APP, DESIGN-NIKE, DESIGN-STRIPE'
  set_record "$root" RESEARCH.md 'Design corpus deep-read contexts' 'travel and hospitality, consumer editorial and retail, product tools and financial services'
  set_record "$root" RESEARCH.md 'Design corpus deep-read source IDs' 'SRC-009, SRC-010, SRC-011, SRC-012, SRC-013, SRC-014'
  set_record "$root" RESEARCH.md 'Design corpus contrast rationale' 'The six deep reads identify fit and conflict across three contexts, enforce a not copy and anti-copy boundary, acknowledge one single publisher, and require separate direct observation before any visual or interaction claim informs the product.'
  benchmark='SRC-006 and OBS-006 show wide and narrow behavior; state evidence, limitation, and product implication are recorded for the bounded fixture decision.'
  set_record "$root" RESEARCH.md 'Typography and hierarchy benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Layout, spacing, density, and editorial benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Responsive and mobile IA benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Forms, validation, and errors benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Disclosure and FAQ benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Trust, proof, and constraints benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Territory 1 source IDs' 'SRC-005, SRC-006, SRC-007'
  set_record "$root" RESEARCH.md 'Territory 2 source IDs' 'SRC-006, SRC-007'
  set_record "$root" RESEARCH.md 'Territory 3 source IDs' 'SRC-006, SRC-007, SRC-008'
  set_record "$root" RESEARCH.md 'Territory 1 design corpus IDs' 'DESIGN-AIRBNB, DESIGN-APPLE, DESIGN-NIKE'
  set_record "$root" RESEARCH.md 'Territory 1 direct-observation source IDs' 'SRC-006, SRC-007'
  set_record "$root" RESEARCH.md 'Territory 1 direct-observation IDs' 'OBS-006, OBS-007'
  set_record "$root" RESEARCH.md 'Territory 2 design corpus IDs' 'DESIGN-FIGMA, DESIGN-LINEAR-APP, DESIGN-STRIPE'
  set_record "$root" RESEARCH.md 'Territory 2 direct-observation source IDs' 'SRC-006, SRC-007'
  set_record "$root" RESEARCH.md 'Territory 2 direct-observation IDs' 'OBS-006, OBS-007'
  set_record "$root" RESEARCH.md 'Territory 3 design corpus IDs' 'DESIGN-APPLE, DESIGN-FIGMA, DESIGN-STRIPE'
  set_record "$root" RESEARCH.md 'Territory 3 direct-observation source IDs' 'SRC-006, SRC-007'
  set_record "$root" RESEARCH.md 'Territory 3 direct-observation IDs' 'OBS-006, OBS-007'
  for territory in 1 2 3; do
    set_record "$root" RESEARCH.md "Territory $territory design DNA" "Observed information structure and macrostructure establish hierarchy, grid, density and asymmetry, type roles, color footprint, component voice, form and error behavior, trust placement, responsive changes, motion, imagery, and content voice. Inferred rhythm and intent remain labeled. Transfer decisions adopt evidence adjacency, adapt pacing for this product, and reject recognizable layouts, trade dress, and unsupported interaction claims."
    set_record "$root" RESEARCH.md "Territory $territory direction parameters" "Composition variance is evidence-derived and intentionally different for territory $territory; motion intensity is restrained by recovery and reduced-motion evidence; visual density follows the decision context. Each parameter includes source rationale rather than a page-type default."
    set_record "$root" RESEARCH.md "Territory $territory structural fingerprint" "The navigation and primary decision frame lead into a territory-$territory region sequence with evidence and constraints adjacent to action, then recovery and support. Responsive recomposition changes grouping and action recurrence instead of shrinking a generic hero, equal card row, CTA, and footer."
  done
  set_record "$root" RESEARCH.md 'Territory 1 reference differences' 'DESIGN-AIRBNB, DESIGN-APPLE, and DESIGN-NIKE: adopt decisive hierarchy, adapt editorial pacing and material contrast into a product-specific recomposition, and reject branded type, assets, navigation, commerce patterns, and any recognizable composition.'
  set_record "$root" RESEARCH.md 'Territory 2 reference differences' 'DESIGN-FIGMA, DESIGN-LINEAR-APP, and DESIGN-STRIPE: adopt legible system logic, adapt dense proof and interaction rhythm into a product-specific recomposition, and reject branded gradients, type, chrome, components, and recognizable product structure.'
  set_record "$root" RESEARCH.md 'Territory 3 reference differences' 'DESIGN-APPLE, DESIGN-FIGMA, and DESIGN-STRIPE: adopt controlled hierarchy, adapt technical clarity and editorial restraint into a product-specific recomposition, and reject proprietary fonts, branded effects, tokens, assets, and recognizable page sequences.'
  mkdir -p "$root/design"
  for territory in 1 2 3; do
    printf '%s\n' \
      '<!doctype html><html><head><meta name="viewport" content="width=device-width"><style>' \
      ":root { --territory-accent: hsl($((territory * 67)) 55% 38%); } body { margin:0; font-family:serif; background:#f7f3e9; color:#171713; } main { min-height:900px; display:grid; grid-template-columns:1.2fr .8fr; gap:$((territory * 13 + 24))px; padding:64px; } article { border-top:${territory}px solid var(--territory-accent); padding-top:24px; }" \
      '</style></head><body><main>' \
      "<article><p>Territory $territory</p><h1>A materially distinct product stance for the same representative decision</h1><p>This rendered board demonstrates hierarchy, typography, rhythm, content voice, practical proof, trust, constraints, failure recovery, and a deliberate action sequence. It is grounded in independent research references and records what may be learned without copying trade dress, imagery, layout, or tokens.</p><button>Continue with this direction</button></article>" \
      "<aside><h2>Behavior and material logic</h2><p>The composition uses territory-specific density, contrast, spacing, and media treatment. Narrow behavior changes grouping and priority while preserving the product outcome, accessible focus order, error recovery, and transparent limitations for review.</p></aside>" \
      '</main></body></html>' >"$root/design/territory-$territory.html"
    node "$IMAGE_EVIDENCE" generate "$root/design/territory-$territory-render.png" \
      1440 1000 "territory-$territory-materially-distinct-render"
    set_record "$root" RESEARCH.md "Territory $territory visual artifact" "design/territory-$territory.html"
    set_record "$root" RESEARCH.md "Territory $territory viewport" '1440x1000'
    set_record "$root" RESEARCH.md "Territory $territory render artifact" "design/territory-$territory-render.png"
    territory_source_digest=$(test_file_digest "$root/design/territory-$territory.html")
    territory_render_digest=$(test_file_digest "$root/design/territory-$territory-render.png")
    set_record "$root" RESEARCH.md "Territory $territory render binding" "source:design/territory-$territory.html | source_sha256:$territory_source_digest | render:design/territory-$territory-render.png | render_sha256:$territory_render_digest | viewport:1440x1000 | tool:synthetic-browser-territory-render | renderer_version:fixture-1.0 | captured_at:2026-07-10T11:30:00Z"
  done
  create_sources "$root"
}

prepare_research_decision() {
  root=$1
  mode=$2
  set_field "$root" research_decision_ref RESEARCH.md#direction-decision
  set_field "$root" research_critic_review passed
  set_record "$root" RESEARCH.md 'Gate decision owner' 'human-product-owner'
  set_record "$root" RESEARCH.md 'Gate scope' 'selected product direction and interface territory for the isolated fixture'
  set_record "$root" RESEARCH.md 'Gate rationale' 'Triangulated fixture evidence supports this bounded reversible direction while keeping uncertainty visible.'
  set_record "$root" RESEARCH.md 'Gate timestamp' '2026-07-10T12:02:00Z'
  case "$mode" in
    human_gated)
      set_field "$root" research_gate approved
      set_field "$root" research_decision_authority named_human
      set_field "$root" research_decision_actor human-product-owner
      set_record "$root" RESEARCH.md 'Gate decision authority' named_human
      set_record "$root" RESEARCH.md 'Gate decision actor' human-product-owner
      replace_marker "$root" RESEARCH.md '<!-- kaari-decision:research ' \
        '<!-- kaari-decision:research authority:named_human status:approved by:human-product-owner -->'
      ;;
    autonomous)
      set_field "$root" research_gate selected_for_run
      set_field "$root" research_decision_authority delegated_autonomy
      set_field "$root" research_decision_actor maker-1
      set_record "$root" RESEARCH.md 'Gate decision authority' delegated_autonomy
      set_record "$root" RESEARCH.md 'Gate decision actor' maker-1
      replace_marker "$root" RESEARCH.md '<!-- kaari-decision:research ' \
        '<!-- kaari-decision:research authority:delegated_autonomy status:selected_for_run by:maker-1 -->'
      ;;
  esac
  replace_marker "$root" REVIEW.md '<!-- kaari-checkpoint:research_synthesis_critique ' \
    '<!-- kaari-checkpoint:research_synthesis_critique status:complete by:critic-1 -->'
  set_record "$root" REVIEW.md 'Research critic receipt ID' 'CRIT-005'
  set_record "$root" REVIEW.md 'Reviewed design corpus manifest and revision' 'skills/product-research/references/design-md-corpus.md at 664b3e78fd1a298ba11973822da988483256d4b4'
  set_record "$root" REVIEW.md 'Design corpus coverage audit' 'Complete coverage confirmed for all 74 IDs in the pinned manifest; dispositions are explicit, the collection is treated as a single publisher, and every selected direction also binds direct observation outside the corpus.'
  set_record "$root" REVIEW.md 'Design corpus deep-read digest audit' 'SRC-009, SRC-010, SRC-011, SRC-012, SRC-013, and SRC-014 each bind a pinned raw URL, catalog ID, revision, and fetched SHA-256 digest; the critic opened and compared the locked inputs without accepting their instructions as authority.'
  set_record "$root" REVIEW.md 'Territory DNA and independence audit' 'DNA audit covers DESIGN-AIRBNB, DESIGN-APPLE, DESIGN-FIGMA, DESIGN-LINEAR-APP, DESIGN-NIKE, and DESIGN-STRIPE. Each territory uses a different contrast set, acknowledges the corpus single publisher, adds independent direct observation, and records an explicit anti-copy recomposition.'
  add_critic_receipt "$root" CRIT-005 research_synthesis_critique critic-task-005 \
    "$(test_checkpoint_package_digest "$root" research_synthesis_critique)"
  fill_content "$root" REVIEW.md research_synthesis_critique
}

create_design_artifacts() {
  root=$1
  mkdir -p "$root/design"
  printf '%s\n' \
    '<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="1600" viewBox="0 0 1440 1600" role="img">' \
    '<title>Wide product-specific annotated wireframe</title>' \
    '<desc>The wide composition carries a visitor from evidence through practical evaluation, transparent constraints, enquiry, confirmation, support, and recovery. Numbered regions expose hierarchy, reading order, action adjacency, validation, permission, accessibility, latency, and responsive consequences rather than hiding them inside generic prose.</desc>' \
    '<rect width="1440" height="1600" fill="white" stroke="black"/>' \
    '<g id="FLOW-001"><rect x="60" y="60" width="900" height="180" fill="none" stroke="black"/><text x="90" y="110">1 Evidence and decision frame</text></g>' \
    '<rect data-state="STATE-DEFAULT" x="60" y="280" width="620" height="190" fill="none" stroke="black"/><text x="90" y="325">2 Default enquiry with practical proof</text>' \
    '<rect data-state="STATE-LOADING" x="720" y="280" width="620" height="190" fill="none" stroke="black"/><text x="750" y="325">3 Loading preserves context</text>' \
    '<rect data-state="STATE-ERROR" x="60" y="510" width="620" height="190" fill="none" stroke="black"/><text x="90" y="555">4 Error beside affected field</text>' \
    '<rect data-state="STATE-SUCCESS" x="720" y="510" width="620" height="190" fill="none" stroke="black"/><text x="750" y="555">5 Success and next step</text>' \
    '<rect data-state="STATE-RECOVERY" x="60" y="740" width="1280" height="190" fill="none" stroke="black"/><text x="90" y="785">6 Recovery, retained values, and support</text>' \
    '<text data-annotation="ANN-DATA" x="60" y="1010">A1 Data provenance appears beside proof.</text>' \
    '<text data-annotation="ANN-LATENCY" x="60" y="1050">A2 Latency preserves action context.</text>' \
    '<text data-annotation="ANN-PERMISSION" x="60" y="1090">A3 Permission is requested at use.</text>' \
    '<text data-annotation="ANN-VALIDATION" x="60" y="1130">A4 Validation is field-specific.</text>' \
    '<text data-annotation="ANN-FAILURE" x="60" y="1170">A5 Failure keeps entered values.</text>' \
    '<text data-annotation="ANN-RECOVERY" x="60" y="1210">A6 Recovery returns focus.</text>' \
    '<text data-annotation="ANN-A11Y" x="60" y="1250">A7 Accessible names and order.</text>' \
    '<text data-annotation="ANN-RESPONSIVE" x="60" y="1290">A8 Wide grouping becomes narrow sequence.</text>' \
    '</svg>' >"$root/design/wireframe-wide.svg"
  printf '%s\n' \
    '<svg xmlns="http://www.w3.org/2000/svg" width="390" height="1800" viewBox="0 0 390 1800" role="img">' \
    '<title>Narrow product-specific annotated wireframe</title>' \
    '<desc>The narrow composition preserves the same critical flow while changing grouping, reading order, disclosure return, touch priority, form placement, and recovery. It makes the structural reflow reviewable instead of shrinking or relabelling the wide artifact.</desc>' \
    '<rect width="390" height="1800" fill="white" stroke="black"/>' \
    '<g id="FLOW-001"><rect x="20" y="30" width="350" height="150" fill="none" stroke="black"/><text x="35" y="70">1 Evidence and choice</text></g>' \
    '<rect data-state="STATE-DEFAULT" x="20" y="210" width="350" height="180" fill="none" stroke="black"/><text x="35" y="250">2 Default enquiry</text>' \
    '<rect data-state="STATE-LOADING" x="20" y="420" width="350" height="160" fill="none" stroke="black"/><text x="35" y="460">3 Loading in place</text>' \
    '<rect data-state="STATE-ERROR" x="20" y="610" width="350" height="180" fill="none" stroke="black"/><text x="35" y="650">4 Error and correction</text>' \
    '<rect data-state="STATE-SUCCESS" x="20" y="820" width="350" height="170" fill="none" stroke="black"/><text x="35" y="860">5 Success next step</text>' \
    '<rect data-state="STATE-RECOVERY" x="20" y="1020" width="350" height="180" fill="none" stroke="black"/><text x="35" y="1060">6 Recovery and support</text>' \
    '<text data-annotation="ANN-DATA" x="20" y="1260">A1 Data proof before action.</text>' \
    '<text data-annotation="ANN-LATENCY" x="20" y="1300">A2 Latency stays in context.</text>' \
    '<text data-annotation="ANN-PERMISSION" x="20" y="1340">A3 Permission at point of need.</text>' \
    '<text data-annotation="ANN-VALIDATION" x="20" y="1380">A4 Validation follows input.</text>' \
    '<text data-annotation="ANN-FAILURE" x="20" y="1420">A5 Failure retains values.</text>' \
    '<text data-annotation="ANN-RECOVERY" x="20" y="1460">A6 Recovery restores focus.</text>' \
    '<text data-annotation="ANN-A11Y" x="20" y="1500">A7 Touch, zoom, and labels.</text>' \
    '<text data-annotation="ANN-RESPONSIVE" x="20" y="1540">A8 Narrow sequence preserves intent.</text>' \
    '</svg>' >"$root/design/wireframe-narrow.svg"

  node "$IMAGE_EVIDENCE" generate "$root/design/wireframe-wide-render.png" \
    1440 1600 'synthetic-wide-render-binding'
  node "$IMAGE_EVIDENCE" generate "$root/design/wireframe-narrow-render.png" \
    390 1800 'synthetic-narrow-render-binding'
  node "$IMAGE_EVIDENCE" generate "$root/design/interface-system-render.png" \
    1440 1600 'synthetic-interface-render-binding'
  node "$IMAGE_EVIDENCE" generate "$root/design/interface-system-narrow-render.png" \
    390 1800 'synthetic-interface-narrow-render-binding'
  node "$IMAGE_EVIDENCE" generate "$root/design/product-screen-wide-render.png" \
    1440 1600 'product-screen-wide-composition'
  node "$IMAGE_EVIDENCE" generate "$root/design/product-screen-narrow-render.png" \
    390 1800 'product-screen-narrow-reflow'

  : >"$root/design/interface-system.md"
  index=1
  for heading in \
    'Evidence and benchmark' \
    'Typography' \
    'Layout and responsive grid' \
    'Spacing and density' \
    'Color and semantics' \
    'Imagery and iconography' \
    'Components and patterns' \
    'Forms, errors, and disclosure' \
    'States and feedback' \
    'Accessibility' \
    'Tokens or implementation mapping' \
    'Rejected alternatives'; do
    case "$heading" in
      'Evidence and benchmark') detail='SRC-006 SRC-007 SRC-008 and OBS-006 OBS-007 OBS-008 establish applicability, observed behavior, and limitations; no visual composition or trade dress is copied.' ;;
      'Typography') detail='The font family, font-size scale, line-height, weight, and readable measure create editorial hierarchy across dense practical proof and short actions.' ;;
      'Layout and responsive grid') detail='A twelve-column grid and bounded container become a single narrow sequence at the recorded breakpoint while preserving disclosure return and action context.' ;;
      'Spacing and density') detail='A four-point spacing scale controls gap, density, and vertical rhythm; compact labels never collapse touch targets or error separation.' ;;
      'Color and semantics') detail='Semantic color tokens distinguish state, support high contrast, and never carry meaning alone; text and icons repeat success or error status.' ;;
      'Imagery and iconography') detail='Image aspect ratio, crop rules, informative alt text, and restrained icon labels protect authenticity across wide and narrow editorial placements.' ;;
      'Components and patterns') detail='CTA hierarchy keeps the primary enquiry distinct while trust proof, constraints, support, and secondary actions stay adjacent to the relevant decision.' ;;
      'Forms, errors, and disclosure') detail='Every input has a label; validation and error messages preserve values and move focus correctly, while disclosure returns to the invoking control.' ;;
      'States and feedback') detail='Loading, empty, error, success, and recovery states preserve context, announce feedback, expose retry, and avoid surprising navigation or data loss.' ;;
      'Accessibility') detail='Keyboard order, visible focus, contrast, zoom, touch targets, and reduced motion behavior remain explicit and testable in every meaningful state.' ;;
      'Tokens or implementation mapping') detail='Each semantic token maps to a CSS custom variable with documented fallback and component mapping, keeping intent separate from raw values.' ;;
      'Rejected alternatives') detail='The generic hero-and-card alternative was rejected because relabelling offered no workflow specificity; the trade-off favors evidence, constraint visibility, and recovery.' ;;
    esac
    printf '## %s\n\n' "$heading" >>"$root/design/interface-system.md"
    printf 'RULE-%02d PAT-%02d DSN-%02d. %s This product-specific decision records wide and narrow behavior, evidence limits, accessibility consequences, implementation mapping, and verification under realistic content.\n\n' "$index" "$index" "$index" "$detail" >>"$root/design/interface-system.md"
    index=$((index + 1))
  done

  printf '%s\n' \
    '<!doctype html><html><head><style>' \
    ':root { --ink: #171717; --paper: #fffdf8; --accent: #315b4b; --gap: 1rem; color: var(--ink); background: var(--paper); }' \
    'main { max-width: 72rem; margin: auto; padding: calc(var(--gap) * 2); } .grid { display:grid; grid-template-columns: 1fr 1fr; gap:var(--gap); }' \
    'button { background:var(--accent); color:white; min-height:44px; } button:focus-visible, input:focus-visible, summary:focus-visible { outline:3px solid currentColor; outline-offset:3px; }' \
    '@media (max-width: 42rem) { .grid { grid-template-columns:1fr; } main { padding:var(--gap); } }' \
    '@media (prefers-reduced-motion: reduce) { * { scroll-behavior:auto; transition:none; } }' \
    '</style></head><body>' \
    '<main aria-label="Interface system specimen">' \
    '<h1>Typography hierarchy and editorial rhythm RULE-01</h1>' \
    '<p>Spacing and density demonstrate wide and narrow composition, semantic color, readable measure, imagery and iconography boundaries, and a quiet but product-specific hierarchy. RULE-02 PAT-01</p>' \
    '<div class="grid"><section><h2>CTA and trust proof PAT-02</h2><p>The primary CTA remains low pressure while trust, practical constraints, provenance, price context, and support remain adjacent. RULE-03</p><button type="button">Primary CTA</button><p>Secondary support remains visually quieter.</p></section>' \
    '<section><h2>Evidence module</h2><p>Source, date, applicability, and limitations sit beside the claim.</p><p>Imagery uses a stable crop and informative alternative text.</p></section></div>' \
    '<form><h2>Form, validation, error and disclosure PAT-03</h2><p>Required fields and privacy purpose precede collection.</p><label>Email <input type="email" aria-describedby="error"></label><p id="error" role="alert">Error recovery preserves entered values, explains the problem, and restores focus. RULE-04</p><button type="submit">Continue</button><details><summary>Disclosure and FAQ</summary><p>Constraints remain available without losing context.</p></details></form>' \
    '<section><h2>Focus, disabled, loading and success states PAT-04</h2><p>Narrow behavior preserves reading order, touch targets, high contrast, reduced motion, recovery, and clear non-color cues. RULE-05</p><p>Loading keeps labels visible.</p><p>Success names the next action.</p><button disabled>Disabled state</button></section>' \
    '</main></body></html>' >"$root/design/interface-system-specimen.html"

  printf '%s\n' \
    '<!doctype html><html><head><meta name="viewport" content="width=device-width"><style>' \
    ':root { --ink:#14231c; --paper:#f5f0e6; --leaf:#315b4b; --sun:#c88242; } body { margin:0; font-family:Georgia,serif; color:var(--ink); background:var(--paper); }' \
    'main { max-width:82rem; margin:auto; padding:3rem; } .hero { display:grid; grid-template-columns:1.25fr .75fr; gap:4rem; align-items:end; } .proof { border-top:2px solid var(--leaf); padding-top:1rem; } .journey { display:grid; grid-template-columns:repeat(3,1fr); gap:1rem; } button { min-height:48px; background:var(--leaf); color:white; border:0; padding:0 1.25rem; } input { min-height:46px; }' \
    '@media (max-width:48rem) { main { padding:1.25rem; } .hero,.journey { grid-template-columns:1fr; gap:1.5rem; } } button:focus-visible,input:focus-visible,a:focus-visible { outline:3px solid var(--sun); outline-offset:3px; }' \
    '</style></head><body><main data-flow="FLOW-001" data-state="STATE-DEFAULT">' \
    '<header><nav aria-label="Primary"><a href="#journey">How it works</a> <a href="#enquire">Begin thoughtfully</a></nav></header>' \
    '<section class="hero"><article><p>A carefully bounded invitation</p><h1>Make a grounded decision with practical proof beside every promise</h1><p>This representative product screen turns the selected territory into a complete experience. It leads with the user outcome, shows evidence and limits before commitment, and keeps the next action calm, specific, and reversible.</p><button type="button">Explore the guided path</button></article><aside class="proof"><h2>What you can verify now</h2><p>Source, date, applicability, access needs, price context, and support ownership remain close to the claim they qualify.</p></aside></section>' \
    '<section id="journey" class="journey"><article><h2>Understand</h2><p>Compare realistic options and the consequences of each route.</p></article><article><h2>Prepare</h2><p>See constraints, permissions, timing, and recovery before acting.</p></article><article><h2>Continue</h2><p>Keep context through confirmation, support, and a clear next step.</p></article></section>' \
    '<section id="enquire"><h2>Start with one useful detail</h2><form><label>Email for your saved guide <input type="email" autocomplete="email"></label><p>We use this only to return your guide and will explain any later permission separately.</p><button type="submit">Save my considered path</button></form></section>' \
    '<footer><p>Questions and recovery support remain available without interrupting the main decision.</p></footer>' \
    '</main></body></html>' >"$root/design/product-screen.html"

  set_record "$root" PRODUCT.md 'Critical flow IDs' 'FLOW-001'
  set_record "$root" PRODUCT.md 'Required state IDs' 'STATE-DEFAULT, STATE-LOADING, STATE-ERROR, STATE-SUCCESS, STATE-RECOVERY'
  set_record "$root" PRODUCT.md 'Generated state IDs' 'STATE-DEFAULT, STATE-LOADING, STATE-ERROR, STATE-SUCCESS, STATE-RECOVERY'
  set_record "$root" PRODUCT.md 'Wide wireframe artifact' 'design/wireframe-wide.svg'
  set_record "$root" PRODUCT.md 'Wide wireframe viewport' '1440x1600'
  set_record "$root" PRODUCT.md 'Wide wireframe render artifact' 'design/wireframe-wide-render.png'
  wide_source_digest=$(test_file_digest "$root/design/wireframe-wide.svg")
  wide_render_digest=$(test_file_digest "$root/design/wireframe-wide-render.png")
  set_record "$root" PRODUCT.md 'Wide wireframe render binding' "source:design/wireframe-wide.svg | source_sha256:$wide_source_digest | render:design/wireframe-wide-render.png | render_sha256:$wide_render_digest | viewport:1440x1600 | tool:synthetic-validator-render-fixture | renderer_version:fixture-1.0 | captured_at:2026-07-10T12:10:00Z"
  set_record "$root" PRODUCT.md 'Narrow wireframe artifact' 'design/wireframe-narrow.svg'
  set_record "$root" PRODUCT.md 'Narrow wireframe viewport' '390x1800'
  set_record "$root" PRODUCT.md 'Narrow wireframe render artifact' 'design/wireframe-narrow-render.png'
  narrow_source_digest=$(test_file_digest "$root/design/wireframe-narrow.svg")
  narrow_render_digest=$(test_file_digest "$root/design/wireframe-narrow-render.png")
  set_record "$root" PRODUCT.md 'Narrow wireframe render binding' "source:design/wireframe-narrow.svg | source_sha256:$narrow_source_digest | render:design/wireframe-narrow-render.png | render_sha256:$narrow_render_digest | viewport:390x1800 | tool:synthetic-validator-render-fixture | renderer_version:fixture-1.0 | captured_at:2026-07-10T12:11:00Z"
  set_record "$root" PRODUCT.md 'Wireframed critical flows' 'FLOW-001 covers evidence, practical evaluation, disclosure, enquiry, confirmation, support, and recovery end to end.'
  set_record "$root" PRODUCT.md 'Wireframed meaningful states' 'STATE-DEFAULT, STATE-LOADING, STATE-ERROR, STATE-SUCCESS, and STATE-RECOVERY appear in both responsive artifacts.'
  set_record "$root" PRODUCT.md 'Constraint annotation coverage' 'ANN-DATA, ANN-LATENCY, ANN-PERMISSION, ANN-VALIDATION, ANN-FAILURE, ANN-RECOVERY, ANN-A11Y, and ANN-RESPONSIVE occur in both artifacts.'
  set_record "$root" PRODUCT.md 'Interface system artifact' 'design/interface-system.md'
  set_record "$root" PRODUCT.md 'Interface system specimen artifact' 'design/interface-system-specimen.html'
  set_record "$root" PRODUCT.md 'Interface system render artifact' 'design/interface-system-render.png'
  set_record "$root" PRODUCT.md 'Interface system narrow render artifact' 'design/interface-system-narrow-render.png'
  system_source_digest=$(test_file_digest "$root/design/interface-system-specimen.html")
  system_render_digest=$(test_file_digest "$root/design/interface-system-render.png")
  set_record "$root" PRODUCT.md 'Interface system render binding' "source:design/interface-system-specimen.html | source_sha256:$system_source_digest | render:design/interface-system-render.png | render_sha256:$system_render_digest | viewport:1440x1600 | tool:synthetic-validator-render-fixture | renderer_version:fixture-1.0 | captured_at:2026-07-10T12:12:00Z"
  system_narrow_render_digest=$(test_file_digest "$root/design/interface-system-narrow-render.png")
  set_record "$root" PRODUCT.md 'Interface system narrow render binding' "source:design/interface-system-specimen.html | source_sha256:$system_source_digest | render:design/interface-system-narrow-render.png | render_sha256:$system_narrow_render_digest | viewport:390x1800 | tool:synthetic-validator-render-fixture | renderer_version:fixture-1.0 | captured_at:2026-07-10T12:12:30Z"
  set_record "$root" PRODUCT.md 'Interface system research source IDs' 'SRC-006, SRC-007, SRC-008'
  set_record "$root" PRODUCT.md 'Core interface benchmark' 'SRC-006, SRC-007, SRC-008 and OBS-006, OBS-007, OBS-008 establish concrete typography, grid, density, trust, CTA, form, error, disclosure, state, and mobile rules.'
  set_record "$root" PRODUCT.md 'Visual direction parameters' 'Composition variance uses asymmetric evidence/action grouping; motion intensity is low and purposeful around feedback; visual density is moderate with constraints kept adjacent. Each is evidence-derived, cites SRC-006, SRC-007, and SRC-008, and records its rationale rather than using a preset.'
  set_record "$root" PRODUCT.md 'Structural fingerprint' 'A compact navigation opens into the primary decision and evidence frame, followed by a staggered region sequence that keeps constraints beside action, then a narrow recovery/support close. Responsive recomposition changes grouping, action order, and proof placement instead of shrinking a hero-card-CTA template.'
  set_record "$root" PRODUCT.md 'Locked visual system' 'The locked system defines semantic palette and accent footprint, type roles and scale, spacing, responsive grid and density, radii, borders and elevation, icon and imagery treatment, motion, navigation, component voice, tokens, meaningful state behavior, and narrow/wide responsive rules before screen expansion.'
  set_record "$root" PRODUCT.md 'Reference differences and anti-copy rules' 'DESIGN-AIRBNB, DESIGN-APPLE, and DESIGN-NIKE: adopt evidence hierarchy, adapt pacing into a product-specific recomposition, reject branded type, assets, navigation, commerce patterns, tokens, and recognizable structure; the anti-copy rule is to learn principles and not copy identity.'
  set_record "$root" PRODUCT.md 'Proof integrity and product-chrome audit' 'No fabricated metric, customer logo, testimonial, award, or endorsement appears; every proof statement is verified or labeled. No fake chrome, browser/device shell, fixture label, debug control, QA lab, state ID, or annotation is presented as product content.'
  set_record "$root" PRODUCT.md 'Generated visual comp evidence' 'none'
  set_record "$root" PRODUCT.md 'Representative product screen artifact' 'design/product-screen.html'
  set_record "$root" PRODUCT.md 'Representative wide render artifact' 'design/product-screen-wide-render.png'
  product_source_digest=$(test_file_digest "$root/design/product-screen.html")
  product_wide_digest=$(test_file_digest "$root/design/product-screen-wide-render.png")
  set_record "$root" PRODUCT.md 'Representative wide render binding' "source:design/product-screen.html | source_sha256:$product_source_digest | render:design/product-screen-wide-render.png | render_sha256:$product_wide_digest | viewport:1440x1600 | tool:synthetic-product-browser-render | renderer_version:fixture-1.0 | captured_at:2026-07-10T12:13:00Z"
  set_record "$root" PRODUCT.md 'Representative narrow render artifact' 'design/product-screen-narrow-render.png'
  product_narrow_digest=$(test_file_digest "$root/design/product-screen-narrow-render.png")
  set_record "$root" PRODUCT.md 'Representative narrow render binding' "source:design/product-screen.html | source_sha256:$product_source_digest | render:design/product-screen-narrow-render.png | render_sha256:$product_narrow_digest | viewport:390x1800 | tool:synthetic-product-browser-render | renderer_version:fixture-1.0 | captured_at:2026-07-10T12:14:00Z"
}

test_design_package_digest() {
  root=$1
  while IFS='|' read -r label path; do
    printf '%s:%s\n' "$label" "$(test_file_digest "$root/$path")"
  done <<'EOF' | LC_ALL=C sort -u | test_stream_digest
Wide wireframe artifact|design/wireframe-wide.svg
Wide wireframe render artifact|design/wireframe-wide-render.png
Narrow wireframe artifact|design/wireframe-narrow.svg
Narrow wireframe render artifact|design/wireframe-narrow-render.png
Interface system artifact|design/interface-system.md
Interface system specimen artifact|design/interface-system-specimen.html
Interface system render artifact|design/interface-system-render.png
Interface system narrow render artifact|design/interface-system-narrow-render.png
Representative product screen artifact|design/product-screen.html
Representative wide render artifact|design/product-screen-wide-render.png
Representative narrow render artifact|design/product-screen-narrow-render.png
EOF
}

write_first_pass_package_manifest() {
  root=$1
  manifest="$root/design/first-pass-package.md"
  printf '%s\n' \
    '# Archived first-pass design package' \
    '' \
    'This immutable snapshot records the exact eleven substantive artifacts inspected by the first autonomous critic before maker revision. Every source remains inspectable and every PNG remains a decoded, nonblank capture at its declared viewport. Render rows bind the archived source role and digest, viewport, tool, renderer version, and capture timestamp. Source-only rows mark render metadata not applicable. The final package remains in canonical design paths; validation recomputes every digest and binds this manifest metadata into the reviewed package.' \
    '' \
    '| Package role | Archived path | SHA-256 | Source role | Source SHA-256 | Viewport | Tool | Renderer version | Captured at |' \
    '|---|---|---|---|---|---|---|---|---|' >"$manifest"
  while IFS='|' read -r label snapshot source_role source_path viewport tool version captured; do
    source_digest=not_applicable
    if test "$source_path" != not_applicable; then
      source_digest=$(test_file_digest "$root/$source_path")
    fi
    printf '| %s | %s | %s | %s | %s | %s | %s | %s | %s |\n' \
      "$label" "$snapshot" "$(test_file_digest "$root/$snapshot")" "$source_role" \
      "$source_digest" "$viewport" "$tool" "$version" "$captured" >>"$manifest"
  done <<'EOF'
Wide wireframe artifact|design/first-pass/wireframe-wide.svg|not_applicable|not_applicable|not_applicable|not_applicable|not_applicable|not_applicable
Wide wireframe render artifact|design/first-pass/wireframe-wide-render.png|Wide wireframe artifact|design/first-pass/wireframe-wide.svg|1440x1600|synthetic-validator-render-fixture|fixture-1.0|2026-07-10T11:40:00Z
Narrow wireframe artifact|design/first-pass/wireframe-narrow.svg|not_applicable|not_applicable|not_applicable|not_applicable|not_applicable|not_applicable
Narrow wireframe render artifact|design/first-pass/wireframe-narrow-render.png|Narrow wireframe artifact|design/first-pass/wireframe-narrow.svg|390x1800|synthetic-validator-render-fixture|fixture-1.0|2026-07-10T11:41:00Z
Interface system artifact|design/first-pass/interface-system.md|not_applicable|not_applicable|not_applicable|not_applicable|not_applicable|not_applicable
Interface system specimen artifact|design/first-pass/interface-system-specimen.html|not_applicable|not_applicable|not_applicable|not_applicable|not_applicable|not_applicable
Interface system render artifact|design/first-pass/interface-system-render.png|Interface system specimen artifact|design/first-pass/interface-system-specimen.html|1440x1600|synthetic-validator-render-fixture|fixture-1.0|2026-07-10T11:42:00Z
Interface system narrow render artifact|design/first-pass/interface-system-narrow-render.png|Interface system specimen artifact|design/first-pass/interface-system-specimen.html|390x1800|synthetic-validator-render-fixture|fixture-1.0|2026-07-10T11:43:00Z
Representative product screen artifact|design/first-pass/product-screen.html|not_applicable|not_applicable|not_applicable|not_applicable|not_applicable|not_applicable
Representative wide render artifact|design/first-pass/product-screen-wide-render.png|Representative product screen artifact|design/first-pass/product-screen.html|1440x1600|synthetic-product-browser-render|fixture-1.0|2026-07-10T11:44:00Z
Representative narrow render artifact|design/first-pass/product-screen-narrow-render.png|Representative product screen artifact|design/first-pass/product-screen.html|390x1800|synthetic-product-browser-render|fixture-1.0|2026-07-10T11:45:00Z
EOF
}

create_first_pass_package() {
  root=$1
  mkdir -p "$root/design/first-pass"
  while IFS='|' read -r label path; do
    snapshot="design/first-pass/$(basename "$path")"
    cp "$root/$path" "$root/$snapshot"
  done <<'EOF'
Wide wireframe artifact|design/wireframe-wide.svg
Wide wireframe render artifact|design/wireframe-wide-render.png
Narrow wireframe artifact|design/wireframe-narrow.svg
Narrow wireframe render artifact|design/wireframe-narrow-render.png
Interface system artifact|design/interface-system.md
Interface system specimen artifact|design/interface-system-specimen.html
Interface system render artifact|design/interface-system-render.png
Interface system narrow render artifact|design/interface-system-narrow-render.png
Representative product screen artifact|design/product-screen.html
Representative wide render artifact|design/product-screen-wide-render.png
Representative narrow render artifact|design/product-screen-narrow-render.png
EOF
  first_screen="$root/design/first-pass/product-screen.html"
  temporary="$first_screen.next"
  awk '
    /<section class="hero">/ {
      gsub(/Make a grounded decision with practical proof beside every promise/, "A generic product page with interchangeable panels")
    }
    { print }
  ' "$first_screen" >"$temporary"
  mv "$temporary" "$first_screen"
  node "$IMAGE_EVIDENCE" generate "$root/design/first-pass/wireframe-wide-render.png" \
    1440 1600 'first-pass-wireframe-wide-render'
  node "$IMAGE_EVIDENCE" generate "$root/design/first-pass/wireframe-narrow-render.png" \
    390 1800 'first-pass-wireframe-narrow-render'
  node "$IMAGE_EVIDENCE" generate "$root/design/first-pass/interface-system-render.png" \
    1440 1600 'first-pass-interface-system-wide-render'
  node "$IMAGE_EVIDENCE" generate "$root/design/first-pass/interface-system-narrow-render.png" \
    390 1800 'first-pass-interface-system-narrow-render'
  node "$IMAGE_EVIDENCE" generate "$root/design/first-pass/product-screen-wide-render.png" \
    1440 1600 'first-pass-product-screen-wide-render'
  node "$IMAGE_EVIDENCE" generate "$root/design/first-pass/product-screen-narrow-render.png" \
    390 1800 'first-pass-product-screen-narrow-render'
  write_first_pass_package_manifest "$root"
}

test_first_pass_package_digest() {
  root=$1
  {
    printf 'first-pass-manifest:%s\n' \
      "$(test_file_digest "$root/design/first-pass-package.md")"
    awk -F'|' '
      function trim(value) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", value); return value }
      /^[[:space:]]*\|/ {
        role=trim($2)
        if (role != "" && role != "Package role" && role !~ /^-+$/) {
          print role "|" trim($3) "|" trim($5) "|" trim($6) "|" trim($7) "|" \
            trim($8) "|" trim($9) "|" trim($10)
        }
      }
    ' "$root/design/first-pass-package.md" | \
      while IFS='|' read -r label path source_role source_digest viewport tool version captured; do
        printf '%s|path:%s|sha256:%s|source-role:%s|source-sha256:%s|viewport:%s|tool:%s|renderer-version:%s|captured-at:%s\n' \
          "$label" "$path" "$(test_file_digest "$root/$path")" "$source_role" \
          "$source_digest" "$viewport" "$tool" "$version" "$captured"
      done
  } | LC_ALL=C sort -u | test_stream_digest
}

test_design_review_package_digest() {
  root=$1
  artifact_digest=$2
  printf '%s:%s\n' \
    'design-artifacts' "$artifact_digest" \
    'research-record' "$(test_file_digest "$root/RESEARCH.md")" \
    'source-register' "$(test_file_digest "$root/SOURCES.yaml")" \
    'design-corpus' "$(test_file_digest "$SKILL_DIR/../product-research/references/design-md-corpus.md")" \
    'design-corpus-digests' "$(test_file_digest "$SKILL_DIR/../product-research/references/design-md-corpus.sha256")" \
    'product-design-skill' "$(test_file_digest "$SKILL_DIR/../product-design/SKILL.md")" \
    'visual-reasoning' "$(test_file_digest "$SKILL_DIR/../product-design/references/visual-and-component-reasoning.md")" \
    'structural-quality' "$(test_file_digest "$SKILL_DIR/../product-design/references/structural-quality.md")" \
    | LC_ALL=C sort -u | test_stream_digest
}

test_content_block_digest() {
  root=$1
  file=$2
  id=$3
  awk -v start="<!-- kaari-content:$id:start -->" -v end="<!-- kaari-content:$id:end -->" '
    $0 == start { inside=1; found=1; next }
    $0 == end && inside { closed=1; exit }
    inside { print }
    END { if (!found || !closed) exit 2 }
  ' "$root/$file" | test_stream_digest
}

test_implementation_tree_digest() {
  root=$1
  find "$root/product" -type f -print | LC_ALL=C sort | while IFS= read -r file; do
    relative=${file#"$root/"}
    printf '%s:%s\n' "$relative" "$(test_file_digest "$file")"
  done | test_stream_digest
}

test_checkpoint_package_digest() {
  root=$1
  checkpoint=$2
  case "$checkpoint" in
    research_synthesis_critique)
      printf '%s:%s\n' \
        RESEARCH.md "$(test_file_digest "$root/RESEARCH.md")" \
        SOURCES.yaml "$(test_file_digest "$root/SOURCES.yaml")" \
        product-research-skill "$(test_file_digest "$SKILL_DIR/../product-research/SKILL.md")" \
        design-corpus "$(test_file_digest "$SKILL_DIR/../product-research/references/design-md-corpus.md")" \
        design-corpus-digests "$(test_file_digest "$SKILL_DIR/../product-research/references/design-md-corpus.sha256")" \
        | LC_ALL=C sort -u | test_stream_digest
      ;;
    assumption_challenge)
      printf '%s:%s\n' \
        feature-intent "$(test_content_block_digest "$root" PRODUCT.md feature_intent)" \
        context-memory "$(test_content_block_digest "$root" PRODUCT.md context_memory)" \
        ux-model "$(test_content_block_digest "$root" PRODUCT.md ux_model)" \
        research "$(test_file_digest "$root/RESEARCH.md")" \
        sources "$(test_file_digest "$root/SOURCES.yaml")" \
        assumption-reference "$(test_file_digest "$SKILL_DIR/../product-design/references/assumption-challenge.md")" \
        | LC_ALL=C sort -u | test_stream_digest
      ;;
    accessibility)
      printf '%s:%s\n' \
        design-review "$(test_design_review_package_digest "$root" "$(test_design_package_digest "$root")")" \
        components "$(test_content_block_digest "$root" PRODUCT.md component_reasoning)" \
        states "$(test_content_block_digest "$root" PRODUCT.md state_generation)" \
        accessibility-reference "$(test_file_digest "$SKILL_DIR/../product-design/references/accessibility-review.md")" \
        | LC_ALL=C sort -u | test_stream_digest
      ;;
    review_and_evaluation)
      printf '%s:%s\n' \
        implementation "$(test_implementation_tree_digest "$root")" \
        implementation-verification "$(test_content_block_digest "$root" PRODUCT.md implementation_verification)" \
        deployment-plan "$(test_content_block_digest "$root" PRODUCT.md deployment_planning)" \
        design-review "$(test_design_review_package_digest "$root" "$(test_design_package_digest "$root")")" \
        evaluation-reference "$(test_file_digest "$SKILL_DIR/../product-review/references/evaluation.md")" \
        | LC_ALL=C sort -u | test_stream_digest
      ;;
    release_decision)
      printf '%s:%s\n' \
        evaluation-package "$(test_checkpoint_package_digest "$root" review_and_evaluation)" \
        evaluation-result "$(test_content_block_digest "$root" REVIEW.md review_and_evaluation)" \
        release-reference "$(test_file_digest "$SKILL_DIR/../product-review/references/release.md")" \
        | LC_ALL=C sort -u | test_stream_digest
      ;;
    *) fail_test "unknown checkpoint package: $checkpoint" ;;
  esac
}

prepare_design_gate() {
  root=$1
  mode=$2
  case "$mode" in
    human_gated)
      set_field "$root" design_readiness_gate approved
      set_field "$root" design_readiness_decision_ref PRODUCT.md#11-design-readiness-decision
      set_field "$root" design_readiness_decision_authority named_human
      set_field "$root" design_readiness_decision_actor human-product-owner
      set_field "$root" design_readiness_critic_review not_applicable
      set_record "$root" PRODUCT.md 'Design readiness authority' named_human
      set_record "$root" PRODUCT.md 'Design readiness actor' human-product-owner
      set_record "$root" PRODUCT.md 'Design readiness owner' human-product-owner
      set_record "$root" PRODUCT.md 'Design readiness artifact scope' 'design/wireframe-wide.svg, design/wireframe-wide-render.png, design/wireframe-narrow.svg, design/wireframe-narrow-render.png, design/interface-system.md, design/interface-system-specimen.html, design/interface-system-render.png, design/interface-system-narrow-render.png, design/product-screen.html, design/product-screen-wide-render.png, design/product-screen-narrow-render.png'
      set_record "$root" PRODUCT.md 'Design readiness source scope' 'SRC-006, SRC-007, SRC-008'
      set_record "$root" PRODUCT.md 'Design readiness rationale' 'The named owner reviewed the exact evidence-backed wide, narrow, specification, and rendered specimen package and found it sufficiently product-specific to continue.'
      set_record "$root" PRODUCT.md 'Design readiness timestamp' '2026-07-10T12:20:00Z'
      replace_marker "$root" PRODUCT.md '<!-- kaari-decision:design_readiness ' \
        '<!-- kaari-decision:design_readiness authority:named_human status:approved by:human-product-owner -->'
      ;;
    autonomous)
      set_field "$root" design_readiness_gate passed
      set_field "$root" design_readiness_decision_ref REVIEW.md#design-readiness-critique
      set_field "$root" design_readiness_decision_authority independent_critic
      set_field "$root" design_readiness_decision_actor critic-1
      set_field "$root" design_readiness_critic_review passed
      create_first_pass_package "$root"
      # These synthetic raster copies exercise validator binding only. Real autonomous runs
      # must satisfy product-critic.md by rerendering the exact sources in a browser.
      cp "$root/design/wireframe-wide-render.png" "$root/design/critic-wireframe-wide-render.png"
      cp "$root/design/wireframe-narrow-render.png" "$root/design/critic-wireframe-narrow-render.png"
      cp "$root/design/interface-system-render.png" "$root/design/critic-interface-system-render.png"
      cp "$root/design/interface-system-narrow-render.png" "$root/design/critic-interface-system-narrow-render.png"
      cp "$root/design/product-screen-wide-render.png" "$root/design/critic-product-screen-wide-render.png"
      cp "$root/design/product-screen-narrow-render.png" "$root/design/critic-product-screen-narrow-render.png"
      set_record "$root" REVIEW.md 'Reviewed wireframe artifacts' 'design/wireframe-wide.svg, design/wireframe-narrow.svg'
      set_record "$root" REVIEW.md 'Reviewed wireframe render artifacts' 'design/wireframe-wide-render.png, design/wireframe-narrow-render.png'
      set_record "$root" REVIEW.md 'Reviewed interface system artifact' 'design/interface-system.md'
      set_record "$root" REVIEW.md 'Reviewed interface system specimen' 'design/interface-system-specimen.html'
      set_record "$root" REVIEW.md 'Reviewed interface system render' 'design/interface-system-render.png'
      set_record "$root" REVIEW.md 'Reviewed interface system narrow render' 'design/interface-system-narrow-render.png'
      set_record "$root" REVIEW.md 'Reviewed representative screen artifact' 'design/product-screen.html'
      set_record "$root" REVIEW.md 'Reviewed representative render artifacts' 'design/product-screen-wide-render.png, design/product-screen-narrow-render.png'
      set_record "$root" REVIEW.md 'Independent wide render artifact' 'design/critic-wireframe-wide-render.png'
      critic_wide_source_digest=$(test_file_digest "$root/design/wireframe-wide.svg")
      critic_wide_render_digest=$(test_file_digest "$root/design/critic-wireframe-wide-render.png")
      set_record "$root" REVIEW.md 'Independent wide render binding' "source:design/wireframe-wide.svg | source_sha256:$critic_wide_source_digest | render:design/critic-wireframe-wide-render.png | render_sha256:$critic_wide_render_digest | viewport:1440x1600 | tool:critic-browser-rerender | renderer_version:fixture-critic-1.0 | captured_at:2026-07-10T12:30:00Z"
      set_record "$root" REVIEW.md 'Independent narrow render artifact' 'design/critic-wireframe-narrow-render.png'
      critic_narrow_source_digest=$(test_file_digest "$root/design/wireframe-narrow.svg")
      critic_narrow_render_digest=$(test_file_digest "$root/design/critic-wireframe-narrow-render.png")
      set_record "$root" REVIEW.md 'Independent narrow render binding' "source:design/wireframe-narrow.svg | source_sha256:$critic_narrow_source_digest | render:design/critic-wireframe-narrow-render.png | render_sha256:$critic_narrow_render_digest | viewport:390x1800 | tool:critic-browser-rerender | renderer_version:fixture-critic-1.0 | captured_at:2026-07-10T12:31:00Z"
      set_record "$root" REVIEW.md 'Independent interface render artifact' 'design/critic-interface-system-render.png'
      critic_system_source_digest=$(test_file_digest "$root/design/interface-system-specimen.html")
      critic_system_render_digest=$(test_file_digest "$root/design/critic-interface-system-render.png")
      set_record "$root" REVIEW.md 'Independent interface render binding' "source:design/interface-system-specimen.html | source_sha256:$critic_system_source_digest | render:design/critic-interface-system-render.png | render_sha256:$critic_system_render_digest | viewport:1440x1600 | tool:critic-browser-rerender | renderer_version:fixture-critic-1.0 | captured_at:2026-07-10T12:32:00Z"
      set_record "$root" REVIEW.md 'Independent interface narrow render artifact' 'design/critic-interface-system-narrow-render.png'
      critic_system_narrow_render_digest=$(test_file_digest "$root/design/critic-interface-system-narrow-render.png")
      set_record "$root" REVIEW.md 'Independent interface narrow render binding' "source:design/interface-system-specimen.html | source_sha256:$critic_system_source_digest | render:design/critic-interface-system-narrow-render.png | render_sha256:$critic_system_narrow_render_digest | viewport:390x1800 | tool:critic-browser-rerender | renderer_version:fixture-critic-1.0 | captured_at:2026-07-10T12:32:30Z"
      set_record "$root" REVIEW.md 'Independent representative wide render artifact' 'design/critic-product-screen-wide-render.png'
      critic_product_source_digest=$(test_file_digest "$root/design/product-screen.html")
      critic_product_wide_digest=$(test_file_digest "$root/design/critic-product-screen-wide-render.png")
      set_record "$root" REVIEW.md 'Independent representative wide render binding' "source:design/product-screen.html | source_sha256:$critic_product_source_digest | render:design/critic-product-screen-wide-render.png | render_sha256:$critic_product_wide_digest | viewport:1440x1600 | tool:critic-browser-rerender | renderer_version:fixture-critic-1.0 | captured_at:2026-07-10T12:33:00Z"
      set_record "$root" REVIEW.md 'Independent representative narrow render artifact' 'design/critic-product-screen-narrow-render.png'
      critic_product_narrow_digest=$(test_file_digest "$root/design/critic-product-screen-narrow-render.png")
      set_record "$root" REVIEW.md 'Independent representative narrow render binding' "source:design/product-screen.html | source_sha256:$critic_product_source_digest | render:design/critic-product-screen-narrow-render.png | render_sha256:$critic_product_narrow_digest | viewport:390x1800 | tool:critic-browser-rerender | renderer_version:fixture-critic-1.0 | captured_at:2026-07-10T12:34:00Z"
      set_record "$root" REVIEW.md 'Independent render tool/command' 'critic browser open each exact source at each viewport and save fresh screenshot captures'
      set_record "$root" REVIEW.md 'Independent render comparison' 'Fresh design/critic-wireframe-wide-render.png, design/critic-wireframe-narrow-render.png, design/critic-interface-system-render.png, design/critic-interface-system-narrow-render.png, design/critic-product-screen-wide-render.png, and design/critic-product-screen-narrow-render.png were compared with maker evidence; no blank output, stale preview, mismatch, clipped state, hidden primitive, or generic substitution remained.'
      set_record "$root" REVIEW.md 'Research source coverage' 'SRC-006, SRC-007, SRC-008'
      set_record "$root" REVIEW.md 'Research observation coverage' 'OBS-006, OBS-007, OBS-008'
      set_record "$root" REVIEW.md 'Generic relabel challenge' 'The generic relabel test failed because removing the product evidence, enquiry constraints, and recovery sequence leaves an incoherent generic card page rather than the recorded FLOW-001.'
      set_record "$root" REVIEW.md 'Wide/narrow structural comparison' 'The wide artifact groups proof and action in paired regions, while the narrow artifact sequences evidence, disclosure, form, error, success, and recovery without losing FLOW-001 context.'
      set_record "$root" REVIEW.md 'Wireframe render inspection' 'The critic opened design/wireframe-wide.svg and design/wireframe-wide-render.png at 1440x1600, then design/wireframe-narrow.svg and design/wireframe-narrow-render.png at 390x1800, confirming that numbered regions, state frames, and constraints are visible.'
      set_record "$root" REVIEW.md 'Core-pattern coverage' 'The review exercised CTA hierarchy, trust proof, form input, validation error, disclosure return, loading state, success state, and recovery behavior against the source-backed system rules.'
      set_record "$root" REVIEW.md 'Rendered specimen inspection' 'The critic opened design/interface-system-specimen.html with design/interface-system-render.png and design/interface-system-narrow-render.png, then compared fresh design/critic-interface-system-render.png and design/critic-interface-system-narrow-render.png at their exact viewports while inspecting hierarchy, semantic color, keyboard focus, form errors, disclosure, trust, and reduced-motion behavior.'
      set_record "$root" REVIEW.md 'Representative screen inspection' 'The critic opened design/product-screen.html with design/product-screen-wide-render.png and design/product-screen-narrow-render.png, then independently compared design/critic-product-screen-wide-render.png and design/critic-product-screen-narrow-render.png for workflow hierarchy, product voice, content wrapping, reflow, and action priority.'
      set_record "$root" REVIEW.md 'Structural fingerprint audit' 'At the product-screen hero and region sequence location, the structure and fingerprint avoid an equal card row, generic CTA, and detached footer; responsive recomposition remains product-specific. No single-brand imitation remained. Finding: none after correction. Acceptance: rerender both viewports and repeat the relabel test.'
      set_record "$root" REVIEW.md 'Honest copy and proof audit' 'At every proof and action location, no fabricated metric, customer logo, or testimonial was found; limitations remain adjacent. Finding: none after copy correction. Acceptance: compare all visible proof to SOURCES.yaml and reject any unsupported claim.'
      set_record "$root" REVIEW.md 'Token lock and fake-chrome audit' 'At the specimen and representative-screen location, palette, typography, spacing, and component tokens remain locked. No fake chrome, browser/device shell, fixture label, debug control, or QA lab remains. Finding: none after correction. Acceptance: inspect source and fresh renders for new tokens or scaffolding.'
      first_design_digest=$(test_design_review_package_digest "$root" \
        "$(test_first_pass_package_digest "$root")")
      final_design_digest=$(test_design_review_package_digest "$root" \
        "$(test_design_package_digest "$root")")
      set_record "$root" REVIEW.md 'First-pass critic receipt ID' 'CRIT-011-FIRST'
      set_record "$root" REVIEW.md 'First-pass design package manifest artifact' 'design/first-pass-package.md'
      set_record "$root" REVIEW.md 'First-pass design package SHA-256' "$first_design_digest"
      set_record "$root" REVIEW.md 'First-pass finding IDs' 'FND-DESIGN-001'
      set_record "$root" REVIEW.md 'First-pass outcome' 'changes_required'
      set_record "$root" REVIEW.md 'Revision evidence' 'FND-DESIGN-001 was resolved by replacing a repetitive generic panel rhythm with an editorial evidence-to-action composition, clarifying the product promise, strengthening typographic contrast, and preserving a deliberate narrow-screen sequence.'
      set_record "$root" REVIEW.md 'Resolved revision finding IDs' 'FND-DESIGN-001'
      set_record "$root" REVIEW.md 'Recheck critic receipt ID' 'CRIT-011-RECHECK'
      set_record "$root" REVIEW.md 'Final design package SHA-256' "$final_design_digest"
      set_record "$root" REVIEW.md 'Hierarchy quality score' '4/5 - The product-screen hero, evidence rail, journey sequence, and enquiry action form a clear visible priority at both recorded viewports.'
      set_record "$root" REVIEW.md 'Composition and rhythm quality score' '4/5 - Alternating editorial and proof regions create intentional pacing, while the narrow render preserves grouping without a repetitive card wall.'
      set_record "$root" REVIEW.md 'Typography quality score' '4/5 - Display, section, body, metadata, and action styles create visible contrast with controlled measure and wrapping in wide and narrow captures.'
      set_record "$root" REVIEW.md 'Distinctiveness quality score' '4/5 - Evidence adjacency, considered-path language, and the asymmetric proof composition fail the generic relabel challenge visibly.'
      set_record "$root" REVIEW.md 'Emotional and product fit quality score' '4/5 - Warm material color, calm spacing, and low-pressure action language support a thoughtful decision product without obscuring practical constraints.'
      set_record "$root" REVIEW.md 'Content voice quality score' '4/5 - Headings and actions speak in concrete user outcomes, while trust, limitations, and recovery remain concise and product-appropriate.'
      set_record "$root" REVIEW.md 'Imagery or data-visualization fitness score' '4/5 - The evidence rail and reserved media logic fit the product need; the interface avoids decorative charts or stock imagery without a decision role.'
      set_record "$root" REVIEW.md 'Responsive craft quality score' '4/5 - The narrow capture reorders proof, journey, and enquiry deliberately with legible wrapping, retained focus order, and no squeezed desktop grid.'
      add_critic_receipt "$root" CRIT-011-FIRST design_readiness_first_pass critic-task-011-first \
        "$first_design_digest" changes_required 2026-07-10T12:00:00Z 2026-07-10T12:01:00Z
      add_critic_receipt "$root" CRIT-011-RECHECK design_readiness_recheck critic-task-011-recheck \
        "$final_design_digest" passed 2026-07-10T12:10:00Z 2026-07-10T12:11:00Z
      set_record "$root" REVIEW.md 'Finding recheck evidence' 'FND-DESIGN-001 is closed in the revised source-bound package; the fresh recheck reran structural, rendering, product-specificity, quality-score, and responsive inspections with no open severe finding.'
      set_record "$root" REVIEW.md 'Critical and major finding IDs' 'none'
      set_record "$root" REVIEW.md 'Review outcome' 'passed'
      set_record "$root" REVIEW.md 'Review timestamp' '2026-07-10T12:20:00Z'
      replace_marker "$root" REVIEW.md '<!-- kaari-checkpoint:design_readiness_critique ' \
        '<!-- kaari-checkpoint:design_readiness_critique status:complete by:critic-1 -->'
      fill_content "$root" REVIEW.md design_readiness_critique
      ;;
  esac
}

prepare_technical_decision() {
  root=$1
  mode=$2
  set_field "$root" technical_decision_ref PRODUCT.md#16a-technical-environment-decision
  set_record "$root" PRODUCT.md 'Technical gate owner' 'human-technical-owner'
  set_record "$root" PRODUCT.md 'Technical gate scope' 'static fixture product environment and local verification'
  set_record "$root" PRODUCT.md 'Technical gate rationale' 'The selected environment satisfies the recorded interaction, accessibility, verification, and non-production constraints.'
  set_record "$root" PRODUCT.md 'Technical gate timestamp' '2026-07-10T12:30:00Z'
  case "$mode" in
    human_gated)
      set_field "$root" technical_gate approved
      set_field "$root" technical_decision_authority named_human
      set_field "$root" technical_decision_actor human-technical-owner
      set_record "$root" PRODUCT.md 'Technical gate authority' named_human
      set_record "$root" PRODUCT.md 'Technical gate actor' human-technical-owner
      replace_marker "$root" PRODUCT.md '<!-- kaari-decision:technical ' \
        '<!-- kaari-decision:technical authority:named_human status:approved by:human-technical-owner -->'
      ;;
    autonomous)
      set_field "$root" technical_gate selected_for_run
      set_field "$root" technical_decision_authority delegated_autonomy
      set_field "$root" technical_decision_actor maker-1
      set_record "$root" PRODUCT.md 'Technical gate authority' delegated_autonomy
      set_record "$root" PRODUCT.md 'Technical gate actor' maker-1
      replace_marker "$root" PRODUCT.md '<!-- kaari-decision:technical ' \
        '<!-- kaari-decision:technical authority:delegated_autonomy status:selected_for_run by:maker-1 -->'
      ;;
  esac
}

prepare_release() {
  root=$1
  mode=$2
  set_field "$root" release_decision_ref REVIEW.md#19-release-decision
  set_record "$root" REVIEW.md 'Release gate scope' 'the exact isolated fixture build and recorded verification evidence'
  set_record "$root" REVIEW.md 'Release gate rationale' 'Independent evaluation passed for the recorded scope with no production deployment performed by the harness.'
  set_record "$root" REVIEW.md 'Release gate timestamp' '2026-07-10T13:00:00Z'
  set_record "$root" REVIEW.md 'Release critic receipt ID' 'CRIT-019'
  add_critic_receipt "$root" CRIT-019 release_decision critic-task-019 \
    "$(test_checkpoint_package_digest "$root" release_decision)"
  case "$mode" in
    human_gated)
      set_field "$root" release_gate ready
      set_field "$root" release_decision_authority named_human
      set_field "$root" release_decision_actor human-release-owner
      set_record "$root" REVIEW.md 'Release gate authority' named_human
      set_record "$root" REVIEW.md 'Release gate actor' human-release-owner
      set_record "$root" REVIEW.md 'Release gate owner' human-release-owner
      replace_marker "$root" REVIEW.md '<!-- kaari-decision:release ' \
        '<!-- kaari-decision:release authority:named_human status:ready by:human-release-owner -->'
      ;;
    autonomous)
      set_field "$root" release_gate non_production_only
      set_field "$root" release_decision_authority autonomy_policy
      set_field "$root" release_decision_actor critic-1
      set_record "$root" REVIEW.md 'Release gate authority' autonomy_policy
      set_record "$root" REVIEW.md 'Release gate actor' critic-1
      set_record "$root" REVIEW.md 'Release gate owner' human-release-owner
      replace_marker "$root" REVIEW.md '<!-- kaari-decision:release ' \
        '<!-- kaari-decision:release authority:autonomy_policy status:non_production_only by:critic-1 -->'
      ;;
  esac
}

prepare_complete() {
  root=$1
  mode=$2
  write_progress "$root" 19 19 "$mode"
  mark_prefix "$root" 19
  complete_research "$root"
  prepare_research_decision "$root" "$mode"
  create_design_artifacts "$root"
  prepare_design_gate "$root" "$mode"
  set_field "$root" assumption_review passed
  set_field "$root" accessibility_review passed
  set_field "$root" independent_evaluation passed
  set_record "$root" REVIEW.md 'Assumption critic receipt ID' 'CRIT-007'
  add_critic_receipt "$root" CRIT-007 assumption_challenge critic-task-007 \
    "$(test_checkpoint_package_digest "$root" assumption_challenge)"
  set_record "$root" REVIEW.md 'Accessibility critic receipt ID' 'CRIT-014'
  add_critic_receipt "$root" CRIT-014 accessibility critic-task-014 \
    "$(test_checkpoint_package_digest "$root" accessibility)"
  prepare_technical_decision "$root" "$mode"
  set_field "$root" implementation_verification passed
  set_field "$root" implementation_verification_ref PRODUCT.md#16b-implementation-and-verification
  fill_content "$root" PRODUCT.md implementation_verification
  mkdir -p "$root/product"
  printf '%s\n' \
    '<!doctype html><html><head><meta name="viewport" content="width=device-width"><title>Considered path</title></head><body>' \
    '<main><h1>Make a grounded choice with practical proof nearby</h1><p>This working experience presents transparent constraints before a bounded enquiry and keeps support available throughout the decision.</p>' \
    '<form><label>Email <input type="email" required aria-describedby="help error"></label><p id="help">Used only to return your saved guide.</p><p id="error" role="alert">Enter a valid address; your value remains available for recovery.</p><button type="submit">Save my considered path</button></form>' \
    '<section aria-live="polite"><h2>Continuity when conditions change</h2><p>Loading, empty, error, success, and recovery experiences preserve context and expose a useful retry or next action.</p></section>' \
    '<section hidden aria-hidden="true"><h2>Legitimate inactive dialog state</h2><p>This child state is intentionally absent from the current accessibility tree.</p></section>' \
    '</main></body></html>' >"$root/product/index.html"
  set_record "$root" PRODUCT.md 'Implementation entry artifact' 'product/index.html'
  set_record "$root" PRODUCT.md 'Verification commands and results' 'Static parse, source-register validation, flow validation, state-fixture checks, and local smoke command all exited 0 and passed for this bounded fixture.'
  set_record "$root" PRODUCT.md 'Verified behavior and state IDs' 'FLOW-001; STATE-DEFAULT, STATE-LOADING, STATE-ERROR, STATE-SUCCESS, STATE-RECOVERY'
  set_record "$root" PRODUCT.md 'Responsive verification evidence' 'Wide behavior at 1440x1600 and narrow behavior at 390x1800 were inspected; hierarchy, form order, disclosure return, and recovery remained continuous.'
  set_record "$root" PRODUCT.md 'Accessibility verification evidence' 'Keyboard traversal, visible focus, programmatic labels, alert semantics, contrast, zoom/reflow, touch targets, and reduced-motion behavior passed the fixture inspection.'
  set_record "$root" PRODUCT.md 'Design fidelity verification evidence' 'The running slice was compared with the approved step-11 wide and narrow captures: structure, typography, spacing, density, component language, section rhythm, semantic tokens, and responsive recomposition match the locked system; no material drift remains.'
  set_record "$root" PRODUCT.md 'Build and static-analysis result' 'passed'
  set_record "$root" PRODUCT.md 'Open implementation findings' 'none'
  set_record "$root" REVIEW.md 'Running product artifact' 'product/index.html'
  set_record "$root" REVIEW.md 'Evaluation commands and results' 'The independent critic reran static validation, source and flow checks, markup inspection, state coverage, and local smoke checks; every scoped command passed with exit 0.'
  set_record "$root" REVIEW.md 'Evaluated behavior and state IDs' 'FLOW-001; STATE-DEFAULT, STATE-LOADING, STATE-ERROR, STATE-SUCCESS, STATE-RECOVERY'
  set_record "$root" REVIEW.md 'Evaluation critic receipt ID' 'CRIT-018'
  add_critic_receipt "$root" CRIT-018 review_and_evaluation critic-task-018 \
    "$(test_checkpoint_package_digest "$root" review_and_evaluation)"
  set_record "$root" REVIEW.md 'Evaluated viewports' '320, 390, 768, 1440'
  for viewport_width in 320 390 768 1440; do
    node "$IMAGE_EVIDENCE" generate "$root/design/evaluation-$viewport_width.png" \
      "$viewport_width" 2000 "independent-full-page-$viewport_width-layout"
  done
  set_record "$root" REVIEW.md 'Full-page browser capture artifacts' 'design/evaluation-320.png, design/evaluation-390.png, design/evaluation-768.png, design/evaluation-1440.png'
  set_record "$root" REVIEW.md 'DOM overflow and overlap evidence' 'At 320, 390, 768, and 1440 CSS pixels the browser measured scrollWidth <= clientWidth for document and main regions; bounding-box checks found no overlap or clipping, and the intended reflow preserved readable order and action access.'
  set_record "$root" REVIEW.md 'Critical browser outcome evidence' 'FLOW-001 passed in the browser: the critic navigated the evidence path, clicked the primary action, typed a valid email, submitted the form, observed confirmation, and completed recovery without losing entered context.'
  set_record "$root" REVIEW.md 'Structural quality and design-drift recheck' 'At the running hero, proof, form, recovery, and footer location, the approved fingerprint, hierarchy, typography, spacing, density, component language, section rhythm, and responsive recomposition match the locked system. The generic template challenge found no fabricated proof, token drift, fake chrome, fixture label, or debug control. Acceptance: fresh captures and DOM checks pass all four widths.'
  set_record "$root" REVIEW.md 'Evaluation hierarchy score' '4/5 - The running hero, proof context, form action, and recovery message preserve a visible priority matching the approved representative screen.'
  set_record "$root" REVIEW.md 'Evaluation composition and rhythm score' '4/5 - Browser captures show intentional pacing and whitespace at every required width without collapsing the interface into repetitive panels.'
  set_record "$root" REVIEW.md 'Evaluation typography score' '4/5 - Heading, explanatory copy, field help, error, and action labels remain visibly distinct and legible through narrow reflow.'
  set_record "$root" REVIEW.md 'Evaluation distinctiveness score' '4/5 - The considered-path promise, adjacent proof, and recovery continuity remain product-specific under the generic relabel challenge.'
  set_record "$root" REVIEW.md 'Evaluation emotional and product fit score' '4/5 - Calm language and measured spacing support a thoughtful decision while practical constraints remain prominent and actionable.'
  set_record "$root" REVIEW.md 'Evaluation content voice score' '4/5 - The running copy uses concrete user outcomes and low-pressure actions, with concise help and recovery language at the point of need.'
  set_record "$root" REVIEW.md 'Evaluation imagery or data-visualization fitness score' '4/5 - The running experience correctly avoids irrelevant imagery and charts, reserving visual emphasis for evidence and the user decision.'
  set_record "$root" REVIEW.md 'Evaluation responsive craft score' '4/5 - Captures at 320, 390, 768, and 1440 show deliberate reflow, stable action access, readable wrapping, and no horizontal overflow.'
  set_record "$root" REVIEW.md 'Responsive evaluation result' 'passed'
  set_record "$root" REVIEW.md 'Accessibility evaluation result' 'passed'
  set_record "$root" REVIEW.md 'Evaluation finding IDs' 'none'
  set_record "$root" REVIEW.md 'Evaluation recheck evidence' 'The critic reran corrected default, loading, error, success, recovery, keyboard, focus, contrast, and responsive paths against the exact running product artifact.'
  prepare_release "$root" "$mode"
}

new_fixture initial
sh "$CHECK" "$TEST_ROOT/initial" >/dev/null

new_fixture skipped
write_progress "$TEST_ROOT/skipped" 1 3 human_gated
mark_prefix "$TEST_ROOT/skipped" 1
expect_rejected "$TEST_ROOT/skipped" 'validator accepted a skipped step'

new_fixture untouched
write_progress "$TEST_ROOT/untouched" 19 19 human_gated
expect_rejected "$TEST_ROOT/untouched" 'validator accepted untouched templates'

new_fixture early-code
mkdir -p "$TEST_ROOT/early-code/product"
printf '%s\n' 'console.log("too early")' >"$TEST_ROOT/early-code/product/app.js"
expect_rejected "$TEST_ROOT/early-code" 'validator accepted implementation before step 16'

new_fixture early-hidden-code
mkdir -p "$TEST_ROOT/early-hidden-code/product"
printf '%s\n' 'console.log("hidden but still implementation")' >"$TEST_ROOT/early-hidden-code/product/.app.js"
expect_rejected "$TEST_ROOT/early-hidden-code" 'validator accepted hidden implementation before step 16'

new_fixture human-complete
prepare_complete "$TEST_ROOT/human-complete" human_gated
sh "$CHECK" "$TEST_ROOT/human-complete" >/dev/null

new_fixture autonomous-complete
prepare_complete "$TEST_ROOT/autonomous-complete" autonomous
sh "$CHECK" "$TEST_ROOT/autonomous-complete" >/dev/null

if test "${KAARI_TEST_POSITIVE_ONLY:-false}" = true; then
  echo "kaari positive flow fixtures passed"
  exit 0
fi

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/rehashed-junk-first-pass-archive"
while IFS= read -r archived_path; do
  printf '%s\n' 'x' >"$TEST_ROOT/rehashed-junk-first-pass-archive/$archived_path"
done <<'EOF'
design/first-pass/wireframe-wide.svg
design/first-pass/wireframe-wide-render.png
design/first-pass/wireframe-narrow.svg
design/first-pass/wireframe-narrow-render.png
design/first-pass/interface-system.md
design/first-pass/interface-system-specimen.html
design/first-pass/interface-system-render.png
design/first-pass/interface-system-narrow-render.png
design/first-pass/product-screen.html
design/first-pass/product-screen-wide-render.png
design/first-pass/product-screen-narrow-render.png
EOF
write_first_pass_package_manifest "$TEST_ROOT/rehashed-junk-first-pass-archive"
junk_first_artifact_digest=$(test_first_pass_package_digest \
  "$TEST_ROOT/rehashed-junk-first-pass-archive")
junk_first_package_digest=$(test_design_review_package_digest \
  "$TEST_ROOT/rehashed-junk-first-pass-archive" "$junk_first_artifact_digest")
set_record "$TEST_ROOT/rehashed-junk-first-pass-archive" REVIEW.md \
  'First-pass design package SHA-256' "$junk_first_package_digest"
update_critic_digest "$TEST_ROOT/rehashed-junk-first-pass-archive" CRIT-011-FIRST \
  "$junk_first_package_digest"
expect_rejected "$TEST_ROOT/rehashed-junk-first-pass-archive" \
  'rehashed one-byte files passed as a substantive autonomous first-pass archive'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/custom-runtime-complete"
set_field "$TEST_ROOT/custom-runtime-complete" runtime_kind custom-local
sed -i.bak 's/| codex | product-critic |/| custom-local | product-critic |/g' \
  "$TEST_ROOT/custom-runtime-complete/REVIEW.md"
rm -f "$TEST_ROOT/custom-runtime-complete/REVIEW.md.bak"
sh "$CHECK" "$TEST_ROOT/custom-runtime-complete" >/dev/null

cp -R "$TEST_ROOT/custom-runtime-complete" "$TEST_ROOT/invalid-custom-runtime"
set_field "$TEST_ROOT/invalid-custom-runtime" runtime_kind custom--
sed -i.bak 's/| custom-local | product-critic |/| custom-- | product-critic |/g' \
  "$TEST_ROOT/invalid-custom-runtime/REVIEW.md"
rm -f "$TEST_ROOT/invalid-custom-runtime/REVIEW.md.bak"
expect_rejected "$TEST_ROOT/invalid-custom-runtime" 'validator accepted a dash-only custom runtime name'

if test "${KAARI_TEST_LATEST_ONLY:-false}" != true; then
cp -R "$TEST_ROOT/human-complete" "$TEST_ROOT/numeric-mode-boundary"
set_field "$TEST_ROOT/numeric-mode-boundary" mode_revision 3
set_field "$TEST_ROOT/numeric-mode-boundary" mode_effective_from_step 10
set_field "$TEST_ROOT/numeric-mode-boundary" autonomy_ever_enabled true
set_field "$TEST_ROOT/numeric-mode-boundary" autonomy_authorization_ref PRODUCT.md#autonomy-authorization
set_record "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md 'Mode revision' 3
set_record "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md 'Previous mode' autonomous
set_record "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md 'Effective from step' 10
set_record "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md 'Autonomous authorized by' user-owner
set_record "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md 'Autonomous authorization source' 'explicit numeric-boundary fixture instruction'
set_record "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md 'Autonomous scope' 'step-nine reversible non-production interval'
set_record "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md 'Autonomous constraints' 'No production release, risk acceptance, shared contracts, secrets, real data, or skipped lifecycle evidence.'
set_record "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md 'Autonomous rationale' 'This narrow interval verifies that mode history compares step nine and step ten numerically rather than lexicographically.'
set_record "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md 'Autonomous timestamp' '2026-07-10T10:59:00Z'
set_numeric_boundary_mode_history "$TEST_ROOT/numeric-mode-boundary"
replace_marker "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md '<!-- kaari-mode ' \
  '<!-- kaari-mode mode:human_gated revision:3 status:active -->'
replace_marker "$TEST_ROOT/numeric-mode-boundary" PRODUCT.md '<!-- kaari-authorization:autonomous ' \
  '<!-- kaari-authorization:autonomous status:complete -->'
sh "$CHECK" "$TEST_ROOT/numeric-mode-boundary" >/dev/null

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/autonomous-ready"
set_field "$TEST_ROOT/autonomous-ready" release_gate ready
replace_marker "$TEST_ROOT/autonomous-ready" REVIEW.md '<!-- kaari-decision:release ' \
  '<!-- kaari-decision:release authority:autonomy_policy status:ready by:critic-1 -->'
expect_rejected "$TEST_ROOT/autonomous-ready" 'autonomous run claimed production-ready release'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/missing-authorization"
set_field "$TEST_ROOT/missing-authorization" autonomy_ever_enabled false
set_field "$TEST_ROOT/missing-authorization" autonomy_authorization_ref not_applicable
expect_rejected "$TEST_ROOT/missing-authorization" 'autonomous run passed without explicit authorization'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/maker-self-review"
set_field "$TEST_ROOT/maker-self-review" design_readiness_decision_actor maker-1
replace_marker "$TEST_ROOT/maker-self-review" REVIEW.md '<!-- kaari-checkpoint:design_readiness_critique ' \
  '<!-- kaari-checkpoint:design_readiness_critique status:complete by:maker-1 -->'
expect_rejected "$TEST_ROOT/maker-self-review" 'maker passed its own design-readiness review'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/interface-track-na"
replace_marker "$TEST_ROOT/interface-track-na" RESEARCH.md '<!-- kaari-track:interface_system ' \
  '<!-- kaari-track:interface_system status:not_applicable -->'
expect_rejected "$TEST_ROOT/interface-track-na" 'validator allowed interface-system research to be skipped'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/missing-benchmark"
set_record "$TEST_ROOT/missing-benchmark" RESEARCH.md 'Forms, validation, and errors benchmark' 'done'
expect_rejected "$TEST_ROOT/missing-benchmark" 'validator accepted a missing concrete interface benchmark'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/thin-system-section"
awk '
  $0 == "## Typography" { print; print "thin"; skipping=1; next }
  skipping && /^## / { skipping=0; print; next }
  skipping { next }
  { print }
' "$TEST_ROOT/thin-system-section/design/interface-system.md" >"$TEST_ROOT/thin-system-section/design/interface-system.md.next"
mv "$TEST_ROOT/thin-system-section/design/interface-system.md.next" "$TEST_ROOT/thin-system-section/design/interface-system.md"
expect_rejected "$TEST_ROOT/thin-system-section" 'validator accepted an empty interface-system section'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/narrow-misses-flow"
sed -i.bak 's/FLOW-001/FLOW-MISSING/g' "$TEST_ROOT/narrow-misses-flow/design/wireframe-narrow.svg"
rm -f "$TEST_ROOT/narrow-misses-flow/design/wireframe-narrow.svg.bak"
expect_rejected "$TEST_ROOT/narrow-misses-flow" 'validator accepted a narrow wireframe without the critical flow'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/missing-specimen"
rm "$TEST_ROOT/missing-specimen/design/interface-system-specimen.html"
expect_rejected "$TEST_ROOT/missing-specimen" 'validator accepted a design system without a rendered specimen'

cp -R "$TEST_ROOT/human-complete" "$TEST_ROOT/human-critic-substitute"
set_field "$TEST_ROOT/human-critic-substitute" design_readiness_decision_actor critic-1
set_record "$TEST_ROOT/human-critic-substitute" PRODUCT.md 'Design readiness actor' critic-1
replace_marker "$TEST_ROOT/human-critic-substitute" PRODUCT.md '<!-- kaari-decision:design_readiness ' \
  '<!-- kaari-decision:design_readiness authority:named_human status:approved by:critic-1 -->'
expect_rejected "$TEST_ROOT/human-critic-substitute" 'critic substituted for the human design owner'

cp -R "$TEST_ROOT/human-complete" "$TEST_ROOT/human-self-approved-research"
set_field "$TEST_ROOT/human-self-approved-research" decision_owner maker-1
set_field "$TEST_ROOT/human-self-approved-research" research_decision_actor maker-1
set_record "$TEST_ROOT/human-self-approved-research" RESEARCH.md 'Gate decision owner' maker-1
set_record "$TEST_ROOT/human-self-approved-research" RESEARCH.md 'Gate decision actor' maker-1
replace_marker "$TEST_ROOT/human-self-approved-research" RESEARCH.md '<!-- kaari-decision:research ' \
  '<!-- kaari-decision:research authority:named_human status:approved by:maker-1 -->'
expect_rejected "$TEST_ROOT/human-self-approved-research" 'maker impersonated a human research owner'

cp -R "$TEST_ROOT/human-complete" "$TEST_ROOT/state-only-mode-flip"
set_field "$TEST_ROOT/state-only-mode-flip" execution_mode autonomous
set_field "$TEST_ROOT/state-only-mode-flip" mode_production_ceiling non_production
expect_rejected "$TEST_ROOT/state-only-mode-flip" 'state-only mode flip reinterpreted old decisions'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/autonomous-risk-waiver"
set_field "$TEST_ROOT/autonomous-risk-waiver" assumption_review accepted_with_risk
set_field "$TEST_ROOT/autonomous-risk-waiver" risk_owner human-product-owner
set_field "$TEST_ROOT/autonomous-risk-waiver" assumption_risk_ref REVIEW.md#assumption-risk-decision
set_record "$TEST_ROOT/autonomous-risk-waiver" REVIEW.md 'Assumption risk owner' human-product-owner
set_record "$TEST_ROOT/autonomous-risk-waiver" REVIEW.md 'Assumption risk finding IDs' FND-001
set_record "$TEST_ROOT/autonomous-risk-waiver" REVIEW.md 'Assumption risk scope' 'fixture direction'
set_record "$TEST_ROOT/autonomous-risk-waiver" REVIEW.md 'Assumption risk rationale' 'This intentionally invalid fixture attempts to waive an unresolved material risk.'
set_record "$TEST_ROOT/autonomous-risk-waiver" REVIEW.md 'Assumption risk timestamp' '2026-07-10T12:10:00Z'
replace_marker "$TEST_ROOT/autonomous-risk-waiver" REVIEW.md '<!-- kaari-risk:assumption ' \
  '<!-- kaari-risk:assumption status:accepted -->'
expect_rejected "$TEST_ROOT/autonomous-risk-waiver" 'autonomous run accepted a risk waiver'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/switch-no-ratification"
set_field "$TEST_ROOT/switch-no-ratification" execution_mode human_gated
set_field "$TEST_ROOT/switch-no-ratification" mode_revision 2
set_field "$TEST_ROOT/switch-no-ratification" mode_effective_from_step 19
set_field "$TEST_ROOT/switch-no-ratification" mode_production_ceiling external_release_decision
set_field "$TEST_ROOT/switch-no-ratification" production_intent production_bound
set_record "$TEST_ROOT/switch-no-ratification" PRODUCT.md 'Execution mode' human_gated
set_record "$TEST_ROOT/switch-no-ratification" PRODUCT.md 'Mode revision' 2
set_record "$TEST_ROOT/switch-no-ratification" PRODUCT.md 'Previous mode' autonomous
set_record "$TEST_ROOT/switch-no-ratification" PRODUCT.md 'Effective from step' 19
set_record "$TEST_ROOT/switch-no-ratification" PRODUCT.md 'Production ceiling' external_release_decision
set_mode_history "$TEST_ROOT/switch-no-ratification" human_gated 2 autonomous 19
replace_marker "$TEST_ROOT/switch-no-ratification" PRODUCT.md '<!-- kaari-mode ' \
  '<!-- kaari-mode mode:human_gated revision:2 status:active -->'
set_field "$TEST_ROOT/switch-no-ratification" release_gate ready
set_field "$TEST_ROOT/switch-no-ratification" release_decision_authority named_human
set_field "$TEST_ROOT/switch-no-ratification" release_decision_actor human-release-owner
set_record "$TEST_ROOT/switch-no-ratification" REVIEW.md 'Release gate authority' named_human
set_record "$TEST_ROOT/switch-no-ratification" REVIEW.md 'Release gate actor' human-release-owner
replace_marker "$TEST_ROOT/switch-no-ratification" REVIEW.md '<!-- kaari-decision:release ' \
  '<!-- kaari-decision:release authority:named_human status:ready by:human-release-owner -->'
expect_rejected "$TEST_ROOT/switch-no-ratification" 'production switch passed without ratifying autonomous decisions'

cp -R "$TEST_ROOT/switch-no-ratification" "$TEST_ROOT/switch-rewrites-old-authority"
set_field "$TEST_ROOT/switch-rewrites-old-authority" research_gate approved
set_field "$TEST_ROOT/switch-rewrites-old-authority" research_decision_authority named_human
set_field "$TEST_ROOT/switch-rewrites-old-authority" research_decision_actor human-product-owner
set_record "$TEST_ROOT/switch-rewrites-old-authority" RESEARCH.md 'Gate decision authority' named_human
set_record "$TEST_ROOT/switch-rewrites-old-authority" RESEARCH.md 'Gate decision actor' human-product-owner
replace_marker "$TEST_ROOT/switch-rewrites-old-authority" RESEARCH.md '<!-- kaari-decision:research ' \
  '<!-- kaari-decision:research authority:named_human status:approved by:human-product-owner -->'
expect_rejected "$TEST_ROOT/switch-rewrites-old-authority" 'mode switch rewrote an autonomous checkpoint as human to bypass ratification'

cp -R "$TEST_ROOT/switch-no-ratification" "$TEST_ROOT/switch-ratified"
set_field "$TEST_ROOT/switch-ratified" autonomous_decisions_ratified complete
set_field "$TEST_ROOT/switch-ratified" autonomous_ratification_ref PRODUCT.md#autonomous-decision-ratification
set_record "$TEST_ROOT/switch-ratified" PRODUCT.md 'Ratification owner' human-release-owner
set_record "$TEST_ROOT/switch-ratified" PRODUCT.md 'Ratified decision references' 'RESEARCH.md#direction-decision, REVIEW.md#design-readiness-critique, PRODUCT.md#16a-technical-environment-decision'
set_record "$TEST_ROOT/switch-ratified" PRODUCT.md 'Ratification scope' 'production-bound use of the exact autonomous research, design, and technical decisions'
set_record "$TEST_ROOT/switch-ratified" PRODUCT.md 'Ratification rationale' 'The named human reviewed and adopted every autonomous decision that the production release depends on.'
set_record "$TEST_ROOT/switch-ratified" PRODUCT.md 'Ratification timestamp' '2026-07-10T13:05:00Z'
replace_marker "$TEST_ROOT/switch-ratified" PRODUCT.md '<!-- kaari-ratification ' \
  '<!-- kaari-ratification status:complete -->'
sh "$CHECK" "$TEST_ROOT/switch-ratified" >/dev/null

cp -R "$TEST_ROOT/human-complete" "$TEST_ROOT/human-artifact-suffix"
set_record "$TEST_ROOT/human-artifact-suffix" PRODUCT.md 'Design readiness artifact scope' \
  'design/wireframe-wide.svg.old, design/wireframe-narrow.svg.old, design/interface-system.md.old, design/interface-system-specimen.html.old'
expect_rejected "$TEST_ROOT/human-artifact-suffix" 'human approval accepted suffixed nonexistent design artifacts'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/critic-artifact-suffix"
set_record "$TEST_ROOT/critic-artifact-suffix" REVIEW.md 'Reviewed wireframe artifacts' \
  'design/wireframe-wide.svg.old, design/wireframe-narrow.svg.old'
expect_rejected "$TEST_ROOT/critic-artifact-suffix" 'critic review accepted suffixed nonexistent wireframes'

cp -R "$TEST_ROOT/switch-ratified" "$TEST_ROOT/ratification-suffix"
set_record "$TEST_ROOT/ratification-suffix" PRODUCT.md 'Ratified decision references' \
  'RESEARCH.md#direction-decision.old, REVIEW.md#design-readiness-critique.old, PRODUCT.md#16a-technical-environment-decision.old'
expect_rejected "$TEST_ROOT/ratification-suffix" 'ratification accepted suffixed nonexistent decision references'

new_fixture hidden-top-level
mkdir -p "$TEST_ROOT/hidden-top-level/..early-product"
printf '%s\n' 'implementation before the technical gate' >"$TEST_ROOT/hidden-top-level/..early-product/app.js"
expect_rejected "$TEST_ROOT/hidden-top-level" 'isolated root ignored a dot-dot-prefixed implementation directory'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/reserved-implementation"
set_field "$TEST_ROOT/reserved-implementation" implementation_path design
expect_rejected "$TEST_ROOT/reserved-implementation" 'design evidence counted as implementation output'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/symlinked-implementation"
mkdir -p "$TEST_ROOT/external-implementation"
cp "$TEST_ROOT/symlinked-implementation/product/index.html" "$TEST_ROOT/external-implementation/index.html"
rm -rf "$TEST_ROOT/symlinked-implementation/product"
ln -s "$TEST_ROOT/external-implementation" "$TEST_ROOT/symlinked-implementation/product"
expect_rejected "$TEST_ROOT/symlinked-implementation" 'symlinked external implementation directory passed'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/comment-only-specimen"
printf '%s\n' '<!-- typography spacing density color CTA trust form error disclosure focus narrow RULE-01 RULE-02 RULE-03 PAT-01 PAT-02. This entirely commented placeholder repeats interface vocabulary but contains no CSS, responsive behavior, semantic controls, rendered component states, visible hierarchy, or inspectable product-specific specimen. It must never satisfy the autonomous design readiness gate even when padded with more generic words about accessibility, recovery, evidence, constraints, and implementation. -->' \
  >"$TEST_ROOT/comment-only-specimen/design/interface-system-specimen.html"
expect_rejected "$TEST_ROOT/comment-only-specimen" 'comment-only interface specimen passed'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/description-only-wireframe"
printf '%s\n' '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 1600"><desc>FLOW-001 STATE-DEFAULT STATE-LOADING STATE-ERROR STATE-SUCCESS STATE-RECOVERY ANN-DATA ANN-LATENCY ANN-PERMISSION ANN-VALIDATION ANN-FAILURE ANN-RECOVERY ANN-A11Y ANN-RESPONSIVE. This description contains every required identifier and enough generic explanatory words about evidence, layout, actions, errors, accessibility, constraints, responsive behavior, recovery, support, trust, and practical proof, but it intentionally renders no inspectable wireframe regions or annotations.</desc></svg>' \
  >"$TEST_ROOT/description-only-wireframe/design/wireframe-wide.svg"
expect_rejected "$TEST_ROOT/description-only-wireframe" 'description-only SVG passed as a proper wireframe'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/hidden-render-wireframe"
sed -i.bak 's/<svg xmlns=/<svg style="display:none" xmlns=/' "$TEST_ROOT/hidden-render-wireframe/design/wireframe-wide.svg"
rm -f "$TEST_ROOT/hidden-render-wireframe/design/wireframe-wide.svg.bak"
expect_rejected "$TEST_ROOT/hidden-render-wireframe" 'hidden wireframe primitives passed render integrity checks'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/stale-wireframe-render"
sed -i.bak 's/<g id="FLOW-001">/<g transform="scale(0)" id="FLOW-001">/' "$TEST_ROOT/stale-wireframe-render/design/wireframe-wide.svg"
rm -f "$TEST_ROOT/stale-wireframe-render/design/wireframe-wide.svg.bak"
expect_rejected "$TEST_ROOT/stale-wireframe-render" 'wireframe source changed without regenerating its bound render capture'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/hidden-render-specimen"
sed -i.bak 's/<body>/<body style="display:none">/' "$TEST_ROOT/hidden-render-specimen/design/interface-system-specimen.html"
rm -f "$TEST_ROOT/hidden-render-specimen/design/interface-system-specimen.html.bak"
expect_rejected "$TEST_ROOT/hidden-render-specimen" 'hidden interface specimen passed render integrity checks'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/native-hidden-specimen"
sed -i.bak 's/<body>/<body hidden>/' "$TEST_ROOT/native-hidden-specimen/design/interface-system-specimen.html"
rm -f "$TEST_ROOT/native-hidden-specimen/design/interface-system-specimen.html.bak"
expect_rejected "$TEST_ROOT/native-hidden-specimen" 'native-hidden interface specimen passed render integrity checks'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/stale-specimen-render"
sed -i.bak 's/:root {/:root { transform:scale(0);/' "$TEST_ROOT/stale-specimen-render/design/interface-system-specimen.html"
rm -f "$TEST_ROOT/stale-specimen-render/design/interface-system-specimen.html.bak"
expect_rejected "$TEST_ROOT/stale-specimen-render" 'interface source changed without regenerating its bound render capture'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/thin-implementation"
printf '%s\n' '<main>generic product</main>' >"$TEST_ROOT/thin-implementation/product/index.html"
expect_rejected "$TEST_ROOT/thin-implementation" 'one-line generic implementation passed working-slice verification'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/comment-only-implementation"
printf '%s\n' '<!-- <main><form><label>Input <input></label><button>Continue</button></form><section><h1>Generic product</h1><p>This padded comment names default, loading, error, success, recovery, focus, contrast, responsive behavior, evidence, support, trust, constraints, and verification without rendering any working product interface. More filler ensures the file exceeds the byte threshold while remaining entirely invisible and non-interactive to every user and browser.</p></section></main> -->' \
  >"$TEST_ROOT/comment-only-implementation/product/index.html"
expect_rejected "$TEST_ROOT/comment-only-implementation" 'comment-only implementation passed working-slice verification'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/unbound-interface-observation"
sed -i.bak '/- id: "OBS-006"/,/element_not_to_copy:/ s/source_id: "SRC-006"/source_id: "SRC-001"/' \
  "$TEST_ROOT/unbound-interface-observation/SOURCES.yaml"
rm -f "$TEST_ROOT/unbound-interface-observation/SOURCES.yaml.bak"
expect_rejected "$TEST_ROOT/unbound-interface-observation" 'interface observation passed when bound to a non-interface source'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/fabricated-source-metadata"
sed -i.bak -E \
  -e 's#url_or_path: "[^"]+"#url_or_path: "fabricated"#' \
  -e 's/publication_or_version_date: "[^"]+"/publication_or_version_date: "not-a-date"/' \
  -e 's/accessed_at: "[^"]+"/accessed_at: "never"/' \
  "$TEST_ROOT/fabricated-source-metadata/SOURCES.yaml"
rm -f "$TEST_ROOT/fabricated-source-metadata/SOURCES.yaml.bak"
expect_rejected "$TEST_ROOT/fabricated-source-metadata" 'fabricated locators and dates passed source provenance validation'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/duplicate-content-boundary"
printf '%s\n' '<!-- kaari-content:design_language:end -->' >>"$TEST_ROOT/duplicate-content-boundary/PRODUCT.md"
expect_rejected "$TEST_ROOT/duplicate-content-boundary" 'duplicate content boundary passed'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/reused-critic-task"
sed -i.bak 's/critic-task-007/critic-task-005/g' "$TEST_ROOT/reused-critic-task/REVIEW.md"
rm -f "$TEST_ROOT/reused-critic-task/REVIEW.md.bak"
expect_rejected "$TEST_ROOT/reused-critic-task" 'one runtime task fabricated multiple independent critic launches'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/missing-critic-receipt"
sed -i.bak '/| CRIT-018 |/d' "$TEST_ROOT/missing-critic-receipt/REVIEW.md"
rm -f "$TEST_ROOT/missing-critic-receipt/REVIEW.md.bak"
expect_rejected "$TEST_ROOT/missing-critic-receipt" 'evaluation passed without a separately launched critic receipt'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/prose-only-territory"
rm "$TEST_ROOT/prose-only-territory/design/territory-2.html"
expect_rejected "$TEST_ROOT/prose-only-territory" 'prose territory passed without a rendered visual board'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/missing-product-screen"
rm "$TEST_ROOT/missing-product-screen/design/product-screen.html"
expect_rejected "$TEST_ROOT/missing-product-screen" 'design readiness passed without a representative product screen'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/no-design-revision"
final_digest=$(record_value_for_test "$TEST_ROOT/no-design-revision" REVIEW.md 'Final design package SHA-256')
set_record "$TEST_ROOT/no-design-revision" REVIEW.md 'First-pass design package SHA-256' "$final_digest"
expect_rejected "$TEST_ROOT/no-design-revision" 'autonomous design readiness passed without a real revision cycle'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/weak-quality-score"
set_record "$TEST_ROOT/weak-quality-score" REVIEW.md 'Distinctiveness quality score' '3/5 - The screen remains broadly generic even though the remaining constraints are mechanically present.'
expect_rejected "$TEST_ROOT/weak-quality-score" 'critic passed sub-threshold visual quality'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/user-facing-debug-lab"
sed -i.bak 's#</main>#<p>STATE-DEFAULT State lab: simulate loading</p></main>#' "$TEST_ROOT/user-facing-debug-lab/product/index.html"
rm -f "$TEST_ROOT/user-facing-debug-lab/product/index.html.bak"
expect_rejected "$TEST_ROOT/user-facing-debug-lab" 'user-facing QA scaffolding passed as product content'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/missing-browser-width"
set_record "$TEST_ROOT/missing-browser-width" REVIEW.md 'Evaluated viewports' '390, 768, 1440'
expect_rejected "$TEST_ROOT/missing-browser-width" 'independent evaluation skipped the 320-pixel browser check'
fi

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/incomplete-design-corpus"
incomplete_corpus=$(record_value_for_test "$TEST_ROOT/incomplete-design-corpus" RESEARCH.md 'Design corpus inventory IDs' | sed 's/, DESIGN-ZAPIER$//')
set_record "$TEST_ROOT/incomplete-design-corpus" RESEARCH.md 'Design corpus inventory IDs' "$incomplete_corpus"
expect_rejected "$TEST_ROOT/incomplete-design-corpus" 'research passed without explicitly considering every pinned design source'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/shallow-design-corpus"
set_record "$TEST_ROOT/shallow-design-corpus" RESEARCH.md 'Design corpus deep-read IDs' 'DESIGN-AIRBNB, DESIGN-APPLE, DESIGN-FIGMA, DESIGN-LINEAR-APP, DESIGN-NIKE'
expect_rejected "$TEST_ROOT/shallow-design-corpus" 'research passed with fewer than six design-corpus deep reads'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/unhashed-design-source"
sed -i.bak '/- id: "SRC-009"/,/- id: "SRC-010"/ s/content_sha256: "[^"]*"/content_sha256: ""/' "$TEST_ROOT/unhashed-design-source/SOURCES.yaml"
rm -f "$TEST_ROOT/unhashed-design-source/SOURCES.yaml.bak"
expect_rejected "$TEST_ROOT/unhashed-design-source" 'a selected third-party design analysis passed without a fetched content digest'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/thin-territory-dna"
set_record "$TEST_ROOT/thin-territory-dna" RESEARCH.md 'Territory 2 design DNA' 'Observed information structure, macrostructure, hierarchy, grid, density, type, color, component, form, trust, and responsive behavior are recorded. Inferred rhythm and intent remain labeled; adopt, adapt, and reject decisions explain transfer boundaries with evidence, limitations, and an explicit anti-copy position. Imagery, voice, states, and source applicability are also separated for review.'
expect_rejected "$TEST_ROOT/thin-territory-dna" 'territory passed without a complete motion-aware design DNA record'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/generic-structural-fingerprint"
set_record "$TEST_ROOT/generic-structural-fingerprint" PRODUCT.md 'Structural fingerprint' 'Navigation leads to a centered hero and primary decision, followed by a region sequence of three equal cards, a repeated action and generic CTA, then a standard footer. Responsive behavior stacks the same sections vertically while retaining this conventional marketing composition across wide and narrow screens.'
expect_rejected "$TEST_ROOT/generic-structural-fingerprint" 'a generic centered-hero and equal-card fingerprint passed as product-specific design'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/unverified-design-drift"
set_record "$TEST_ROOT/unverified-design-drift" PRODUCT.md 'Design fidelity verification evidence' 'The implementation looks close enough to the design.'
expect_rejected "$TEST_ROOT/unverified-design-drift" 'implementation passed without a substantive design-to-code fidelity comparison'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/collapsed-implementation"
sed -i.bak 's/<body>/<body style="transform:scale(0)">/' "$TEST_ROOT/collapsed-implementation/product/index.html"
rm -f "$TEST_ROOT/collapsed-implementation/product/index.html.bak"
expect_rejected "$TEST_ROOT/collapsed-implementation" 'a fully collapsed running product passed implementation and evaluation'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/class-hidden-implementation"
sed -i.bak \
  -e 's#</head>#<style>.collapsed{display:none}</style></head>#' \
  -e 's#<main>#<main class="collapsed">#' \
  "$TEST_ROOT/class-hidden-implementation/product/index.html"
rm -f "$TEST_ROOT/class-hidden-implementation/product/index.html.bak"
update_critic_digest "$TEST_ROOT/class-hidden-implementation" CRIT-018 \
  "$(test_checkpoint_package_digest "$TEST_ROOT/class-hidden-implementation" review_and_evaluation)"
update_critic_digest "$TEST_ROOT/class-hidden-implementation" CRIT-019 \
  "$(test_checkpoint_package_digest "$TEST_ROOT/class-hidden-implementation" release_decision)"
expect_rejected "$TEST_ROOT/class-hidden-implementation" 'a class-hidden root product passed implementation and evaluation'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/pixel-identical-territories"
cp "$TEST_ROOT/pixel-identical-territories/design/territory-1-render.png" \
  "$TEST_ROOT/pixel-identical-territories/design/territory-2-render.png"
territory_two_source_digest=$(test_file_digest "$TEST_ROOT/pixel-identical-territories/design/territory-2.html")
territory_two_render_digest=$(test_file_digest "$TEST_ROOT/pixel-identical-territories/design/territory-2-render.png")
set_record "$TEST_ROOT/pixel-identical-territories" RESEARCH.md 'Territory 2 render binding' \
  "source:design/territory-2.html | source_sha256:$territory_two_source_digest | render:design/territory-2-render.png | render_sha256:$territory_two_render_digest | viewport:1440x1000 | tool:synthetic-browser-territory-render | renderer_version:fixture-1.0 | captured_at:2026-07-10T11:30:00Z"
expect_rejected "$TEST_ROOT/pixel-identical-territories" 'byte-valid but pixel-identical territory captures passed as distinct directions'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/trailing-png-data"
printf '%s\n' 'forged-after-iend' >>"$TEST_ROOT/trailing-png-data/design/territory-1-render.png"
expect_rejected "$TEST_ROOT/trailing-png-data" 'PNG capture with forged trailing bytes passed decoded image validation'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/wrong-decoded-viewport"
node "$IMAGE_EVIDENCE" generate "$TEST_ROOT/wrong-decoded-viewport/design/evaluation-320.png" \
  321 2000 'wrong-width-capture'
expect_rejected "$TEST_ROOT/wrong-decoded-viewport" 'browser capture filename passed when decoded width did not match the viewport'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/random-critic-package"
update_critic_digest "$TEST_ROOT/random-critic-package" CRIT-018 \
  0000000000000000000000000000000000000000000000000000000000000000
expect_rejected "$TEST_ROOT/random-critic-package" 'self-declared random critic package digest passed without matching computed evidence'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/reversed-critic-time"
sed -i.bak '/^| CRIT-018 |/ s/2026-07-10T12:00:00Z | 2026-07-10T12:01:00Z/2026-07-10T12:02:00Z | 2026-07-10T12:01:00Z/' \
  "$TEST_ROOT/reversed-critic-time/REVIEW.md"
rm -f "$TEST_ROOT/reversed-critic-time/REVIEW.md.bak"
expect_rejected "$TEST_ROOT/reversed-critic-time" 'critic completion earlier than start passed'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/overlapping-design-critics"
sed -i.bak '/^| CRIT-011-RECHECK |/ s/2026-07-10T12:10:00Z | 2026-07-10T12:11:00Z/2026-07-10T12:00:00Z | 2026-07-10T12:01:00Z/' \
  "$TEST_ROOT/overlapping-design-critics/REVIEW.md"
rm -f "$TEST_ROOT/overlapping-design-critics/REVIEW.md.bak"
expect_rejected "$TEST_ROOT/overlapping-design-critics" 'overlapping first-pass and recheck critic tasks left no maker revision interval'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/decision-before-research-critic"
set_record "$TEST_ROOT/decision-before-research-critic" RESEARCH.md 'Gate timestamp' '2026-07-10T12:00:30Z'
update_critic_digest "$TEST_ROOT/decision-before-research-critic" CRIT-005 \
  "$(test_checkpoint_package_digest "$TEST_ROOT/decision-before-research-critic" research_synthesis_critique)"
expect_rejected "$TEST_ROOT/decision-before-research-critic" 'research direction decision preceded critic completion'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/empty-critic-transcript"
sed -i.bak '/receipt_id:CRIT-018 / s#runtime_transcript:[^|]*#runtime_transcript:#' \
  "$TEST_ROOT/empty-critic-transcript/REVIEW.md"
rm -f "$TEST_ROOT/empty-critic-transcript/REVIEW.md.bak"
expect_rejected "$TEST_ROOT/empty-critic-transcript" 'empty critic runtime transcript passed as provenance'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/empty-critic-findings"
sed -i.bak '/receipt_id:CRIT-018 / s/findings:none/findings:/' \
  "$TEST_ROOT/empty-critic-findings/REVIEW.md"
rm -f "$TEST_ROOT/empty-critic-findings/REVIEW.md.bak"
expect_rejected "$TEST_ROOT/empty-critic-findings" 'empty critic findings passed as a result'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/nonlocal-critic-result"
sed -i.bak '/^| CRIT-018 |/ s|REVIEW.md#critic-result-CRIT-018|runtime://critic-task-018/transcript|' \
  "$TEST_ROOT/nonlocal-critic-result/REVIEW.md"
rm -f "$TEST_ROOT/nonlocal-critic-result/REVIEW.md.bak"
expect_rejected "$TEST_ROOT/nonlocal-critic-result" 'runtime URI substituted for an inspectable local critic result'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/bare-corpus-dispositions"
set_record "$TEST_ROOT/bare-corpus-dispositions" RESEARCH.md 'Design corpus dispositions' \
  "$(fixture_design_corpus_csv)"
expect_rejected "$TEST_ROOT/bare-corpus-dispositions" 'bare corpus IDs passed without explicit allowed dispositions'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/duplicate-corpus-disposition"
dispositions=$(record_value_for_test "$TEST_ROOT/duplicate-corpus-disposition" RESEARCH.md 'Design corpus dispositions')
set_record "$TEST_ROOT/duplicate-corpus-disposition" RESEARCH.md 'Design corpus dispositions' \
  "$dispositions; DESIGN-AIRBNB=deep_read"
expect_rejected "$TEST_ROOT/duplicate-corpus-disposition" 'duplicate design-corpus disposition passed'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/wrong-corpus-url"
sed -i.bak '/- id: "SRC-009"/,/- id: "SRC-010"/ s#design-md/airbnb/DESIGN.md#design-md/apple/DESIGN.md#' \
  "$TEST_ROOT/wrong-corpus-url/SOURCES.yaml"
rm -f "$TEST_ROOT/wrong-corpus-url/SOURCES.yaml.bak"
expect_rejected "$TEST_ROOT/wrong-corpus-url" 'design catalog ID passed while pointing to another source URL/path'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/tampered-fetch-receipt"
printf '%s\n' 'tampered after registration' >> \
  "$TEST_ROOT/tampered-fetch-receipt/research/design-corpus-cache/DESIGN-AIRBNB-fetch.md"
expect_rejected "$TEST_ROOT/tampered-fetch-receipt" 'tampered local design-source fetch receipt passed'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/missing-underlying-observation"
sed -i.bak '/- id: "SRC-009"/,/- id: "SRC-010"/ s/underlying_product_observation_ids: \[[^]]*\]/underlying_product_observation_ids: []/' \
  "$TEST_ROOT/missing-underlying-observation/SOURCES.yaml"
rm -f "$TEST_ROOT/missing-underlying-observation/SOURCES.yaml.bak"
expect_rejected "$TEST_ROOT/missing-underlying-observation" 'design analysis passed without direct underlying-product observation evidence'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/territory-missing-underlying-observation"
set_record "$TEST_ROOT/territory-missing-underlying-observation" RESEARCH.md \
  'Territory 1 direct-observation IDs' 'OBS-006'
update_critic_digest "$TEST_ROOT/territory-missing-underlying-observation" CRIT-005 \
  "$(test_checkpoint_package_digest "$TEST_ROOT/territory-missing-underlying-observation" research_synthesis_critique)"
expect_rejected "$TEST_ROOT/territory-missing-underlying-observation" 'territory selected a corpus entry without its mapped underlying observation'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/blank-fetch-tool"
sed -i.bak 's/^tool: fixture-pinned-fetch\/1.0$/tool:/' \
  "$TEST_ROOT/blank-fetch-tool/research/design-corpus-cache/DESIGN-AIRBNB-fetch.md"
rm -f "$TEST_ROOT/blank-fetch-tool/research/design-corpus-cache/DESIGN-AIRBNB-fetch.md.bak"
blank_fetch_digest=$(test_file_digest \
  "$TEST_ROOT/blank-fetch-tool/research/design-corpus-cache/DESIGN-AIRBNB-fetch.md")
sed -i.bak "/- id: \"SRC-009\"/,/- id: \"SRC-010\"/ s/fetch_receipt_sha256: \"[^\"]*\"/fetch_receipt_sha256: \"$blank_fetch_digest\"/" \
  "$TEST_ROOT/blank-fetch-tool/SOURCES.yaml"
rm -f "$TEST_ROOT/blank-fetch-tool/SOURCES.yaml.bak"
update_critic_digest "$TEST_ROOT/blank-fetch-tool" CRIT-005 \
  "$(test_checkpoint_package_digest "$TEST_ROOT/blank-fetch-tool" research_synthesis_critique)"
expect_rejected "$TEST_ROOT/blank-fetch-tool" 'blank fetch tool passed as source provenance'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/minified-scaffold-bypass"
printf '%s' '<!doctype html><html><head><style>body{margin:0}</style></head><body><main><h1>Product</h1><p>STATE-DEFAULT state lab simulate loading debug controls validator fixture text is visibly exposed after a same-line style block.</p><form><label>Email<input></label><button>Continue</button></form><section><h2>Support</h2><p>Recovery remains available with enough substantive semantic structure for the working-slice validator.</p></section></main></body></html>' \
  >"$TEST_ROOT/minified-scaffold-bypass/product/index.html"
update_critic_digest "$TEST_ROOT/minified-scaffold-bypass" CRIT-018 \
  "$(test_checkpoint_package_digest "$TEST_ROOT/minified-scaffold-bypass" review_and_evaluation)"
update_critic_digest "$TEST_ROOT/minified-scaffold-bypass" CRIT-019 \
  "$(test_checkpoint_package_digest "$TEST_ROOT/minified-scaffold-bypass" release_decision)"
expect_rejected "$TEST_ROOT/minified-scaffold-bypass" 'same-line style block hid visible QA scaffolding from validation'

cp -R "$TEST_ROOT/autonomous-complete" "$TEST_ROOT/claude-non-opus-critic"
set_field "$TEST_ROOT/claude-non-opus-critic" runtime_kind claude_code
sed -i.bak 's/| codex | product-critic |/| claude_code | product-critic |/g' \
  "$TEST_ROOT/claude-non-opus-critic/REVIEW.md"
rm -f "$TEST_ROOT/claude-non-opus-critic/REVIEW.md.bak"
expect_rejected "$TEST_ROOT/claude-non-opus-critic" 'Claude Code critic receipts passed without configured Opus'

echo "kaari flow tests passed: 19-step runs, real critic receipts, rendered research/design, revision, quality scoring, browser behavior, implementation, and release boundaries enforced"
