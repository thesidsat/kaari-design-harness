#!/usr/bin/env sh
set -eu

FILE=${1:-SOURCES.yaml}
test -f "$FILE" || { echo "source check: missing $FILE" >&2; exit 1; }

awk '
function clean(line, prefix, value) {
  value=line
  sub(prefix, "", value)
  gsub(/^"|"$/, "", value)
  return value
}
function present(value) { return value != "" && value != "[]" && value != "unresolved" }
function report(message) { print "source check: " message > "/dev/stderr"; errors++ }
function reset_source() {
  sid=title=class=publisher=url=published=accessed=track=applicability=claim_ids=""
  confidence_rationale=limitations=access_constraints=redistribution=""
}
function finish_source() {
  if (!in_source) return
  source_count++
  if (!present(sid)) report("source is missing id")
  if (!present(title)) report(sid " is missing title")
  if (class !~ /^(primary_evidence|primary_authority|validated_research|public_user_signal|observed_product_reference|visual_inspiration|ai_generated_material)$/) report(sid " has invalid source_class")
  if (!present(publisher)) report(sid " is missing author/publisher/owner")
  if (!present(url)) report(sid " is missing url_or_path")
  if (!present(published)) report(sid " is missing publication/version date")
  if (!present(accessed)) report(sid " is missing access date")
  if (track !~ /^(user|sector|competitor|product_flow|visual)$/) report(sid " has invalid track")
  if (!present(applicability)) report(sid " is missing applicability")
  if (!present(claim_ids)) report(sid " is missing claim_ids")
  if (!present(confidence_rationale)) report(sid " is missing confidence rationale")
  if (!present(limitations)) report(sid " is missing limitations")
  if (!present(access_constraints)) report(sid " is missing access constraints")
  if (!present(redistribution)) report(sid " is missing copyright/redistribution notes")
  in_source=0
}
function reset_observation() {
  oid=osource=context=lens=observation=interpretation=relevance=observation_limits=not_copy=""
}
function finish_observation() {
  if (!in_observation) return
  observation_count++
  if (!present(oid) || !present(osource)) report("observation is missing id or source_id")
  if (!present(context)) report(oid " is missing visible_context")
  if (lens !~ /^(workflow|structure_content|visual_language|accessibility_resilience)$/) report(oid " has invalid lens")
  if (!present(observation)) report(oid " is missing objective observation")
  if (!present(interpretation)) report(oid " is missing interpretation")
  if (!present(relevance)) report(oid " is missing product relevance")
  if (!present(observation_limits)) report(oid " is missing applicability/limitations")
  if (!present(not_copy)) report(oid " is missing anti-copy boundary")
  in_observation=0
}
function reset_claim() {
  cid=statement=decision_ids=source_ids=support=triangulation=claim_applicability=claim_rationale=owner=status=""
}
function finish_claim() {
  if (!in_claim) return
  claim_count++
  if (!present(cid) || !present(statement)) report("claim is missing id or statement")
  if (!present(decision_ids)) report(cid " is missing decision_ids")
  if (!present(source_ids)) report(cid " is missing source_ids")
  if (!present(support)) report(cid " is missing supporting evidence")
  if (triangulation !~ /^(triangulated|single_source|not_applicable)$/) report(cid " has invalid triangulation")
  if (!present(claim_applicability)) report(cid " is missing applicability")
  if (!present(claim_rationale)) report(cid " is missing confidence rationale")
  if (!present(owner)) report(cid " is missing owner")
  if (status !~ /^(supported|contested|unresolved|superseded)$/) report(cid " has invalid status")
  in_claim=0
}
$0 == "sources:" { section="sources"; next }
$0 == "observations:" { finish_source(); section="observations"; next }
$0 == "claims:" { finish_observation(); section="claims"; next }
section == "sources" && /^  - id:/ { finish_source(); reset_source(); in_source=1; sid=clean($0, "^  - id:[[:space:]]*"); next }
section == "sources" && /^    title:/ { title=clean($0, "^    title:[[:space:]]*"); next }
section == "sources" && /^    source_class:/ { class=clean($0, "^    source_class:[[:space:]]*"); next }
section == "sources" && /^    author_publisher_owner:/ { publisher=clean($0, "^    author_publisher_owner:[[:space:]]*"); next }
section == "sources" && /^    url_or_path:/ { url=clean($0, "^    url_or_path:[[:space:]]*"); next }
section == "sources" && /^    publication_or_version_date:/ { published=clean($0, "^    publication_or_version_date:[[:space:]]*"); next }
section == "sources" && /^    accessed_at:/ { accessed=clean($0, "^    accessed_at:[[:space:]]*"); next }
section == "sources" && /^    track:/ { track=clean($0, "^    track:[[:space:]]*"); next }
section == "sources" && /^    applicability:/ { applicability=clean($0, "^    applicability:[[:space:]]*"); next }
section == "sources" && /^    claim_ids:/ { claim_ids=clean($0, "^    claim_ids:[[:space:]]*"); next }
section == "sources" && /^      rationale:/ { confidence_rationale=clean($0, "^      rationale:[[:space:]]*"); next }
section == "sources" && /^    limitations:/ { limitations=clean($0, "^    limitations:[[:space:]]*"); next }
section == "sources" && /^    access_constraints:/ { access_constraints=clean($0, "^    access_constraints:[[:space:]]*"); next }
section == "sources" && /^      redistribution:/ { redistribution=clean($0, "^      redistribution:[[:space:]]*"); next }
section == "observations" && /^  - id:/ { finish_observation(); reset_observation(); in_observation=1; oid=clean($0, "^  - id:[[:space:]]*"); next }
section == "observations" && /^    source_id:/ { osource=clean($0, "^    source_id:[[:space:]]*"); next }
section == "observations" && /^    visible_context:/ { context=clean($0, "^    visible_context:[[:space:]]*"); next }
section == "observations" && /^    lens:/ { lens=clean($0, "^    lens:[[:space:]]*"); next }
section == "observations" && /^    observation:/ { observation=clean($0, "^    observation:[[:space:]]*"); next }
section == "observations" && /^    interpretation:/ { interpretation=clean($0, "^    interpretation:[[:space:]]*"); next }
section == "observations" && /^    product_relevance:/ { relevance=clean($0, "^    product_relevance:[[:space:]]*"); next }
section == "observations" && /^    applicability_and_limitations:/ { observation_limits=clean($0, "^    applicability_and_limitations:[[:space:]]*"); next }
section == "observations" && /^    element_not_to_copy:/ { not_copy=clean($0, "^    element_not_to_copy:[[:space:]]*"); next }
section == "claims" && /^  - id:/ { finish_claim(); reset_claim(); in_claim=1; cid=clean($0, "^  - id:[[:space:]]*"); next }
section == "claims" && /^    statement:/ { statement=clean($0, "^    statement:[[:space:]]*"); next }
section == "claims" && /^    decision_ids:/ { decision_ids=clean($0, "^    decision_ids:[[:space:]]*"); next }
section == "claims" && /^    source_ids:/ { source_ids=clean($0, "^    source_ids:[[:space:]]*"); next }
section == "claims" && /^    supporting_evidence:/ { support=clean($0, "^    supporting_evidence:[[:space:]]*"); next }
section == "claims" && /^    triangulation:/ { triangulation=clean($0, "^    triangulation:[[:space:]]*"); next }
section == "claims" && /^    applicability:/ { claim_applicability=clean($0, "^    applicability:[[:space:]]*"); next }
section == "claims" && /^      rationale:/ { claim_rationale=clean($0, "^      rationale:[[:space:]]*"); next }
section == "claims" && /^    owner:/ { owner=clean($0, "^    owner:[[:space:]]*"); next }
section == "claims" && /^    status:/ { status=clean($0, "^    status:[[:space:]]*"); next }
END {
  finish_source(); finish_observation(); finish_claim()
  if (source_count < 2) report("at least two independent sources are required")
  if (observation_count < 1) report("at least one registered observation is required")
  if (claim_count < 1) report("at least one registered claim is required")
  exit(errors ? 1 : 0)
}
' "$FILE"

echo "source register valid: $FILE"
