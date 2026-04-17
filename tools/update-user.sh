#!/bin/bash
set -euo pipefail

CHANNEL="${CLAUDE_DESKTOP_CHANNEL:-edge}"
case "$CHANNEL" in
  edge)
    DEFAULT_REPO="aaddrick/claude-desktop-debian"
    ;;
  stable)
    DEFAULT_REPO="patrickjaja/claude-desktop-bin"
    ;;
  *)
    echo "Unknown CLAUDE_DESKTOP_CHANNEL: $CHANNEL" >&2
    echo "Use edge or stable, or set CLAUDE_DESKTOP_LINUX_REPO explicitly." >&2
    exit 1
    ;;
esac
REPO="${CLAUDE_DESKTOP_LINUX_REPO:-$DEFAULT_REPO}"
DATA_HOME="${CLAUDE_DESKTOP_DATA_HOME:-$HOME/.local/share}"
CACHE_HOME="${CLAUDE_DESKTOP_CACHE_HOME:-$HOME/.cache}"
STATE_DIR="$DATA_HOME/claude-desktop-linux-3d3d"
CACHE_DIR="$CACHE_HOME/claude-desktop-linux-3d3d"
APP="$STATE_DIR/ClaudeDesktop.AppImage"
mkdir -p "$STATE_DIR" "$CACHE_DIR"

log="$CACHE_DIR/update.log"
exec >> "$log" 2>&1

printf '\n[%s] Checking %s channel from %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$CHANNEL" "$REPO"

command -v curl >/dev/null 2>&1 || { echo "curl missing"; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "jq missing"; exit 1; }

release_json="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest")"
tag="$(printf '%s' "$release_json" | jq -r '.tag_name')"
asset_name="$(printf '%s' "$release_json" | jq -r '.assets[] | select(.name | test("(x86_64|amd64).*AppImage$"; "i")) | .name' | head -n 1)"
url="$(printf '%s' "$release_json" | jq -r '.assets[] | select(.name | test("(x86_64|amd64).*AppImage$"; "i")) | .browser_download_url' | head -n 1)"

if [ -z "$url" ] || [ "$url" = "null" ]; then
  echo "No x86_64/amd64 AppImage found in release $tag"
  exit 1
fi

if [ "$REPO" = "aaddrick/claude-desktop-debian" ] &&
   [ "$tag" = "v1.3.31+claude1.3109.0" ] &&
   [ "${CLAUDE_DESKTOP_ALLOW_KNOWN_BAD:-0}" != "1" ]; then
  cat <<EOF
Skipping $tag from $REPO.

That release matches official Claude Desktop 1.3109.0, but it has a known
Cowork startup regression: e.existsSync is not a function.

Keep the installed hotfix build, or set CLAUDE_DESKTOP_ALLOW_KNOWN_BAD=1
if you intentionally want the unpatched release.
EOF
  exit 0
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
printf '%s\n' "$CHANNEL" > "$STATE_DIR/CHANNEL"
printf '%s\n' "$REPO" > "$STATE_DIR/REPO"
printf '%s\n' "$asset_name" > "$STATE_DIR/ASSET"
sha256sum "$APP" > "$STATE_DIR/SHA256SUM"

notify-send "Claude Desktop" "Updated user AppImage to $tag. Restart Claude Desktop to use it." 2>/dev/null || true
echo "Updated to $tag"
