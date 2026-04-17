#!/bin/bash
set -euo pipefail

cat <<'NOTE'
This removes the Claude Desktop Linux wrapper/install layer, not your Claude account.
It does not delete ~/.config/Claude by default.
NOTE

read -r -p "Continue? [y/N] " answer
case "$answer" in
  y|Y|yes|YES) ;;
  *) echo "Cancelled."; exit 0 ;;
esac

if command -v systemctl >/dev/null 2>&1; then
  systemctl --user disable --now claude-cowork 2>/dev/null || true
fi

rm -f "$HOME/.local/share/applications/claude-desktop-linux.desktop"
rm -f "$HOME/.local/share/applications/claude-desktop-3d3d.desktop"
rm -f "$HOME/Desktop/Claude Desktop.desktop"
rm -f "$HOME/Desktop/Claude Desktop Linux.desktop"
rm -f "$HOME/.local/bin/claude-desktop-linux"
rm -f "$HOME/.local/bin/claude-desktop-linux-stable"
rm -f "$HOME/.local/bin/claude-desktop-appimage"
rm -f "$HOME/.local/bin/cowork-svc-linux"
rm -f "$HOME/.config/systemd/user/claude-cowork.service"
systemctl --user daemon-reload 2>/dev/null || true

if command -v pkexec >/dev/null 2>&1; then
  pkexec bash -c 'rm -rf /opt/claude-desktop-linux /usr/local/bin/claude-desktop-linux /usr/share/applications/claude-desktop-linux.desktop /usr/share/icons/hicolor/512x512/apps/claude-desktop-linux.png; update-desktop-database /usr/share/applications >/dev/null 2>&1 || true; gtk-update-icon-cache -q /usr/share/icons/hicolor >/dev/null 2>&1 || true'
else
  sudo bash -c 'rm -rf /opt/claude-desktop-linux /usr/local/bin/claude-desktop-linux /usr/share/applications/claude-desktop-linux.desktop /usr/share/icons/hicolor/512x512/apps/claude-desktop-linux.png; update-desktop-database /usr/share/applications >/dev/null 2>&1 || true; gtk-update-icon-cache -q /usr/share/icons/hicolor >/dev/null 2>&1 || true'
fi

echo "Removed wrapper/install layer."
