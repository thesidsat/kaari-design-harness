#!/usr/bin/env sh
set -eu

SKILL_DIR=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
CHECK="$SKILL_DIR/scripts/check-flow.sh"
TEST_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/kaari-flow-test.XXXXXX")
trap 'rm -rf "$TEST_ROOT"' EXIT HUP INT TERM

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
  sed -i.bak "s|^$key:.*|$key: $value|" "$root/KAARI-RUN.yaml"
  rm -f "$root/KAARI-RUN.yaml.bak"
}

set_record() {
  root=$1
  file=$2
  label=$3
  value=$4
  sed -i.bak "s|^- $label:.*|- $label: $value|" "$root/$file"
  rm -f "$root/$file.bak"
}

write_progress() {
  root=$1
  upto=$2
  current=$3
  awk -v upto="$upto" -v current="$current" '
  /^current_step:/ { print "current_step: " current; next }
  /^maker_identity:/ { print "maker_identity: maker-1"; next }
  /^critic_identity:/ { print "critic_identity: critic-1"; next }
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
  ' "$SKILL_DIR/assets/KAARI-RUN.yaml" >"$root/KAARI-RUN.yaml"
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
      print "Recorded evidence for " id " links observed facts, explicit assumptions, open unknowns, named owners, source or decision references, affected users, failure and recovery behavior, and a concrete acceptance check for independent review."
      print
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
  sed -i.bak "s|<!-- kaari-step:$id status:pending -->|<!-- kaari-step:$id status:complete -->|" "$root/$file"
  rm -f "$root/$file.bak"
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

complete_research_records() {
  root=$1
  for track in user sector competitor product_flow visual; do
    sed -i.bak "s/<!-- kaari-track:$track status:pending -->/<!-- kaari-track:$track status:complete -->/" "$root/RESEARCH.md"
    rm -f "$root/RESEARCH.md.bak"
  done
  for territory in 1 2 3; do
    sed -i.bak "s/<!-- kaari-territory:$territory status:pending -->/<!-- kaari-territory:$territory status:complete -->/" "$root/RESEARCH.md"
    rm -f "$root/RESEARCH.md.bak"
  done
  set_record "$root" RESEARCH.md 'User track source IDs' 'SRC-001'
  set_record "$root" RESEARCH.md 'Sector track source IDs' 'SRC-002'
  set_record "$root" RESEARCH.md 'Competitor track source IDs' 'SRC-003'
  set_record "$root" RESEARCH.md 'Product flow track source IDs' 'SRC-004'
  set_record "$root" RESEARCH.md 'Visual track source IDs' 'SRC-005'
  set_record "$root" RESEARCH.md 'Territory 1 source IDs' 'SRC-003, SRC-005'
  set_record "$root" RESEARCH.md 'Territory 2 source IDs' 'SRC-001, SRC-005'
  set_record "$root" RESEARCH.md 'Territory 3 source IDs' 'SRC-002, SRC-004'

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
  while IFS='|' read -r id title class track; do
    printf '%s\n' \
      "  - id: \"$id\"" \
      "    title: \"$title\"" \
      "    source_class: \"$class\"" \
      '    source_subtype: "fixture"' \
      '    author_publisher_owner: "Fixture publisher"' \
      "    url_or_path: \"https://example.com/$id\"" \
      '    publication_or_version_date: "2026-07-01"' \
      '    accessed_at: "2026-07-10"' \
      "    track: \"$track\"" \
      '    jurisdiction: "test"' \
      '    audience_and_context: "Synthetic validator fixture"' \
      '    applicability: "Only this synthetic cross-runtime test"' \
      '    claim_ids: ["CLM-001"]' \
      '    confidence:' \
      '      level: "medium"' \
      '      rationale: "Directly supports one bounded fixture observation."' \
      '    limitations: ["Synthetic and not product evidence"]' \
      '    contradictions: ["None observed in fixture scope"]' \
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
SRC-001|User evidence fixture|primary_evidence|user
SRC-002|Sector authority fixture|primary_authority|sector
SRC-003|Competitor observation fixture|observed_product_reference|competitor
SRC-004|Product flow fixture|observed_product_reference|product_flow
SRC-005|Visual reference fixture|visual_inspiration|visual
EOF
  printf '%s\n' \
    'observations:' \
    '  - id: "OBS-001"' \
    '    source_id: "SRC-004"' \
    '    research_question_or_decision_ids: ["DEC-001"]' \
    '    visible_context: "Synthetic recovery state"' \
    '    lens: "workflow"' \
    '    observation: "The fixture exposes a visible recovery action."' \
    '    interpretation: "Recovery is part of the primary workflow contract."' \
    '    product_relevance: "Supports the recorded fixture direction."' \
    '    works: "Recovery remains visible"' \
    '    fails: "No real-user validation"' \
    '    inaccessible_or_unverified: "Authenticated behavior is not tested"' \
    '    applicability_and_limitations: "Synthetic observation only"' \
    '    pattern_to_learn_from: "Keep recovery adjacent to failure"' \
    '    element_not_to_copy: "No source composition or trade dress"' \
    '' \
    'claims:' \
    '  - id: "CLM-001"' \
    '    statement: "Recovery evidence must remain visible in this fixture."' \
    '    decision_ids: ["DEC-001"]' \
    '    source_ids: ["SRC-001", "SRC-002", "SRC-003", "SRC-004", "SRC-005"]' \
    '    supporting_evidence: ["OBS-001"]' \
    '    contradicting_evidence: ["No direct user evidence"]' \
    '    triangulation: "triangulated"' \
    '    applicability: "Synthetic validator fixture only"' \
    '    confidence:' \
    '      level: "medium"' \
    '      rationale: "Multiple fixture sources support the bounded claim."' \
    '    owner: "maker-1"' \
    '    status: "supported"' >>"$root/SOURCES.yaml"
}

prepare_step5() {
  root=$1
  write_progress "$root" 5 6
  mark_prefix "$root" 5
  set_field "$root" decision_owner human-product-owner
  set_field "$root" research_gate approved
  set_field "$root" research_decision_ref RESEARCH.md#named-human-decision
  set_field "$root" research_critic_review passed
  set_record "$root" RESEARCH.md 'Gate decision owner' human-product-owner
  set_record "$root" RESEARCH.md 'Gate scope' 'selected-direction-v1'
  set_record "$root" RESEARCH.md 'Gate rationale' 'fixture evidence supports this scope'
  set_record "$root" RESEARCH.md 'Gate timestamp' '2026-07-10T12:00:00Z'
  complete_research_records "$root"
  sed -i.bak 's/<!-- kaari-decision:research status:pending -->/<!-- kaari-decision:research status:approved -->/' "$root/RESEARCH.md"
  rm -f "$root/RESEARCH.md.bak"
  sed -i.bak 's/<!-- kaari-checkpoint:research_synthesis_critique status:pending by:unresolved -->/<!-- kaari-checkpoint:research_synthesis_critique status:complete by:critic-1 -->/' "$root/REVIEW.md"
  rm -f "$root/REVIEW.md.bak"
  fill_content "$root" REVIEW.md research_synthesis_critique
}

new_fixture initial
sh "$CHECK" "$TEST_ROOT/initial" >/dev/null

new_fixture skipped
write_progress "$TEST_ROOT/skipped" 1 3
mark_prefix "$TEST_ROOT/skipped" 1
if sh "$CHECK" "$TEST_ROOT/skipped" >/dev/null 2>&1; then
  echo "flow validator accepted a skipped step" >&2
  exit 1
fi

new_fixture untouched-paperwork
write_progress "$TEST_ROOT/untouched-paperwork" 19 19
if sh "$CHECK" "$TEST_ROOT/untouched-paperwork" >/dev/null 2>&1; then
  echo "flow validator accepted untouched templates as completed evidence" >&2
  exit 1
fi

new_fixture marker-only
write_progress "$TEST_ROOT/marker-only" 1 2
sed -i.bak 's/<!-- kaari-step:feature_intent status:pending -->/<!-- kaari-step:feature_intent status:complete -->/; /<!-- kaari-placeholder:feature_intent -->/d' "$TEST_ROOT/marker-only/PRODUCT.md"
rm -f "$TEST_ROOT/marker-only/PRODUCT.md.bak"
if sh "$CHECK" "$TEST_ROOT/marker-only" >/dev/null 2>&1; then
  echo "flow validator accepted marker-only evidence without new content" >&2
  exit 1
fi

new_fixture early-code
mkdir -p "$TEST_ROOT/early-code/product"
printf '%s\n' 'console.log("too early")' >"$TEST_ROOT/early-code/product/app.js"
if sh "$CHECK" "$TEST_ROOT/early-code" >/dev/null 2>&1; then
  echo "flow validator accepted implementation before step 16" >&2
  exit 1
fi

new_fixture step5
prepare_step5 "$TEST_ROOT/step5"
sh "$CHECK" "$TEST_ROOT/step5" >/dev/null

cp -R "$TEST_ROOT/step5" "$TEST_ROOT/self-approved"
set_field "$TEST_ROOT/self-approved" decision_owner maker-1
if sh "$CHECK" "$TEST_ROOT/self-approved" >/dev/null 2>&1; then
  echo "flow validator accepted maker self-approval at step 5" >&2
  exit 1
fi

cp -R "$TEST_ROOT/step5" "$TEST_ROOT/bad-anchor"
set_field "$TEST_ROOT/bad-anchor" research_decision_ref RESEARCH.md#does-not-exist
if sh "$CHECK" "$TEST_ROOT/bad-anchor" >/dev/null 2>&1; then
  echo "flow validator accepted a decision reference with a missing anchor" >&2
  exit 1
fi

cp -R "$TEST_ROOT/step5" "$TEST_ROOT/no-sources"
rm "$TEST_ROOT/no-sources/SOURCES.yaml"
if sh "$CHECK" "$TEST_ROOT/no-sources" >/dev/null 2>&1; then
  echo "flow validator accepted research synthesis without SOURCES.yaml" >&2
  exit 1
fi

new_fixture step16
write_progress "$TEST_ROOT/step16" 16 17
mark_prefix "$TEST_ROOT/step16" 16
set_field "$TEST_ROOT/step16" decision_owner human-product-owner
set_field "$TEST_ROOT/step16" technical_owner human-technical-owner
set_field "$TEST_ROOT/step16" research_gate approved
set_field "$TEST_ROOT/step16" research_decision_ref RESEARCH.md#named-human-decision
set_field "$TEST_ROOT/step16" research_critic_review passed
set_field "$TEST_ROOT/step16" assumption_review passed
set_field "$TEST_ROOT/step16" accessibility_review passed
set_field "$TEST_ROOT/step16" technical_gate approved
set_field "$TEST_ROOT/step16" technical_decision_ref PRODUCT.md#16a-technical-environment-decision
set_field "$TEST_ROOT/step16" implementation_verification passed
set_field "$TEST_ROOT/step16" implementation_verification_ref PRODUCT.md#16b-implementation-and-verification
set_record "$TEST_ROOT/step16" RESEARCH.md 'Gate decision owner' human-product-owner
set_record "$TEST_ROOT/step16" RESEARCH.md 'Gate scope' 'selected-direction-v1'
set_record "$TEST_ROOT/step16" RESEARCH.md 'Gate rationale' 'fixture evidence supports this scope'
set_record "$TEST_ROOT/step16" RESEARCH.md 'Gate timestamp' '2026-07-10T12:00:00Z'
set_record "$TEST_ROOT/step16" PRODUCT.md 'Technical gate owner' human-technical-owner
set_record "$TEST_ROOT/step16" PRODUCT.md 'Technical gate scope' 'fixture-static-build-v1'
set_record "$TEST_ROOT/step16" PRODUCT.md 'Technical gate rationale' 'approved for isolated fixture'
set_record "$TEST_ROOT/step16" PRODUCT.md 'Technical gate timestamp' '2026-07-10T12:05:00Z'
complete_research_records "$TEST_ROOT/step16"
sed -i.bak 's/<!-- kaari-decision:research status:pending -->/<!-- kaari-decision:research status:approved -->/' "$TEST_ROOT/step16/RESEARCH.md"
rm -f "$TEST_ROOT/step16/RESEARCH.md.bak"
sed -i.bak 's/<!-- kaari-checkpoint:research_synthesis_critique status:pending by:unresolved -->/<!-- kaari-checkpoint:research_synthesis_critique status:complete by:critic-1 -->/' "$TEST_ROOT/step16/REVIEW.md"
rm -f "$TEST_ROOT/step16/REVIEW.md.bak"
fill_content "$TEST_ROOT/step16" REVIEW.md research_synthesis_critique
sed -i.bak 's/<!-- kaari-decision:technical status:pending -->/<!-- kaari-decision:technical status:approved -->/' "$TEST_ROOT/step16/PRODUCT.md"
rm -f "$TEST_ROOT/step16/PRODUCT.md.bak"
fill_content "$TEST_ROOT/step16" PRODUCT.md implementation_verification
if sh "$CHECK" "$TEST_ROOT/step16" >/dev/null 2>&1; then
  echo "flow validator accepted step 16 without implementation files" >&2
  exit 1
fi
mkdir -p "$TEST_ROOT/step16/product"
printf '%s\n' 'placeholder' >"$TEST_ROOT/step16/product/.keep"
if sh "$CHECK" "$TEST_ROOT/step16" >/dev/null 2>&1; then
  echo "flow validator accepted a dotfile as implementation" >&2
  exit 1
fi
printf '%s\n' '<main>verified fixture</main>' >"$TEST_ROOT/step16/product/index.html"
sh "$CHECK" "$TEST_ROOT/step16" >/dev/null

echo "kaari flow tests passed: order, evidence markers, actor separation, research, and implementation enforced"
