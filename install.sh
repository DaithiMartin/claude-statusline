#!/usr/bin/env bash
# Installs the token status line into your personal Claude Code settings.
# Usage: bash install.sh [--force]
#   --force  replace a status line you already have (it is backed up first)
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
claude_dir="$HOME/.claude"
script="$claude_dir/statusline-tokens.sh"
settings="$claude_dir/settings.json"
command='bash ~/.claude/statusline-tokens.sh'
force=false
[ "${1:-}" = "--force" ] && force=true

if ! command -v jq >/dev/null 2>&1; then
  echo "This needs jq. Install it first:"
  echo "  macOS:  brew install jq"
  echo "  Linux:  sudo apt install jq   (or your distro's package manager)"
  exit 1
fi

mkdir -p "$claude_dir"
[ -f "$settings" ] || echo '{}' > "$settings"

if ! jq empty "$settings" 2>/dev/null; then
  echo "Could not read $settings as JSON, so nothing was changed."
  echo "Fix that file (or add the statusLine entry by hand, see README) and re-run."
  exit 1
fi

current=$(jq -r '.statusLine.command // empty' "$settings")
if [ -n "$current" ] && [ "$current" != "$command" ] && [ "$force" != true ]; then
  echo "You already have a status line:"
  echo "  $current"
  echo "Nothing was changed. Re-run with --force to replace it (your settings are backed up first)."
  exit 1
fi

cp "$here/statusline-tokens.sh" "$script"
chmod +x "$script"

cp "$settings" "$settings.bak-statusline"
tmp=$(mktemp)
jq --arg cmd "$command" '.statusLine = {type: "command", command: $cmd}' "$settings" > "$tmp"
cat "$tmp" > "$settings"   # write in place, so a symlinked settings.json stays a symlink
rm -f "$tmp"

echo "Installed. Restart Claude Code (or start a new session) to see it."
echo "  script:   $script"
echo "  settings: $settings (previous version saved as settings.json.bak-statusline)"
