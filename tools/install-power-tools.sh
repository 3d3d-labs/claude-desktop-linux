#!/bin/bash
set -euo pipefail

APT_PACKAGES=(
  ripgrep
  fd-find
  bat
  eza
  git-delta
  lazygit
  btop
  nvtop
  tldr
  shellcheck
  shfmt
  fzf
  jq
  curl
  wget
  git
  gh
  tmux
  xdotool
  scrot
  imagemagick
  wmctrl
  sqlite3
  socat
  gnome-screenshot
  libnotify-bin
  xclip
  wl-clipboard
  bubblewrap
  fuse
  libfuse2
  libnspr4
  libnss3
  libatk-bridge2.0-0
  libdrm2
  libgtk-3-0
  libgbm1
)

missing=()
for pkg in "${APT_PACKAGES[@]}"; do
  if ! dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q 'install ok installed'; then
    missing+=("$pkg")
  fi
done

if [ "${1:-}" = "--install" ]; then
  if [ "${#missing[@]}" -eq 0 ]; then
    printf 'All power-tool packages are already installed.\n'
    exit 0
  fi
  printf 'Installing packages: %s\n' "${missing[*]}"
  if command -v pkexec >/dev/null 2>&1; then
    pkexec apt-get install -y "${missing[@]}"
  else
    sudo apt-get install -y "${missing[@]}"
  fi
  exit 0
fi

printf 'Claude Desktop Linux 3D3D power-tool check\n'
printf '===========================================\n\n'

if [ "${#missing[@]}" -eq 0 ]; then
  printf '[OK] All recommended apt packages are installed.\n'
else
  printf '[WARN] Missing recommended apt packages:\n'
  printf '  %s\n' "${missing[@]}"
  printf '\nInstall them with:\n'
  printf '  %s --install\n' "$0"
fi

printf '\nRecommended MCP/plugin layer:\n'
printf '  - Claude Desktop Extensions directory inside the app\n'
printf '  - Context7 for current docs\n'
printf '  - Playwright MCP for browser QA\n'
printf '  - filesystem/git tools scoped to trusted workspaces\n'
printf '  - GitHub/Linear/Figma connectors only when credentials are intentional\n'
printf '\nSee docs/ELITE-TOOLS-APRIL-2026.md and config/mcp-presets/.\n'
