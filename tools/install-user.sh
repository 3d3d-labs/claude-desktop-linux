#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
USER_LAUNCHER="$HOME/.local/bin/claude-desktop-linux"
USER_DESKTOP="$HOME/.local/share/applications/claude-desktop-linux.desktop"
USER_ICON_DIR="$HOME/.local/share/icons/hicolor/512x512/apps"
USER_ICON="$USER_ICON_DIR/claude-desktop-linux.png"
DESKTOP_DIR="${XDG_DESKTOP_DIR:-$HOME/Desktop}"
DESKTOP_SHORTCUT="$DESKTOP_DIR/Claude Desktop Linux.desktop"

mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications" "$USER_ICON_DIR" "$DESKTOP_DIR"

install -m 755 "$PROJECT_DIR/bin/claude-desktop-linux" "$USER_LAUNCHER"
install -m 644 "$PROJECT_DIR/packaging/claude-desktop-linux.desktop" "$USER_DESKTOP"
sed -i "s#Exec=/usr/local/bin/claude-desktop-linux#Exec=$USER_LAUNCHER#" "$USER_DESKTOP"
sed -i "s#TryExec=/usr/local/bin/claude-desktop-linux#TryExec=$USER_LAUNCHER#" "$USER_DESKTOP"

if [ -f "$PROJECT_DIR/assets/claude-desktop.png" ]; then
  install -m 644 "$PROJECT_DIR/assets/claude-desktop.png" "$USER_ICON"
fi

rm -f "$DESKTOP_DIR/Claude Desktop.desktop"
install -m 755 "$USER_DESKTOP" "$DESKTOP_SHORTCUT"
gio set -t string "$DESKTOP_SHORTCUT" metadata::trusted true 2>/dev/null || true

xdg-mime default claude-desktop-linux.desktop x-scheme-handler/claude 2>/dev/null || true
update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
gtk-update-icon-cache -q "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
xdg-desktop-menu forceupdate >/dev/null 2>&1 || true

printf 'Installed Claude Desktop Linux user launcher.\n'
printf 'Launcher: %s\n' "$USER_LAUNCHER"
printf 'Menu:     %s\n' "$USER_DESKTOP"
printf 'Desktop:  %s\n' "$DESKTOP_SHORTCUT"
