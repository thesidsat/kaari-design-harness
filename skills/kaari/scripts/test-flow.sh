#!/usr/bin/env sh
set -eu

SKILL_DIR=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
CHECK="$SKILL_DIR/scripts/check-flow.sh"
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
    '    source_ids: ["SRC-001", "SRC-002", "SRC-003", "SRC-004", "SRC-005", "SRC-006", "SRC-007", "SRC-008"]' \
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
  benchmark='SRC-006 and OBS-006 show wide and narrow behavior; state evidence, limitation, and product implication are recorded for the bounded fixture decision.'
  set_record "$root" RESEARCH.md 'Typography and hierarchy benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Layout, spacing, density, and editorial benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Responsive and mobile IA benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Forms, validation, and errors benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Disclosure and FAQ benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Trust, proof, and constraints benchmark' "$benchmark"
  set_record "$root" RESEARCH.md 'Territory 1 source IDs' 'SRC-005, SRC-006'
  set_record "$root" RESEARCH.md 'Territory 2 source IDs' 'SRC-005, SRC-007'
  set_record "$root" RESEARCH.md 'Territory 3 source IDs' 'SRC-006, SRC-008'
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
  set_record "$root" RESEARCH.md 'Gate timestamp' '2026-07-10T12:00:00Z'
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

  render_fixture="$SKILL_DIR/../../examples/insurance-internal-ops-v1/prototype/preview.png"
  test -s "$render_fixture" || fail_test "missing raster render fixture: $render_fixture"
  cp "$render_fixture" "$root/design/wireframe-wide-render.jpg"
  cp "$render_fixture" "$root/design/wireframe-narrow-render.jpg"
  cp "$render_fixture" "$root/design/interface-system-render.jpg"
  printf '%s\n' 'synthetic-wide-render-binding' >>"$root/design/wireframe-wide-render.jpg"
  printf '%s\n' 'synthetic-narrow-render-binding' >>"$root/design/wireframe-narrow-render.jpg"
  printf '%s\n' 'synthetic-interface-render-binding' >>"$root/design/interface-system-render.jpg"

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

  set_record "$root" PRODUCT.md 'Critical flow IDs' 'FLOW-001'
  set_record "$root" PRODUCT.md 'Required state IDs' 'STATE-DEFAULT, STATE-LOADING, STATE-ERROR, STATE-SUCCESS, STATE-RECOVERY'
  set_record "$root" PRODUCT.md 'Generated state IDs' 'STATE-DEFAULT, STATE-LOADING, STATE-ERROR, STATE-SUCCESS, STATE-RECOVERY'
  set_record "$root" PRODUCT.md 'Wide wireframe artifact' 'design/wireframe-wide.svg'
  set_record "$root" PRODUCT.md 'Wide wireframe viewport' '1440x1600'
  set_record "$root" PRODUCT.md 'Wide wireframe render artifact' 'design/wireframe-wide-render.jpg'
  wide_source_digest=$(test_file_digest "$root/design/wireframe-wide.svg")
  wide_render_digest=$(test_file_digest "$root/design/wireframe-wide-render.jpg")
  set_record "$root" PRODUCT.md 'Wide wireframe render binding' "source:design/wireframe-wide.svg | source_sha256:$wide_source_digest | render:design/wireframe-wide-render.jpg | render_sha256:$wide_render_digest | viewport:1440x1600 | tool:synthetic-validator-render-fixture"
  set_record "$root" PRODUCT.md 'Narrow wireframe artifact' 'design/wireframe-narrow.svg'
  set_record "$root" PRODUCT.md 'Narrow wireframe viewport' '390x1800'
  set_record "$root" PRODUCT.md 'Narrow wireframe render artifact' 'design/wireframe-narrow-render.jpg'
  narrow_source_digest=$(test_file_digest "$root/design/wireframe-narrow.svg")
  narrow_render_digest=$(test_file_digest "$root/design/wireframe-narrow-render.jpg")
  set_record "$root" PRODUCT.md 'Narrow wireframe render binding' "source:design/wireframe-narrow.svg | source_sha256:$narrow_source_digest | render:design/wireframe-narrow-render.jpg | render_sha256:$narrow_render_digest | viewport:390x1800 | tool:synthetic-validator-render-fixture"
  set_record "$root" PRODUCT.md 'Wireframed critical flows' 'FLOW-001 covers evidence, practical evaluation, disclosure, enquiry, confirmation, support, and recovery end to end.'
  set_record "$root" PRODUCT.md 'Wireframed meaningful states' 'STATE-DEFAULT, STATE-LOADING, STATE-ERROR, STATE-SUCCESS, and STATE-RECOVERY appear in both responsive artifacts.'
  set_record "$root" PRODUCT.md 'Constraint annotation coverage' 'ANN-DATA, ANN-LATENCY, ANN-PERMISSION, ANN-VALIDATION, ANN-FAILURE, ANN-RECOVERY, ANN-A11Y, and ANN-RESPONSIVE occur in both artifacts.'
  set_record "$root" PRODUCT.md 'Interface system artifact' 'design/interface-system.md'
  set_record "$root" PRODUCT.md 'Interface system specimen artifact' 'design/interface-system-specimen.html'
  set_record "$root" PRODUCT.md 'Interface system render artifact' 'design/interface-system-render.jpg'
  system_source_digest=$(test_file_digest "$root/design/interface-system-specimen.html")
  system_render_digest=$(test_file_digest "$root/design/interface-system-render.jpg")
  set_record "$root" PRODUCT.md 'Interface system render binding' "source:design/interface-system-specimen.html | source_sha256:$system_source_digest | render:design/interface-system-render.jpg | render_sha256:$system_render_digest | viewport:1440x1600,390x1800 | tool:synthetic-validator-render-fixture"
  set_record "$root" PRODUCT.md 'Interface system research source IDs' 'SRC-006, SRC-007, SRC-008'
  set_record "$root" PRODUCT.md 'Core interface benchmark' 'SRC-006, SRC-007, SRC-008 and OBS-006, OBS-007, OBS-008 establish concrete typography, grid, density, trust, CTA, form, error, disclosure, state, and mobile rules.'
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
      set_record "$root" PRODUCT.md 'Design readiness artifact scope' 'design/wireframe-wide.svg, design/wireframe-wide-render.jpg, design/wireframe-narrow.svg, design/wireframe-narrow-render.jpg, design/interface-system.md, design/interface-system-specimen.html, design/interface-system-render.jpg'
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
      # These synthetic raster copies exercise validator binding only. Real autonomous runs
      # must satisfy product-critic.md by rerendering the exact sources in a browser.
      cp "$root/design/wireframe-wide-render.jpg" "$root/design/critic-wireframe-wide-render.jpg"
      cp "$root/design/wireframe-narrow-render.jpg" "$root/design/critic-wireframe-narrow-render.jpg"
      cp "$root/design/interface-system-render.jpg" "$root/design/critic-interface-system-render.jpg"
      printf '%s\n' 'critic-independent-wide-render' >>"$root/design/critic-wireframe-wide-render.jpg"
      printf '%s\n' 'critic-independent-narrow-render' >>"$root/design/critic-wireframe-narrow-render.jpg"
      printf '%s\n' 'critic-independent-interface-render' >>"$root/design/critic-interface-system-render.jpg"
      set_record "$root" REVIEW.md 'Reviewed wireframe artifacts' 'design/wireframe-wide.svg, design/wireframe-narrow.svg'
      set_record "$root" REVIEW.md 'Reviewed wireframe render artifacts' 'design/wireframe-wide-render.jpg, design/wireframe-narrow-render.jpg'
      set_record "$root" REVIEW.md 'Reviewed interface system artifact' 'design/interface-system.md'
      set_record "$root" REVIEW.md 'Reviewed interface system specimen' 'design/interface-system-specimen.html'
      set_record "$root" REVIEW.md 'Reviewed interface system render' 'design/interface-system-render.jpg'
      set_record "$root" REVIEW.md 'Independent wide render artifact' 'design/critic-wireframe-wide-render.jpg'
      critic_wide_source_digest=$(test_file_digest "$root/design/wireframe-wide.svg")
      critic_wide_render_digest=$(test_file_digest "$root/design/critic-wireframe-wide-render.jpg")
      set_record "$root" REVIEW.md 'Independent wide render binding' "source:design/wireframe-wide.svg | source_sha256:$critic_wide_source_digest | render:design/critic-wireframe-wide-render.jpg | render_sha256:$critic_wide_render_digest | viewport:1440x1600 | tool:critic-browser-rerender"
      set_record "$root" REVIEW.md 'Independent narrow render artifact' 'design/critic-wireframe-narrow-render.jpg'
      critic_narrow_source_digest=$(test_file_digest "$root/design/wireframe-narrow.svg")
      critic_narrow_render_digest=$(test_file_digest "$root/design/critic-wireframe-narrow-render.jpg")
      set_record "$root" REVIEW.md 'Independent narrow render binding' "source:design/wireframe-narrow.svg | source_sha256:$critic_narrow_source_digest | render:design/critic-wireframe-narrow-render.jpg | render_sha256:$critic_narrow_render_digest | viewport:390x1800 | tool:critic-browser-rerender"
      set_record "$root" REVIEW.md 'Independent interface render artifact' 'design/critic-interface-system-render.jpg'
      critic_system_source_digest=$(test_file_digest "$root/design/interface-system-specimen.html")
      critic_system_render_digest=$(test_file_digest "$root/design/critic-interface-system-render.jpg")
      set_record "$root" REVIEW.md 'Independent interface render binding' "source:design/interface-system-specimen.html | source_sha256:$critic_system_source_digest | render:design/critic-interface-system-render.jpg | render_sha256:$critic_system_render_digest | viewport:1440x1600,390x1800 | tool:critic-browser-rerender"
      set_record "$root" REVIEW.md 'Independent render tool/command' 'critic browser open each exact source at each viewport and save fresh screenshot captures'
      set_record "$root" REVIEW.md 'Independent render comparison' 'Fresh design/critic-wireframe-wide-render.jpg, design/critic-wireframe-narrow-render.jpg, and design/critic-interface-system-render.jpg were compared with maker evidence; no blank output, stale preview, mismatch, clipped state, hidden primitive, or generic substitution remained.'
      set_record "$root" REVIEW.md 'Research source coverage' 'SRC-006, SRC-007, SRC-008'
      set_record "$root" REVIEW.md 'Research observation coverage' 'OBS-006, OBS-007, OBS-008'
      set_record "$root" REVIEW.md 'Generic relabel challenge' 'The generic relabel test failed because removing the product evidence, enquiry constraints, and recovery sequence leaves an incoherent generic card page rather than the recorded FLOW-001.'
      set_record "$root" REVIEW.md 'Wide/narrow structural comparison' 'The wide artifact groups proof and action in paired regions, while the narrow artifact sequences evidence, disclosure, form, error, success, and recovery without losing FLOW-001 context.'
      set_record "$root" REVIEW.md 'Wireframe render inspection' 'The critic opened design/wireframe-wide.svg and design/wireframe-wide-render.jpg at 1440x1600, then design/wireframe-narrow.svg and design/wireframe-narrow-render.jpg at 390x1800, confirming that numbered regions, state frames, and constraints are visible.'
      set_record "$root" REVIEW.md 'Core-pattern coverage' 'The review exercised CTA hierarchy, trust proof, form input, validation error, disclosure return, loading state, success state, and recovery behavior against the source-backed system rules.'
      set_record "$root" REVIEW.md 'Rendered specimen inspection' 'The critic opened design/interface-system-specimen.html and design/interface-system-render.jpg at both recorded viewports and inspected hierarchy, semantic color, keyboard focus, form errors, disclosure, trust, and reduced-motion behavior.'
      set_record "$root" REVIEW.md 'Finding recheck evidence' 'All initially observed critical and major issues were corrected in the exact artifact paths above; rerunning the structural and rendered checks produced no open severe finding.'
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
  prepare_technical_decision "$root" "$mode"
  set_field "$root" implementation_verification passed
  set_field "$root" implementation_verification_ref PRODUCT.md#16b-implementation-and-verification
  fill_content "$root" PRODUCT.md implementation_verification
  mkdir -p "$root/product"
  printf '%s\n' \
    '<!doctype html><html><head><meta name="viewport" content="width=device-width"><title>Verified fixture</title></head><body>' \
    '<main><h1>Verified evidence-led fixture product</h1><p>This working slice presents practical proof and transparent constraints before a bounded enquiry.</p>' \
    '<form><label>Email <input type="email" required aria-describedby="help error"></label><p id="help">Used only to reply to this synthetic request.</p><p id="error" role="alert">Enter a valid address; your value remains available for recovery.</p><button type="submit">Continue</button></form>' \
    '<section aria-live="polite"><h2>Meaningful states</h2><p>Loading, empty, error, success, and recovery fixtures preserve context and expose a retry or next action.</p></section>' \
    '</main></body></html>' >"$root/product/index.html"
  set_record "$root" PRODUCT.md 'Implementation entry artifact' 'product/index.html'
  set_record "$root" PRODUCT.md 'Verification commands and results' 'Static parse, source-register validation, flow validation, state-fixture checks, and local smoke command all exited 0 and passed for this bounded fixture.'
  set_record "$root" PRODUCT.md 'Verified behavior and state IDs' 'FLOW-001; STATE-DEFAULT, STATE-LOADING, STATE-ERROR, STATE-SUCCESS, STATE-RECOVERY'
  set_record "$root" PRODUCT.md 'Responsive verification evidence' 'Wide behavior at 1440x1600 and narrow behavior at 390x1800 were inspected; hierarchy, form order, disclosure return, and recovery remained continuous.'
  set_record "$root" PRODUCT.md 'Accessibility verification evidence' 'Keyboard traversal, visible focus, programmatic labels, alert semantics, contrast, zoom/reflow, touch targets, and reduced-motion behavior passed the fixture inspection.'
  set_record "$root" PRODUCT.md 'Build and static-analysis result' 'passed'
  set_record "$root" PRODUCT.md 'Open implementation findings' 'none'
  set_record "$root" REVIEW.md 'Running product artifact' 'product/index.html'
  set_record "$root" REVIEW.md 'Evaluation commands and results' 'The independent critic reran static validation, source and flow checks, markup inspection, state coverage, and local smoke checks; every scoped command passed with exit 0.'
  set_record "$root" REVIEW.md 'Evaluated behavior and state IDs' 'FLOW-001; STATE-DEFAULT, STATE-LOADING, STATE-ERROR, STATE-SUCCESS, STATE-RECOVERY'
  set_record "$root" REVIEW.md 'Evaluated viewports' '1440x1600 wide and 390x1800 narrow'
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

echo "kaari flow tests passed: 19-step human/autonomous runs, mode switching, research substance, wireframes, interface system, actor separation, implementation, and release boundaries enforced"
