#!/bin/bash
set -euo pipefail

RUN_ID="${CLAUDE_DESKTOP_PR414_RUN_ID:-24546266575}"
REPO="aaddrick/claude-desktop-debian"
CACHE_HOME="${CLAUDE_DESKTOP_CACHE_HOME:-$HOME/.cache}"
DATA_HOME="${CLAUDE_DESKTOP_DATA_HOME:-$HOME/.local/share}"
CACHE_DIR="$CACHE_HOME/claude-desktop-linux-3d3d/pr414-artifacts"
STATE_DIR="$DATA_HOME/claude-desktop-linux-3d3d"
APP="$STATE_DIR/ClaudeDesktop.AppImage"
ARTIFACT="$CACHE_DIR/package-amd64-appimage/claude-desktop-1.3109.0-amd64.AppImage"

mkdir -p "$CACHE_DIR" "$STATE_DIR"

if [ ! -f "$ARTIFACT" ]; then
  command -v gh >/dev/null 2>&1 || {
    echo "gh is required to download the PR #414 artifact." >&2
    exit 1
  }
  gh run download "$RUN_ID" --repo "$REPO" --dir "$CACHE_DIR"
fi

if [ ! -f "$ARTIFACT" ]; then
  echo "Could not find PR #414 amd64 AppImage artifact after download." >&2
  exit 1
fi

chmod 755 "$ARTIFACT"
if ! "$ARTIFACT" --appimage-help >/dev/null 2>&1; then
  echo "PR #414 artifact failed AppImage smoke test." >&2
  exit 1
fi

if [ -x "$APP" ]; then
  backup="$STATE_DIR/ClaudeDesktop.backup.$(date -u +%Y%m%dT%H%M%SZ).AppImage"
  cp "$APP" "$backup"
  printf 'Backed up previous user AppImage to %s\n' "$backup"
fi

install -m 755 "$ARTIFACT" "$APP"
printf '%s\n' "pr414-claude1.3109.0" > "$STATE_DIR/VERSION"
printf '%s\n' "edge-hotfix" > "$STATE_DIR/CHANNEL"
printf '%s\n' "$REPO" > "$STATE_DIR/REPO"
printf '%s\n' "PR #414 CI artifact run $RUN_ID" > "$STATE_DIR/ASSET"
sha256sum "$APP" > "$STATE_DIR/SHA256SUM"

notify-send "Claude Desktop" "Installed patched Claude Desktop 1.3109.0 edge hotfix. Restart Claude Desktop." 2>/dev/null || true
printf 'Installed patched Claude Desktop 1.3109.0 edge hotfix.\n'
printf 'Active AppImage: %s\n' "$APP"
