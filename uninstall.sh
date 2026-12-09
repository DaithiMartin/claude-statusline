#!/usr/bin/env bash
# Removes the token status line. Leaves any other status line alone.
set -euo pipefail

script="$HOME/.claude/statusline-tokens.sh"
settings="$HOME/.claude/settings.json"
command='bash ~/.claude/statusline-tokens.sh'

if [ -f "$settings" ] && command -v jq >/dev/null 2>&1 \
  && [ "$(jq -r '.statusLine.command // empty' "$settings")" = "$command" ]; then
  tmp=$(mktemp)
  jq 'del(.statusLine)' "$settings" > "$tmp"
  cat "$tmp" > "$settings"
  rm -f "$tmp"
  echo "Removed the statusLine entry from $settings."
else
  echo "Your settings don't point at this status line, so they were left alone."
fi

rm -f "$script"
echo "Done. Restart Claude Code to see the change."
