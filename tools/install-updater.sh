#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
USER_SYSTEMD="$HOME/.config/systemd/user"
mkdir -p "$USER_SYSTEMD"

cat > "$USER_SYSTEMD/claude-desktop-linux-update.service" <<EOF
[Unit]
Description=Update Claude Desktop Linux 3D3D user AppImage

[Service]
Type=oneshot
Environment=CLAUDE_DESKTOP_CHANNEL=edge
ExecStart=$PROJECT_DIR/tools/update-user.sh
EOF

cat > "$USER_SYSTEMD/claude-desktop-linux-update.timer" <<'EOF'
[Unit]
Description=Weekly Claude Desktop Linux 3D3D update check

[Timer]
OnCalendar=weekly
Persistent=true
RandomizedDelaySec=1h

[Install]
WantedBy=timers.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now claude-desktop-linux-update.timer

printf 'Installed updater timer.\n'
systemctl --user list-timers claude-desktop-linux-update.timer --no-pager || true
