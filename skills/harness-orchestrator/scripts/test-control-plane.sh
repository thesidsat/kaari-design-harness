#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH='' cd "$(dirname "$0")" && pwd)
SKILL_ROOT=$(CDPATH='' cd "$SCRIPT_DIR/.." && pwd)
FIXTURES="$SCRIPT_DIR/../tests/fixtures"
WORK_ITEMS="$SCRIPT_DIR/../tests/work-items"
OUTPUT_FILE=$(mktemp "${TMPDIR:-/tmp}/kaari-control-plane.XXXXXX")
PORTABLE_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/kaari-installed-project.XXXXXX")
trap 'rm -f "$OUTPUT_FILE"; rm -rf "$PORTABLE_ROOT"' EXIT HUP INT TERM

sh "$SCRIPT_DIR/validate-lifecycle.sh"
mkdir -p "$PORTABLE_ROOT/source-layout/skills" "$PORTABLE_ROOT/claude-layout/.claude/skills" "$PORTABLE_ROOT/codex-home/skills"
touch "$PORTABLE_ROOT/AGENTS.md"
cp -R "$SKILL_ROOT" "$PORTABLE_ROOT/source-layout/skills/harness-orchestrator"
cp -R "$SKILL_ROOT" "$PORTABLE_ROOT/claude-layout/.claude/skills/harness-orchestrator"
cp -R "$SKILL_ROOT" "$PORTABLE_ROOT/codex-home/skills/harness-orchestrator"
sh "$PORTABLE_ROOT/source-layout/skills/harness-orchestrator/scripts/validate-lifecycle.sh" >/dev/null
sh "$PORTABLE_ROOT/claude-layout/.claude/skills/harness-orchestrator/scripts/validate-lifecycle.sh" >/dev/null
sh "$PORTABLE_ROOT/codex-home/skills/harness-orchestrator/scripts/validate-lifecycle.sh" >/dev/null

expect_pass() {
  if ! sh "$SCRIPT_DIR/validate-gate.sh" "$FIXTURES/$1" "$WORK_ITEMS/$2" >"$OUTPUT_FILE" 2>&1; then
    cat "$OUTPUT_FILE" >&2
    echo "expected fixture to pass: $1" >&2
    exit 1
  fi
}

expect_fail() {
  fixture=$1
  work_item_root="$WORK_ITEMS/$2"
  expected_message=$3
  expect_fail_at "$fixture" "$work_item_root" "$expected_message"
}

expect_fail_at() {
  fixture=$1
  work_item_root=$2
  expected_message=$3
  if sh "$SCRIPT_DIR/validate-gate.sh" "$FIXTURES/$fixture" "$work_item_root" >"$OUTPUT_FILE" 2>&1; then
    echo "expected fixture to fail: $fixture" >&2
    exit 1
  fi
  if ! grep -F "$expected_message" "$OUTPUT_FILE" >/dev/null; then
    cat "$OUTPUT_FILE" >&2
    echo "fixture $fixture did not fail for expected reason: $expected_message" >&2
    exit 1
  fi
}

expect_pass valid-existing-framework-human.yaml existing-framework
expect_pass valid-existing-stack-observation.yaml existing-stack-observation
expect_pass valid-greenfield-provisional.yaml greenfield-provisional
expect_pass valid-implementation.yaml implementation
expect_pass valid-release-human.yaml release

expect_fail invalid-framework-agent.yaml existing-framework "requires a named human decision"
expect_fail invalid-release-agent.yaml release "requires a named human decision"
expect_fail invalid-deployment-authorization.yaml deployment "cannot authorize deployment"
expect_fail invalid-same-reviewer.yaml implementation-self-review "producer and reviewer must be different identities"
expect_fail invalid-missing-implementation-evidence.yaml implementation "missing required evidence reference"
expect_fail invalid-duplicate-key.yaml existing-framework "duplicate gate field: actor_type"
expect_fail invalid-independent-review-contributor.yaml independent-review-contributor "must not be implementation contributors"
expect_fail invalid-state-downgrade.yaml existing-framework "mode does not match authoritative work-item state"
expect_fail invalid-artifact-digest.yaml implementation "artifact_digest does not match the registered artifact"
expect_fail invalid-evidence-digest.yaml release "evidence digest does not match file"
expect_fail invalid-expired-provisional.yaml greenfield-provisional "expires_at must be in the future"
expect_fail invalid-recorded-non-environment.yaml implementation "recorded may advance only"
expect_fail invalid-date.yaml existing-framework "decided_at must be an RFC3339 UTC timestamp"
expect_fail invalid-placeholder-actor.yaml release "actor_id must be a resolved identity"
expect_fail_at valid-release-human.yaml "$SCRIPT_DIR/../tests/invalid-work-items/unresolved-owner" "work-item owners must be resolved identities"
expect_fail_at invalid-prototype-framework-producer.yaml "$SCRIPT_DIR/../tests/invalid-work-items/prototype-framework" "registered primary agent"
expect_fail_at invalid-prototype-framework-reviewer.yaml "$SCRIPT_DIR/../tests/invalid-work-items/prototype-framework-reviewer" "prototype-builder cannot participate in a lifecycle gate"
expect_fail invalid-prototype-framework-actor.yaml existing-framework "prototype-builder cannot participate in a lifecycle gate"
expect_fail_at invalid-prototype-release-producer.yaml "$SCRIPT_DIR/../tests/invalid-work-items/prototype-release" "registered primary agent"
expect_fail_at invalid-prototype-release-reviewer.yaml "$SCRIPT_DIR/../tests/invalid-work-items/prototype-release-reviewer" "prototype-builder cannot participate in a lifecycle gate"
expect_fail invalid-prototype-release-actor.yaml release "prototype-builder cannot participate in a lifecycle gate"

cp -R "$WORK_ITEMS/release" "$PORTABLE_ROOT/release-tampered-evidence"
printf '\nTampered after review.\n' >>"$PORTABLE_ROOT/release-tampered-evidence/reviews/integration-review.md"
expect_fail_at valid-release-human.yaml "$PORTABLE_ROOT/release-tampered-evidence" "evidence digest does not match file"

cp -R "$WORK_ITEMS/release" "$PORTABLE_ROOT/release-symlink"
rm "$PORTABLE_ROOT/release-symlink/evaluations/release-readiness.md"
ln -s "$WORK_ITEMS/release/evaluations/release-readiness.md" "$PORTABLE_ROOT/release-symlink/evaluations/release-readiness.md"
expect_fail_at valid-release-human.yaml "$PORTABLE_ROOT/release-symlink" "must not contain symlinks"

cp -R "$WORK_ITEMS/implementation" "$PORTABLE_ROOT/implementation-empty-contributors"
awk '
  /^implementation_contributors:/ { print "implementation_contributors: []"; skipping = 1; next }
  skipping && /^  - / { next }
  { skipping = 0; print }
' "$WORK_ITEMS/implementation/work-item.yaml" >"$PORTABLE_ROOT/implementation-empty-contributors/work-item.yaml.tmp"
mv "$PORTABLE_ROOT/implementation-empty-contributors/work-item.yaml.tmp" "$PORTABLE_ROOT/implementation-empty-contributors/work-item.yaml"
expect_fail_at valid-implementation.yaml "$PORTABLE_ROOT/implementation-empty-contributors" "implementation_contributors must be non-empty"

echo "control-plane tests passed: state binding, framework, evidence, independence, deployment, and release guards"
