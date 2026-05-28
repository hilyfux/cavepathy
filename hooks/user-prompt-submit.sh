#!/usr/bin/env bash
# cavepathy user-prompt-submit hook
# Install to: ~/.claude/hooks/user-prompt-submit.sh
# Handles /cavepathy activation and deactivation commands.

FLAG_FILE="$HOME/.claude/.cavepathy-active"
USER_INPUT="$1"

# Deactivation
if echo "$USER_INPUT" | grep -qiE "^(stop cavepathy|normal mode)$"; then
  rm -f "$FLAG_FILE"
  exit 0
fi

# Activation: /cavepathy [level]
if echo "$USER_INPUT" | grep -qiE "^/cavepathy($| )"; then
  LEVEL=$(echo "$USER_INPUT" | sed -E 's|^/cavepathy[[:space:]]*||' | tr -d '[:space:]')
  if [[ -z "$LEVEL" ]]; then
    LEVEL="full"
  fi

  case "$LEVEL" in
    lite|full|ultra|wenyan|wenyan-lite|wenyan-full|wenyan-ultra)
      echo "$LEVEL" > "$FLAG_FILE"
      ;;
    *)
      echo "cavepathy: unknown level '$LEVEL'. Valid: lite, full, ultra, wenyan, wenyan-lite, wenyan-full, wenyan-ultra" >&2
      exit 1
      ;;
  esac
fi

exit 0
