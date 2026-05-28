#!/usr/bin/env bash
# cavepathy session-start hook
# Install to: ~/.claude/hooks/session-start.sh
# Injects cavepathy SKILL.md content into the session if the active flag exists.

FLAG_FILE="$HOME/.claude/.cavepathy-active"
# Find skill file: env var override → standard plugin location → repo-relative (symlink install)
if [[ -n "$CAVEPATHY_SKILL_FILE" ]] && [[ -f "$CAVEPATHY_SKILL_FILE" ]]; then
  SKILL_FILE="$CAVEPATHY_SKILL_FILE"
elif [[ -f "$HOME/.claude/skills/cavepathy/SKILL.md" ]]; then
  SKILL_FILE="$HOME/.claude/skills/cavepathy/SKILL.md"
else
  SKILL_FILE="$(cd "$(dirname "$0")/.." && pwd)/skills/cavepathy/SKILL.md"
fi

if [[ ! -f "$FLAG_FILE" ]]; then
  exit 0
fi

LEVEL=$(cat "$FLAG_FILE" 2>/dev/null | tr -d '[:space:]')
if [[ -z "$LEVEL" ]]; then
  LEVEL="full"
fi

if [[ ! -f "$SKILL_FILE" ]]; then
  exit 0
fi

echo "# cavepathy active (level: $LEVEL)"
echo ""
cat "$SKILL_FILE"
echo ""
echo "Active level: $LEVEL"
