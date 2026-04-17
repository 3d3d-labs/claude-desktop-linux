#!/bin/bash
set -euo pipefail

ok() { printf '[OK] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*"; }
fail() { printf '[FAIL] %s\n' "$*"; }

APP="${CLAUDE_DESKTOP_APPIMAGE:-/opt/claude-desktop-linux/ClaudeDesktop.AppImage}"
DESKTOP_ENTRY="/usr/share/applications/claude-desktop-linux.desktop"
USER_ENTRY="$HOME/.local/share/applications/claude-desktop-linux.desktop"
DESKTOP_SHORTCUT="$HOME/Desktop/Claude Desktop.desktop"
LOG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/claude-desktop-linux-3d3d"

printf 'Claude Desktop Linux 3D3D Doctor\n'
printf '=================================\n\n'

if [ -x "$APP" ]; then
  ok "AppImage exists: $APP"
  sha256sum "$APP" 2>/dev/null || true
else
  fail "AppImage missing or not executable: $APP"
fi

if command -v claude-desktop-linux >/dev/null 2>&1; then
  ok "Launcher on PATH: $(command -v claude-desktop-linux)"
else
  warn "System launcher is not on PATH"
fi

for file in "$DESKTOP_ENTRY" "$USER_ENTRY" "$DESKTOP_SHORTCUT"; do
  if [ -f "$file" ]; then
    if command -v desktop-file-validate >/dev/null 2>&1; then
      if desktop-file-validate "$file" >/dev/null 2>&1; then
        ok "Desktop file valid: $file"
      else
        warn "Desktop file has validation warnings: $file"
        desktop-file-validate "$file" 2>&1 || true
      fi
    else
      ok "Desktop file exists: $file"
    fi
  fi
done

if [ -n "${DISPLAY:-}" ] || [ -n "${WAYLAND_DISPLAY:-}" ]; then
  ok "Display detected: DISPLAY=${DISPLAY:-} WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-}"
else
  warn "No display detected in this shell"
fi

printf '\nHelpers\n'
printf '%s\n' '-------'
for cmd in xdotool scrot import wmctrl gnome-screenshot sqlite3 socat notify-send xdg-open; do
  if command -v "$cmd" >/dev/null 2>&1; then
    ok "$cmd: $(command -v "$cmd")"
  else
    warn "$cmd missing"
  fi
done

printf '\nClaude Code / Node\n'
printf '%s\n' '------------------'
if command -v claude >/dev/null 2>&1; then
  ok "Claude Code: $(command -v claude)"
  claude --version 2>/dev/null || true
else
  warn "Claude Code CLI not found"
fi

if command -v node >/dev/null 2>&1; then
  ok "Node: $(node --version)"
else
  warn "Node not found"
fi

printf '\nCowork\n'
printf '%s\n' '------'
if command -v cowork-svc-linux >/dev/null 2>&1; then
  ok "cowork-svc-linux: $(command -v cowork-svc-linux)"
  cowork-svc-linux --version 2>/dev/null || true
else
  warn "cowork-svc-linux not found"
fi

if [ -S "${XDG_RUNTIME_DIR:-/run/user/$UID}/cowork-vm-service.sock" ]; then
  ok "Cowork socket exists"
else
  warn "Cowork socket missing"
fi

if systemctl --user is-active --quiet claude-cowork 2>/dev/null; then
  ok "claude-cowork user service active"
else
  warn "claude-cowork user service not active or systemctl unavailable"
fi

printf '\nRecent Stability Signals\n'
printf '%s\n' '------------------------'
if [ -f "$LOG_DIR/launcher.log" ]; then
  if grep -q "GPU process isn't usable" "$LOG_DIR/launcher.log"; then
    warn "GPU fatal found in launcher log; keep CLAUDE_DISABLE_GPU=full"
  else
    ok "No GPU fatal found in 3D3D launcher log"
  fi
fi

if [ -f "$HOME/.config/Claude/claude_desktop_config.json" ]; then
  if jq . "$HOME/.config/Claude/claude_desktop_config.json" >/dev/null 2>&1; then
    ok "MCP config JSON valid"
  else
    fail "MCP config JSON invalid: ~/.config/Claude/claude_desktop_config.json"
  fi
else
  warn "No MCP config file yet"
fi
