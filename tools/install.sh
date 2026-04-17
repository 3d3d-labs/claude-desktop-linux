#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="ClaudeDesktop.AppImage"
INSTALL_DIR="/opt/claude-desktop-linux"
SYSTEM_LAUNCHER="/usr/local/bin/claude-desktop-linux"
SYSTEM_DESKTOP="/usr/share/applications/claude-desktop-linux.desktop"
USER_LAUNCHER="$HOME/.local/bin/claude-desktop-linux-stable"
USER_DESKTOP="$HOME/.local/share/applications/claude-desktop-linux.desktop"
USER_DESKTOP_3D3D="$HOME/.local/share/applications/claude-desktop-3d3d.desktop"
ICON_NAME="claude-desktop-linux.png"
ICON_PATH="/usr/share/icons/hicolor/512x512/apps/$ICON_NAME"
SOURCE_APP="${CLAUDE_DESKTOP_SOURCE_APP:-${PROJECT_DIR}/assets/ClaudeDesktop-1.2773.0-x86_64.AppImage}"

as_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif command -v pkexec >/dev/null 2>&1; then
    pkexec "$@"
  else
    sudo "$@"
  fi
}

if [ ! -f "$SOURCE_APP" ]; then
  cat >&2 <<EOF
Missing local AppImage payload:
  $SOURCE_APP

Run tools/update.sh to download the current supported AppImage, or place a
known-good Claude Desktop Linux AppImage at that path.
EOF
  exit 1
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

install -m 755 "${PROJECT_DIR}/bin/claude-desktop-linux" "$tmp/claude-desktop-linux"
install -m 644 "${PROJECT_DIR}/packaging/claude-desktop-linux.desktop" "$tmp/claude-desktop-linux.desktop"
install -m 644 "${PROJECT_DIR}/assets/claude-desktop.png" "$tmp/claude-desktop-linux.png"

cat > "$tmp/root-install.sh" <<EOF
#!/bin/bash
set -euo pipefail
install -d -m 755 "$INSTALL_DIR"
install -m 755 "$SOURCE_APP" "$INSTALL_DIR/$APP_NAME"
install -m 644 "${PROJECT_DIR}/assets/claude-desktop.png" "$INSTALL_DIR/claude-desktop.png"
install -m 755 "$tmp/claude-desktop-linux" "$SYSTEM_LAUNCHER"
install -d -m 755 /usr/share/applications /usr/share/icons/hicolor/512x512/apps
install -m 644 "$tmp/claude-desktop-linux.desktop" "$SYSTEM_DESKTOP"
install -m 644 "$tmp/claude-desktop-linux.png" "$ICON_PATH"
update-desktop-database /usr/share/applications >/dev/null 2>&1 || true
gtk-update-icon-cache -q /usr/share/icons/hicolor >/dev/null 2>&1 || true
EOF
chmod 755 "$tmp/root-install.sh"
as_root "$tmp/root-install.sh"

desktop_dir="${XDG_DESKTOP_DIR:-$HOME/Desktop}"
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications" "$desktop_dir"
install -m 755 "${PROJECT_DIR}/bin/claude-desktop-linux" "$USER_LAUNCHER"
install -m 644 "${PROJECT_DIR}/packaging/claude-desktop-linux.desktop" "$USER_DESKTOP"
sed -i "s#Exec=/usr/local/bin/claude-desktop-linux#Exec=$USER_LAUNCHER#" "$USER_DESKTOP"
sed -i "s#TryExec=/usr/local/bin/claude-desktop-linux#TryExec=$USER_LAUNCHER#" "$USER_DESKTOP"
install -m 644 "$USER_DESKTOP" "$USER_DESKTOP_3D3D"
sed -i 's#Name=Claude Desktop#Name=Claude Desktop 3D3D#' "$USER_DESKTOP_3D3D"
install -m 755 "$USER_DESKTOP" "$desktop_dir/Claude Desktop.desktop"
xdg-mime default claude-desktop-linux.desktop x-scheme-handler/claude 2>/dev/null || true
update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
xdg-desktop-menu forceupdate >/dev/null 2>&1 || true

printf 'Installed Claude Desktop Linux 3D3D.\n'
printf 'App:      %s\n' "$INSTALL_DIR/$APP_NAME"
printf 'Launcher: %s\n' "$SYSTEM_LAUNCHER"
printf 'User:     %s\n' "$USER_LAUNCHER"
printf 'Menu:     %s\n' "$SYSTEM_DESKTOP"
printf 'UserMenu: %s\n' "$USER_DESKTOP"
printf 'Desktop:  %s\n' "$desktop_dir/Claude Desktop.desktop"
