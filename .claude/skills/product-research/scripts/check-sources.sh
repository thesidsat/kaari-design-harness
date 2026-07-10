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
  if (source_seen[sid]++) report(sid " is duplicated")
  if (!present(title)) report(sid " is missing title")
  if (class !~ /^(primary_evidence|primary_authority|validated_research|public_user_signal|observed_product_reference|visual_inspiration|ai_generated_material)$/) report(sid " has invalid source_class")
  if (!present(publisher)) report(sid " is missing author/publisher/owner")
  if (!present(url)) report(sid " is missing url_or_path")
  if (present(url) && url !~ /^(https?:\/\/|doi:|urn:|file:|\.\.?\/)/) report(sid " url_or_path must be an http(s), DOI, URN, file, or explicit relative locator")
  if (!present(published)) report(sid " is missing publication/version date")
  if (present(published) && published !~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/ && published !~ /^[vV]?[0-9]+(\.[0-9]+){1,3}$/) report(sid " publication/version date must be ISO YYYY-MM-DD or a concrete version")
  if (!present(accessed)) report(sid " is missing access date")
  if (present(accessed) && accessed !~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/) report(sid " access date must be ISO YYYY-MM-DD")
  if (track !~ /^(user|sector|competitor|product_flow|visual|interface_system)$/) report(sid " has invalid track")
  if (!present(applicability)) report(sid " is missing applicability")
  if (!present(claim_ids)) report(sid " is missing claim_ids")
  if (!present(confidence_rationale)) report(sid " is missing confidence rationale")
  if (!present(limitations)) report(sid " is missing limitations")
  if (!present(access_constraints)) report(sid " is missing access constraints")
  if (!present(redistribution)) report(sid " is missing copyright/redistribution notes")
  source_claim_refs[sid]=claim_ids
  source_tracks[sid]=track
  if (track == "interface_system") {
    interface_source_count++
    interface_publishers[publisher]=1
    if (class == "observed_product_reference") interface_observed_product_count++
  }
  in_source=0
}
function reset_observation() {
  oid=osource=context=lens=observation=interpretation=relevance=observation_limits=not_copy=""
}
function finish_observation() {
  if (!in_observation) return
  observation_count++
  if (!present(oid) || !present(osource)) report("observation is missing id or source_id")
  if (observation_seen[oid]++) report(oid " is duplicated")
  if (present(osource) && !(osource in source_seen)) report(oid " references missing source " osource)
  if (!present(context)) report(oid " is missing visible_context")
  if (lens !~ /^(workflow|structure_content|visual_language|accessibility_resilience|interface_system)$/) report(oid " has invalid lens")
  if (!present(observation)) report(oid " is missing objective observation")
  if (!present(interpretation)) report(oid " is missing interpretation")
  if (!present(relevance)) report(oid " is missing product relevance")
  if (!present(observation_limits)) report(oid " is missing applicability/limitations")
  if (!present(not_copy)) report(oid " is missing anti-copy boundary")
  observation_sources[oid]=osource
  observation_lenses[oid]=lens
  if (lens == "interface_system") interface_observation_count++
  in_observation=0
}
function reset_claim() {
  cid=statement=decision_ids=source_ids=support=triangulation=claim_applicability=claim_rationale=owner=status=""
}
function finish_claim() {
  if (!in_claim) return
  claim_count++
  if (!present(cid) || !present(statement)) report("claim is missing id or statement")
  if (claim_seen[cid]++) report(cid " is duplicated")
  if (!present(decision_ids)) report(cid " is missing decision_ids")
  if (!present(source_ids)) report(cid " is missing source_ids")
  if (!present(support)) report(cid " is missing supporting evidence")
  if (triangulation !~ /^(triangulated|single_source|not_applicable)$/) report(cid " has invalid triangulation")
  if (!present(claim_applicability)) report(cid " is missing applicability")
  if (!present(claim_rationale)) report(cid " is missing confidence rationale")
  if (!present(owner)) report(cid " is missing owner")
  if (status !~ /^(supported|contested|unresolved|superseded)$/) report(cid " has invalid status")
  claim_source_refs[cid]=source_ids
  claim_observation_refs[cid]=support
  in_claim=0
}
function contains_id(value, wanted, parts, count, item_index) {
  count=split(value, parts, /[^A-Za-z0-9-]+/)
  for (item_index=1; item_index<=count; item_index++) {
    if (parts[item_index] == wanted) return 1
  }
  return 0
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
  for (publisher in interface_publishers) interface_publisher_count++
  if (interface_source_count < 3) report("at least three interface_system sources are required")
  if (interface_observed_product_count < 2) report("interface_system requires at least two observed_product_reference sources")
  if (interface_publisher_count < 3) report("interface_system sources require at least three independent publishers/owners")
  if (interface_observation_count < 3) report("at least three interface_system observations are required")

  for (sid in source_seen) {
    valid_ref_count=0
    part_count=split(source_claim_refs[sid], parts, /[^A-Za-z0-9-]+/)
    for (part_index=1; part_index<=part_count; part_index++) {
      ref=parts[part_index]
      if (ref == "") continue
      if (ref !~ /^CLM-[A-Za-z0-9-]+$/) {
        report(sid " claim_ids contains malformed claim reference " ref)
        continue
      }
      valid_ref_count++
      if (!(ref in claim_seen)) {
        report(sid " references missing claim " ref)
      } else if (!contains_id(claim_source_refs[ref], sid)) {
        report(sid " and " ref " do not reference each other")
      }
    }
    if (valid_ref_count < 1) report(sid " claim_ids has no valid claim reference")
  }

  for (cid in claim_seen) {
    valid_ref_count=0
    part_count=split(claim_source_refs[cid], parts, /[^A-Za-z0-9-]+/)
    for (part_index=1; part_index<=part_count; part_index++) {
      ref=parts[part_index]
      if (ref == "") continue
      if (ref !~ /^SRC-[A-Za-z0-9-]+$/) {
        report(cid " source_ids contains malformed source reference " ref)
        continue
      }
      valid_ref_count++
      if (!(ref in source_seen)) {
        report(cid " references missing source " ref)
      } else if (!contains_id(source_claim_refs[ref], cid)) {
        report(cid " and " ref " do not reference each other")
      }
    }
    if (valid_ref_count < 1) report(cid " source_ids has no valid source reference")

    valid_ref_count=0
    part_count=split(claim_observation_refs[cid], parts, /[^A-Za-z0-9-]+/)
    for (part_index=1; part_index<=part_count; part_index++) {
      ref=parts[part_index]
      if (ref == "") continue
      if (ref !~ /^OBS-[A-Za-z0-9-]+$/) {
        report(cid " supporting_evidence contains malformed observation reference " ref)
        continue
      }
      valid_ref_count++
      observation_claim_refs[ref]=1
      if (!(ref in observation_seen)) {
        report(cid " references missing observation " ref)
      } else if (!contains_id(claim_source_refs[cid], observation_sources[ref])) {
        report(cid " does not include source " observation_sources[ref] " for supporting observation " ref)
      }
    }
    if (valid_ref_count < 1) report(cid " supporting_evidence has no valid observation reference")
  }

  for (oid in observation_seen) {
    if (!(oid in observation_claim_refs)) report(oid " is not referenced by any claim")
    if (observation_lenses[oid] == "interface_system" &&
        source_tracks[observation_sources[oid]] != "interface_system") {
      report(oid " interface_system observation must reference an interface_system source")
    }
  }
  exit(errors ? 1 : 0)
}
' "$FILE"

echo "source register valid: $FILE"
