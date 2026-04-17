#!/bin/bash
set -euo pipefail

ok() { printf '[OK] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*"; }
fail() { printf '[FAIL] %s\n' "$*"; }

SYSTEM_APP="/opt/claude-desktop-linux/ClaudeDesktop.AppImage"
DATA_HOME="${CLAUDE_DESKTOP_DATA_HOME:-$HOME/.local/share}"
CACHE_HOME="${CLAUDE_DESKTOP_CACHE_HOME:-$HOME/.cache}"
USER_APP="$DATA_HOME/claude-desktop-linux/ClaudeDesktop.AppImage"
if [ -n "${CLAUDE_DESKTOP_APPIMAGE:-}" ]; then
  APP="$CLAUDE_DESKTOP_APPIMAGE"
elif [ -x "$USER_APP" ]; then
  APP="$USER_APP"
else
  APP="$SYSTEM_APP"
fi
DESKTOP_ENTRY="/usr/share/applications/claude-desktop-linux.desktop"
USER_ENTRY="$HOME/.local/share/applications/claude-desktop-linux.desktop"
DESKTOP_SHORTCUT="$HOME/Desktop/Claude Desktop Linux.desktop"
SYSTEM_LAUNCHER="/usr/local/bin/claude-desktop-linux"
LOG_DIR="$CACHE_HOME/claude-desktop-linux"
STATE_DIR="$DATA_HOME/claude-desktop-linux"

printf 'Claude Desktop Linux Doctor\n'
printf '=================================\n\n'

if [ -x "$APP" ]; then
  ok "Active AppImage exists: $APP"
  sha256sum "$APP" 2>/dev/null || true
else
  fail "AppImage missing or not executable: $APP"
fi

if [ -x "$SYSTEM_APP" ]; then
  ok "Root fallback AppImage exists: $SYSTEM_APP"
else
  warn "Root fallback AppImage missing: $SYSTEM_APP"
fi

for meta in VERSION CHANNEL REPO ASSET; do
  if [ -f "$STATE_DIR/$meta" ]; then
    ok "User $meta: $(cat "$STATE_DIR/$meta")"
  fi
done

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
    ok "No GPU fatal found in Linux launcher log"
  fi
  if tail -n 120 "$LOG_DIR/launcher.log" | grep -q "SUID sandbox helper binary"; then
    warn "Recent AppImage sandbox fatal found; ensure app entries use the Claude Desktop Linux wrapper with --no-sandbox"
  else
    ok "No recent AppImage sandbox fatal found in launcher log"
  fi
fi

USER_LAUNCHER="$HOME/.local/bin/claude-desktop-linux"
if [ -x "$USER_LAUNCHER" ]; then
  if grep -q -- '--no-sandbox' "$USER_LAUNCHER"; then
    ok "User launcher includes AppImage sandbox fix"
  else
    warn "User launcher missing AppImage sandbox fix"
  fi
else
  warn "User launcher missing: $HOME/.local/bin/claude-desktop-linux"
fi

if [ -x "$SYSTEM_LAUNCHER" ]; then
  if grep -q 'claude-desktop-linux-3d3d' "$SYSTEM_LAUNCHER"; then
    warn "System launcher is stale and still references claude-desktop-linux-3d3d; run CLAUDE_DESKTOP_REPAIR_SYSTEM=1 ./tools/repair.sh"
  elif grep -q -- '--no-sandbox' "$SYSTEM_LAUNCHER"; then
    ok "System launcher includes AppImage sandbox fix"
  else
    warn "System launcher missing AppImage sandbox fix; user launcher is preferred"
  fi
fi

if ps -eo args | grep -E "/opt/claude-desktop-linux/ClaudeDesktop.AppImage|$APP" | grep -v grep >/dev/null 2>&1 &&
   ps -eo args | grep -E "/opt/claude-desktop-linux/ClaudeDesktop.AppImage" | grep -v grep >/dev/null 2>&1 &&
   [ "$APP" != "$SYSTEM_APP" ]; then
  warn "Claude is currently running from the root fallback; quit Claude completely and reopen from the app menu to use the active user AppImage"
elif ps -eo args | grep -F "$APP" | grep -v grep >/dev/null 2>&1; then
  ok "Running Claude process matches active AppImage"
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
