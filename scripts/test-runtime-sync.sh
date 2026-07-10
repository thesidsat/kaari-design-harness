#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
TEST_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/kaari-runtime-sync.XXXXXX")
trap 'rm -rf "$TEST_ROOT"' EXIT HUP INT TERM

mkdir -p "$TEST_ROOT/scripts" "$TEST_ROOT/runtimes"
cp "$ROOT/scripts/sync-runtimes.sh" "$TEST_ROOT/scripts/sync-runtimes.sh"
cp -R "$ROOT/agents" "$TEST_ROOT/agents"
cp -R "$ROOT/skills" "$TEST_ROOT/skills"
cp -R "$ROOT/runtimes/claude" "$TEST_ROOT/runtimes/claude"

sh "$TEST_ROOT/scripts/sync-runtimes.sh" >/dev/null
test -f "$TEST_ROOT/.claude/agents/prototype-builder.md" || {
  echo "runtime sync test did not establish the managed prototype agent" >&2
  exit 1
}

user_file="$TEST_ROOT/.claude/skills/harness-orchestrator/user-notes.md"
printf '%s\n' 'This file belongs to the user.' >"$user_file"

rm "$TEST_ROOT/agents/prototype-builder.md"
awk '$0 != "agent prototype-builder.md"' \
  "$TEST_ROOT/runtimes/claude/managed-names.txt" \
  >"$TEST_ROOT/runtimes/claude/managed-names.txt.next"
mv "$TEST_ROOT/runtimes/claude/managed-names.txt.next" \
  "$TEST_ROOT/runtimes/claude/managed-names.txt"

sh "$TEST_ROOT/scripts/sync-runtimes.sh" >/dev/null
test ! -e "$TEST_ROOT/.claude/agents/prototype-builder.md" || {
  echo "runtime sync retained a retired Kaari-owned file" >&2
  exit 1
}
test -f "$user_file" || {
  echo "runtime sync removed an unlisted user file from a managed skill" >&2
  exit 1
}

prepare_runtime_repo() {
  prepared_root=$1
  mkdir -p "$prepared_root/scripts" "$prepared_root/runtimes"
  cp "$ROOT/scripts/sync-runtimes.sh" "$prepared_root/scripts/sync-runtimes.sh"
  cp -R "$ROOT/agents" "$prepared_root/agents"
  cp -R "$ROOT/skills" "$prepared_root/skills"
  cp -R "$ROOT/runtimes/claude" "$prepared_root/runtimes/claude"
  sh "$prepared_root/scripts/sync-runtimes.sh" >/dev/null
}

directory_link_root="$TEST_ROOT/directory-link-repo"
outside_skill="$TEST_ROOT/outside-skill"
directory_link_log="$TEST_ROOT/directory-link.log"
prepare_runtime_repo "$directory_link_root"
mkdir -p "$outside_skill"
cp "$directory_link_root/.claude/skills/harness-prototype-sandbox/SKILL.md" "$outside_skill/SKILL.md"
cp "$outside_skill/SKILL.md" "$outside_skill/SKILL.md.before"
rm -rf "$directory_link_root/.claude/skills/harness-prototype-sandbox"
ln -s "$outside_skill" "$directory_link_root/.claude/skills/harness-prototype-sandbox"
rm -rf "$directory_link_root/skills/harness-prototype-sandbox"
awk '$0 != "skill harness-prototype-sandbox"' \
  "$directory_link_root/runtimes/claude/managed-names.txt" \
  >"$directory_link_root/runtimes/claude/managed-names.txt.next"
mv "$directory_link_root/runtimes/claude/managed-names.txt.next" \
  "$directory_link_root/runtimes/claude/managed-names.txt"
if sh "$directory_link_root/scripts/sync-runtimes.sh" >"$directory_link_log" 2>&1; then
  echo "runtime sync followed a managed directory symlink while pruning" >&2
  exit 1
fi
grep -F "must not contain symlinks" "$directory_link_log" >/dev/null || {
  echo "runtime sync did not report the managed directory symlink" >&2
  exit 1
}
cmp -s "$outside_skill/SKILL.md" "$outside_skill/SKILL.md.before" || {
  echo "runtime sync changed a file outside .claude through a directory symlink" >&2
  exit 1
}

file_link_root="$TEST_ROOT/file-link-repo"
outside_agent="$TEST_ROOT/outside-agent.md"
file_link_log="$TEST_ROOT/file-link.log"
prepare_runtime_repo "$file_link_root"
cp "$file_link_root/.claude/agents/prototype-builder.md" "$outside_agent"
cp "$outside_agent" "$outside_agent.before"
rm "$file_link_root/.claude/agents/prototype-builder.md"
ln -s "$outside_agent" "$file_link_root/.claude/agents/prototype-builder.md"
printf '%s\n' '# canonical source changed' >>"$file_link_root/agents/prototype-builder.md"
if sh "$file_link_root/scripts/sync-runtimes.sh" >"$file_link_log" 2>&1; then
  echo "runtime sync followed a managed file symlink while copying" >&2
  exit 1
fi
grep -F "must not contain symlinks" "$file_link_log" >/dev/null || {
  echo "runtime sync did not report the managed file symlink" >&2
  exit 1
}
cmp -s "$outside_agent" "$outside_agent.before" || {
  echo "runtime sync changed a file outside .claude through a file symlink" >&2
  exit 1
}

hardlink_root="$TEST_ROOT/hardlink-repo"
outside_hardlink="$TEST_ROOT/outside-hardlink.md"
prepare_runtime_repo "$hardlink_root"
cp "$hardlink_root/.claude/agents/prototype-builder.md" "$outside_hardlink"
cp "$outside_hardlink" "$outside_hardlink.before"
rm "$hardlink_root/.claude/agents/prototype-builder.md"
ln "$outside_hardlink" "$hardlink_root/.claude/agents/prototype-builder.md"
printf '%s\n' '# canonical hardlink test change' >>"$hardlink_root/agents/prototype-builder.md"
sh "$hardlink_root/scripts/sync-runtimes.sh" >/dev/null
cmp -s "$outside_hardlink" "$outside_hardlink.before" || {
  echo "runtime sync overwrote an external hardlink target" >&2
  exit 1
}
grep -F '# canonical hardlink test change' \
  "$hardlink_root/.claude/agents/prototype-builder.md" >/dev/null || {
  echo "runtime sync did not atomically replace the managed hardlink" >&2
  exit 1
}

manifest_link_root="$TEST_ROOT/manifest-link-repo"
outside_manifest="$TEST_ROOT/outside-managed-files"
manifest_link_log="$TEST_ROOT/manifest-link.log"
prepare_runtime_repo "$manifest_link_root"
cp "$manifest_link_root/.claude/.kaari-managed-files" "$outside_manifest"
cp "$outside_manifest" "$outside_manifest.before"
rm "$manifest_link_root/.claude/.kaari-managed-files"
ln -s "$outside_manifest" "$manifest_link_root/.claude/.kaari-managed-files"
if sh "$manifest_link_root/scripts/sync-runtimes.sh" >"$manifest_link_log" 2>&1; then
  echo "runtime sync accepted a symlinked ownership manifest" >&2
  exit 1
fi
grep -F "managed-file manifest must not be a symlink" "$manifest_link_log" >/dev/null || {
  echo "runtime sync did not report the symlinked ownership manifest" >&2
  exit 1
}
cmp -s "$outside_manifest" "$outside_manifest.before" || {
  echo "runtime sync changed an external manifest target" >&2
  exit 1
}

upgrade_root="$TEST_ROOT/upgrade-collision-repo"
upgrade_log="$TEST_ROOT/upgrade-collision.log"
upgrade_user_file="$upgrade_root/.claude/skills/harness-orchestrator/future-resource.md"
prepare_runtime_repo "$upgrade_root"
printf '%s\n' 'user-owned-content' >"$upgrade_user_file"
printf '%s\n' 'new-kaari-content' >"$upgrade_root/skills/harness-orchestrator/future-resource.md"
if sh "$upgrade_root/scripts/sync-runtimes.sh" >"$upgrade_log" 2>&1; then
  echo "runtime sync claimed an existing unlisted path for a new Kaari file" >&2
  exit 1
fi
grep -F "refusing to overwrite unowned Claude file" "$upgrade_log" >/dev/null || {
  echo "runtime sync did not report the new-file ownership collision" >&2
  exit 1
}
grep -Fqx 'user-owned-content' "$upgrade_user_file" || {
  echo "runtime sync overwrote an unlisted user file during upgrade" >&2
  exit 1
}

metachar_root="$TEST_ROOT/project[copy]"
prepare_runtime_repo "$metachar_root"
test -f "$metachar_root/.claude/skills/harness-orchestrator/SKILL.md" || {
  echo "runtime sync failed when the repository path contained regex metacharacters" >&2
  exit 1
}

echo "runtime sync tests passed: ownership pruning, user preservation, collision refusal, symlink rejection, atomic replacement, and metacharacter paths"
