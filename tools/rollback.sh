#!/bin/bash
set -euo pipefail

DATA_HOME="${CLAUDE_DESKTOP_DATA_HOME:-$HOME/.local/share}"
STATE_DIR="$DATA_HOME/claude-desktop-linux"
APP="$STATE_DIR/ClaudeDesktop.AppImage"

latest_backup="$(find "$STATE_DIR" -maxdepth 1 -type f -name 'ClaudeDesktop.backup.*.AppImage' -printf '%T@ %p\n' 2>/dev/null | sort -nr | awk 'NR==1 {print $2}')"

if [ -z "$latest_backup" ]; then
  cat >&2 <<EOF
No user AppImage backup found in:
  $STATE_DIR

The root fallback is still:
  /opt/claude-desktop-linux/ClaudeDesktop.AppImage

To use the root fallback immediately, remove:
  $APP
EOF
  exit 1
fi

if [ -x "$APP" ]; then
  failed="$STATE_DIR/ClaudeDesktop.failed.$(date -u +%Y%m%dT%H%M%SZ).AppImage"
  mv "$APP" "$failed"
  printf 'Moved current user AppImage to %s\n' "$failed"
fi

install -m 755 "$latest_backup" "$APP"
printf 'Rolled back user AppImage to %s\n' "$latest_backup"
sha256sum "$APP" > "$STATE_DIR/SHA256SUM"
printf 'Restart Claude Desktop Linux from the app menu.\n'
