#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
mkdir -p "$ROOT/.claude/agents" "$ROOT/.claude/skills"
find "$ROOT/.claude/agents" -mindepth 1 -maxdepth 1 ! -name README.md -exec rm -rf {} +
find "$ROOT/.claude/skills" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
cp "$ROOT"/agents/*.md "$ROOT/.claude/agents/"
cp "$ROOT/skills/INDEX.md" "$ROOT/.claude/skills/INDEX.md"
for skill in "$ROOT"/skills/*; do
  [ -d "$skill" ] || continue
  cp -R "$skill" "$ROOT/.claude/skills/"
done
echo "Synced canonical agents and skills into .claude/"
