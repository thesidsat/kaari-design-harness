#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
SOURCE_MANIFEST="$ROOT/runtimes/claude/managed-names.txt"
DESTINATION_MANIFEST="$ROOT/.claude/.kaari-managed-names"
DESTINATION_FILE_MANIFEST="$ROOT/.claude/.kaari-managed-files"

test -f "$SOURCE_MANIFEST" || { echo "missing Claude ownership manifest: $SOURCE_MANIFEST" >&2; exit 1; }
test ! -L "$SOURCE_MANIFEST" || { echo "Claude source ownership manifest must not be a symlink: $SOURCE_MANIFEST" >&2; exit 1; }

fail() {
  echo "runtime sync: $1" >&2
  exit 1
}

print_managed_files() {
  (
    cd "$ROOT"
    for source in agents/*.md; do
      name=$(basename "$source")
      test "$name" != README.md || continue
      printf 'agents/%s\n' "$name"
    done
    find skills -type f -print
  ) | LC_ALL=C sort
}

case ${1:-} in
  --print-managed-files)
    test "$#" -eq 1 || { echo "usage: $0 [--print-managed-files]" >&2; exit 2; }
    print_managed_files
    exit 0
    ;;
  '') ;;
  *) echo "usage: $0 [--print-managed-files]" >&2; exit 2 ;;
esac

test "$#" -eq 0 || { echo "usage: $0 [--print-managed-files]" >&2; exit 2; }

test ! -L "$ROOT/.claude" || fail ".claude must not be a symlink"
mkdir -p "$ROOT/.claude"
test ! -L "$DESTINATION_MANIFEST" || fail "Claude ownership manifest must not be a symlink"
test ! -L "$DESTINATION_FILE_MANIFEST" || fail "Claude managed-file manifest must not be a symlink"

validate_managed_path() {
  managed_path=$1
  test -n "$managed_path" || fail "empty entry in Claude managed-file manifest"
  case "$managed_path" in
    agents/*|skills/*) ;;
    *) fail "invalid Claude managed-file path: $managed_path" ;;
  esac
  case "$managed_path" in
    *[!A-Za-z0-9._/-]*|../*|*/../*|*/..|./*|*/./*|*/.|*//*)
      fail "unsafe Claude managed-file path: $managed_path"
      ;;
  esac
}

reject_destination_symlinks() {
  destination_relative=$1
  destination_cursor="$ROOT/.claude"
  test ! -L "$destination_cursor" || fail ".claude must not be a symlink"
  saved_ifs=$IFS
  IFS=/
  for destination_component in $destination_relative; do
    destination_cursor="$destination_cursor/$destination_component"
    test ! -L "$destination_cursor" || fail "managed destination must not contain symlinks: $destination_relative"
  done
  IFS=$saved_ifs
}

copy_atomic() {
  copy_source=$1
  copy_relative=$2
  copy_destination="$ROOT/.claude/$copy_relative"
  copy_directory=$(dirname "$copy_destination")

  reject_destination_symlinks "$copy_relative"
  mkdir -p "$copy_directory"
  reject_destination_symlinks "$copy_relative"
  if test -e "$copy_destination" && test ! -f "$copy_destination"; then
    fail "managed file destination is not a regular file: $copy_relative"
  fi

  copy_temporary=$(mktemp "$copy_directory/.kaari-sync.XXXXXX") || fail "could not create temporary file for $copy_relative"
  if ! cp -p "$copy_source" "$copy_temporary"; then
    rm -f "$copy_temporary"
    fail "could not stage managed file: $copy_relative"
  fi
  if ! mv -f "$copy_temporary" "$copy_destination"; then
    rm -f "$copy_temporary"
    fail "could not replace managed file: $copy_relative"
  fi
}

NEW_FILE_MANIFEST=$(mktemp "${TMPDIR:-/tmp}/kaari-managed-files.XXXXXX")
trap 'rm -f "$NEW_FILE_MANIFEST"' EXIT HUP INT TERM
print_managed_files >"$NEW_FILE_MANIFEST"
while IFS= read -r managed_path; do
  validate_managed_path "$managed_path"
done <"$NEW_FILE_MANIFEST"

is_managed() {
  test -f "$DESTINATION_MANIFEST" && grep -Fqx "$1 $2" "$DESTINATION_MANIFEST"
}

is_managed_file() {
  test -f "$DESTINATION_FILE_MANIFEST" && grep -Fqx "$1" "$DESTINATION_FILE_MANIFEST"
}

collision=false
for source in "$ROOT"/agents/*.md; do
  name=$(basename "$source")
  test "$name" != README.md || continue
  reject_destination_symlinks "agents/$name"
  destination="$ROOT/.claude/agents/$name"
  if test -e "$destination" && ! is_managed agent "$name"; then
    echo "refusing to overwrite unowned Claude agent: $destination" >&2
    collision=true
  fi
done

for source in "$ROOT"/skills/*; do
  test -d "$source" || continue
  name=$(basename "$source")
  reject_destination_symlinks "skills/$name"
  destination="$ROOT/.claude/skills/$name"
  if test -e "$destination" && ! is_managed skill "$name"; then
    echo "refusing to overwrite unowned Claude skill: $destination" >&2
    collision=true
  fi
done

reject_destination_symlinks "skills/INDEX.md"
if test -e "$ROOT/.claude/skills/INDEX.md" && ! is_managed index INDEX.md; then
  echo "refusing to overwrite unowned Claude skill index" >&2
  collision=true
fi

while IFS= read -r managed_path; do
  reject_destination_symlinks "$managed_path"
  destination="$ROOT/.claude/$managed_path"
  if test -e "$destination" && ! is_managed_file "$managed_path"; then
    echo "refusing to overwrite unowned Claude file: $destination" >&2
    collision=true
  fi
done <"$NEW_FILE_MANIFEST"

test "$collision" = false || exit 1

if test -f "$DESTINATION_FILE_MANIFEST"; then
  while IFS= read -r old_path; do
    validate_managed_path "$old_path"
    reject_destination_symlinks "$old_path"
    if ! grep -Fqx "$old_path" "$NEW_FILE_MANIFEST"; then
      rm -f "$ROOT/.claude/$old_path"
    fi
  done <"$DESTINATION_FILE_MANIFEST"
fi

while IFS= read -r managed_path; do
  copy_atomic "$ROOT/$managed_path" "$managed_path"
done <"$NEW_FILE_MANIFEST"

for manifest_path in .kaari-managed-names .kaari-managed-files; do
  reject_destination_symlinks "$manifest_path"
done
copy_atomic "$SOURCE_MANIFEST" .kaari-managed-names
copy_atomic "$NEW_FILE_MANIFEST" .kaari-managed-files
echo "Synced Kaari-owned agent and skill files into .claude/; retired owned files were pruned and unrelated content was preserved"
