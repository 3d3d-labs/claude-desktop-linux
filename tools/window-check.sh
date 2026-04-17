#!/bin/bash
set -euo pipefail

if ! command -v xdotool >/dev/null 2>&1; then
  echo "xdotool missing" >&2
  exit 1
fi

ids="$(xdotool search --class Claude 2>/dev/null || true)"
if [ -z "$ids" ]; then
  ids="$(xdotool search --name 'Claude' 2>/dev/null || true)"
fi

if [ -z "$ids" ]; then
  echo "No Claude window found. Launch Claude from the app menu, then run this again."
  exit 1
fi

for id in $ids; do
  echo "Window: $id"
  xdotool getwindowname "$id" 2>/dev/null || true
  xdotool getwindowgeometry --shell "$id"
done
