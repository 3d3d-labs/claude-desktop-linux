#!/bin/bash
set -euo pipefail

script_url="https://raw.githubusercontent.com/patrickjaja/claude-cowork-service/main/scripts/install.sh"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

curl -fsSL "$script_url" -o "$tmp"
printf 'Downloaded claude-cowork-service installer. First 80 lines:\n\n'
sed -n '1,80p' "$tmp"
printf '\nInstalling user service...\n'
bash "$tmp" --user

