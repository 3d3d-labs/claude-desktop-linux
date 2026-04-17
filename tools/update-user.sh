#!/bin/bash
set -euo pipefail

REPO="${CLAUDE_DESKTOP_LINUX_REPO:-patrickjaja/claude-desktop-bin}"
STATE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/claude-desktop-linux-3d3d"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/claude-desktop-linux-3d3d"
APP="$STATE_DIR/ClaudeDesktop.AppImage"
mkdir -p "$STATE_DIR" "$CACHE_DIR"

log="$CACHE_DIR/update.log"
exec >> "$log" 2>&1

printf '\n[%s] Checking %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$REPO"

command -v curl >/dev/null 2>&1 || { echo "curl missing"; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "jq missing"; exit 1; }

release_json="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest")"
tag="$(printf '%s' "$release_json" | jq -r '.tag_name')"
url="$(printf '%s' "$release_json" | jq -r '.assets[] | select(.name | test("x86_64.*AppImage$")) | .browser_download_url' | head -n 1)"

if [ -z "$url" ] || [ "$url" = "null" ]; then
  echo "No x86_64 AppImage found in release $tag"
  exit 1
fi

current_tag=""
[ -f "$STATE_DIR/VERSION" ] && current_tag="$(cat "$STATE_DIR/VERSION")"
if [ "$current_tag" = "$tag" ] && [ -x "$APP" ]; then
  echo "Already on $tag"
  exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
download="$tmp/ClaudeDesktop.AppImage"
curl -fL --progress-bar "$url" -o "$download"
chmod 755 "$download"

if ! "$download" --appimage-help >/dev/null 2>&1; then
  echo "Downloaded file failed AppImage smoke test"
  exit 1
fi

if [ -x "$APP" ]; then
  backup="$STATE_DIR/ClaudeDesktop.backup.$(date -u +%Y%m%dT%H%M%SZ).AppImage"
  cp "$APP" "$backup"
  echo "Backed up previous user AppImage to $backup"
fi

install -m 755 "$download" "$APP"
printf '%s\n' "$tag" > "$STATE_DIR/VERSION"
sha256sum "$APP" > "$STATE_DIR/SHA256SUM"

notify-send "Claude Desktop" "Updated user AppImage to $tag. Restart Claude Desktop to use it." 2>/dev/null || true
echo "Updated to $tag"

