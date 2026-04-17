#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

printf 'Repairing Claude Desktop Linux...\n'

if [ -d "$HOME/.config/Claude" ]; then
  backup_dir="$HOME/.local/share/claude-desktop-linux/backups"
  mkdir -p "$backup_dir"
  tar -C "$HOME/.config" -czf "$backup_dir/Claude-config-$(date -u +%Y%m%dT%H%M%SZ).tar.gz" Claude
  printf 'Backed up ~/.config/Claude\n'
fi

"$PROJECT_DIR/tools/install-user.sh"

if [ "${CLAUDE_DESKTOP_REPAIR_SYSTEM:-0}" = "1" ]; then
  "$PROJECT_DIR/tools/install.sh"
else
  printf 'Skipped root-owned launcher reinstall. Set CLAUDE_DESKTOP_REPAIR_SYSTEM=1 to refresh /usr/local and /usr/share too.\n'
fi

helpers=(xdotool scrot imagemagick wmctrl sqlite3 socat gnome-screenshot libnotify-bin)
missing=()
for pkg in "${helpers[@]}"; do
  if ! dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q 'install ok installed'; then
    missing+=("$pkg")
  fi
done

if [ "${#missing[@]}" -gt 0 ]; then
  printf 'Installing missing helper packages: %s\n' "${missing[*]}"
  if command -v pkexec >/dev/null 2>&1; then
    pkexec apt-get install -y "${missing[@]}"
  else
    sudo apt-get install -y "${missing[@]}"
  fi
else
  printf 'Helper packages already installed.\n'
fi

if command -v systemctl >/dev/null 2>&1 && [ -f "$HOME/.config/systemd/user/claude-cowork.service" ]; then
  systemctl --user daemon-reload || true
  systemctl --user enable --now claude-cowork || true
fi

lock="$HOME/.config/Claude/SingletonLock"
if [ -L "$lock" ]; then
  target="$(readlink "$lock" 2>/dev/null || true)"
  pid="${target##*-}"
  if [[ "$pid" =~ ^[0-9]+$ ]] && ! kill -0 "$pid" 2>/dev/null; then
    rm -f "$lock"
    printf 'Removed stale SingletonLock.\n'
  fi
fi

"$PROJECT_DIR/tools/doctor.sh"
