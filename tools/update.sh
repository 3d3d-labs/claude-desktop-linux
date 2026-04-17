#!/bin/bash
set -euo pipefail

REPO="${CLAUDE_DESKTOP_LINUX_REPO:-patrickjaja/claude-desktop-bin}"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ASSETS_DIR="$PROJECT_DIR/assets"
INSTALL_DIR="/opt/claude-desktop-linux"
INSTALLED_APP="$INSTALL_DIR/ClaudeDesktop.AppImage"
mkdir -p "$ASSETS_DIR"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required command: $1" >&2
    exit 1
  }
}
need curl
need jq

release_json="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest")"
tag="$(printf '%s' "$release_json" | jq -r '.tag_name')"
url="$(printf '%s' "$release_json" | jq -r '.assets[] | select(.name | test("x86_64.*AppImage$")) | .browser_download_url' | head -n 1)"

if [ -z "$url" ] || [ "$url" = "null" ]; then
  echo "Could not find x86_64 AppImage in latest release for $REPO ($tag)." >&2
  exit 1
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
download="$tmp/ClaudeDesktop.AppImage"

printf 'Downloading %s %s\n' "$REPO" "$tag"
curl -fL --progress-bar "$url" -o "$download"
chmod 755 "$download"

if ! "$download" --appimage-help >/dev/null 2>&1; then
  echo "Downloaded file does not behave like an AppImage. Aborting." >&2
  exit 1
fi

versioned="$ASSETS_DIR/ClaudeDesktop-${tag#v}-x86_64.AppImage"
install -m 755 "$download" "$versioned"
sha256sum "$versioned" > "$ASSETS_DIR/SHA256SUMS"
printf '%s\n' "$tag" > "$ASSETS_DIR/VERSION"

if [ -x "$INSTALLED_APP" ]; then
  backup_dir="$INSTALL_DIR/backups"
  if [ "$(id -u)" -eq 0 ]; then
    mkdir -p "$backup_dir"
    cp "$INSTALLED_APP" "$backup_dir/ClaudeDesktop-$(date -u +%Y%m%dT%H%M%SZ).AppImage"
    install -m 755 "$download" "$INSTALLED_APP"
  elif command -v pkexec >/dev/null 2>&1; then
    pkexec bash -c "set -euo pipefail; mkdir -p '$backup_dir'; cp '$INSTALLED_APP' '$backup_dir/ClaudeDesktop-$(date -u +%Y%m%dT%H%M%SZ).AppImage'; install -m 755 '$download' '$INSTALLED_APP'"
  else
    sudo bash -c "set -euo pipefail; mkdir -p '$backup_dir'; cp '$INSTALLED_APP' '$backup_dir/ClaudeDesktop-$(date -u +%Y%m%dT%H%M%SZ).AppImage'; install -m 755 '$download' '$INSTALLED_APP'"
  fi
fi

printf 'Updated local asset to %s\n' "$versioned"
printf 'Installed app updated at %s\n' "$INSTALLED_APP"
printf 'Run tools/doctor.sh, then launch Claude Desktop from the app menu.\n'

