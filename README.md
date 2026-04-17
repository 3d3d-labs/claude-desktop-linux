# Claude Desktop Linux

Created by **Ken @ [3d3d.ca](https://3d3d.ca)** for the community.

We take good things and make them better. This project adds a stable Linux install, launcher, repair, update, and documentation layer around the community Linux repack of Claude Desktop.

> Unofficial project. Claude Desktop is Anthropic software. Linux Desktop support is not currently official from Anthropic. This project does not claim ownership of Claude Desktop or upstream community patches.

## What This Is

This is not Wine, not Docker, not a browser wrapper, and not the Claude CLI.

Claude Desktop is an Electron app. The community Linux builds repackage Anthropic's official desktop app assets and patch the native pieces so the app can run on Linux as a native Electron/AppImage application.

This project adds:

- A stable launcher with Linux/Electron environment fixes
- GPU-safe default mode for machines that crash with `GPU process isn't usable`
- GNOME app-menu and Desktop shortcut integration
- Computer Use helper packages for X11 workflows
- Cowork service setup
- Update, repair, doctor, and uninstall scripts
- Clear credits and community-facing docs

## Current Tested Target

- Ubuntu 24.04 x86_64
- GNOME on X11
- Claude Desktop Linux AppImage `1.3109.0` edge hotfix from `aaddrick/claude-desktop-debian` PR #414 CI artifact
- Root fallback AppImage `1.2773.0` from `patrickjaja/claude-desktop-bin`
- Claude Code CLI `2.1.109`
- `cowork-svc-linux 1.0.49`

The latest official desktop release may move faster than Linux patches. We run bleeding edge when it is patched, backed up, and reversible.

## Installed Layout

```text
/opt/claude-desktop-linux/ClaudeDesktop.AppImage
/usr/local/bin/claude-desktop-linux
/usr/share/applications/claude-desktop-linux.desktop
~/.local/bin/claude-desktop-linux
~/.local/share/applications/claude-desktop-linux.desktop
~/Desktop/Claude Desktop Linux.desktop
~/.local/share/claude-desktop-linux/
~/.cache/claude-desktop-linux/
```

The launcher prefers a user-updated AppImage at:

```text
~/.local/share/claude-desktop-linux/ClaudeDesktop.AppImage
```

If that file does not exist, it falls back to:

```text
/opt/claude-desktop-linux/ClaudeDesktop.AppImage
```

That gives users a root-installed stable base plus no-admin update capability.

## Quick Start

```bash
git clone <your-fork-url> claude-desktop-linux
cd claude-desktop-linux

# Put a known-good Claude Desktop Linux AppImage in assets/, or run:
# ./tools/update-user.sh

# No-admin user install:
./tools/install-user.sh

# Optional full system install:
# ./tools/install.sh

./tools/install-cowork.sh
./tools/install-updater.sh
./tools/doctor.sh
```

Then launch **Claude Desktop Linux** from your app menu.

If you use the Desktop shortcut and GNOME asks, right-click it and choose **Allow Launching**.

After the app is open, check window detection and geometry:

```bash
./tools/window-check.sh
```

## Why The Launcher Exists

Some shells and agent environments export Electron variables such as:

```text
ELECTRON_RUN_AS_NODE=1
ELECTRON_NO_ATTACH_CONSOLE=1
```

Those can make Electron behave like Node and crash with `Cannot find module 'electron'`.

Some NVIDIA/Electron/X11 combinations can also crash with:

```text
GPU process isn't usable. Goodbye.
```

The launcher clears the Electron shell variables and defaults to:

```bash
CLAUDE_DISABLE_GPU=full
```

Some Ubuntu/AppImage launch paths fail with:

```text
The SUID sandbox helper binary was found, but is not configured correctly.
```

The launcher defaults to AppImage-safe Electron sandbox behavior:

```text
ELECTRON_DISABLE_SANDBOX=1
--no-sandbox
```

Users who package Claude as a real `.deb` with a root-owned `chrome-sandbox` can opt back into Electron sandboxing:

```bash
CLAUDE_ELECTRON_SANDBOX=1 claude-desktop-linux
```

Users can opt back into GPU acceleration for testing:

```bash
CLAUDE_DISABLE_GPU=0 claude-desktop-linux
```

## Repair

Run:

```bash
./tools/repair.sh
```

Repair defaults to the no-admin user-owned launcher path. It does four things:

- Backs up `~/.config/Claude`
- Reinstalls the user launcher and desktop entries
- Installs missing helper packages
- Restarts the Cowork user service if present

To refresh root-owned `/usr/local` and `/usr/share` entries too:

```bash
CLAUDE_DESKTOP_REPAIR_SYSTEM=1 ./tools/repair.sh
```

## Update Strategy

There are two update modes and two channels.

Channels:

- `edge`: `aaddrick/claude-desktop-debian`
- `stable`: `patrickjaja/claude-desktop-bin`

System update:

```bash
./tools/update.sh
```

This downloads the latest upstream AppImage and attempts to replace the installed `/opt` copy, backing up the previous one.

User update:

```bash
./tools/update-user.sh
```

This downloads the latest upstream AppImage into:

```text
~/.local/share/claude-desktop-linux/ClaudeDesktop.AppImage
```

No admin prompt is required. The launcher will use that user-updated copy on the next start.

Optional weekly update check:

```bash
./tools/install-updater.sh
```

The updater refuses the known-bad `aaddrick` `v1.3.31+claude1.3109.0` release unless `CLAUDE_DESKTOP_ALLOW_KNOWN_BAD=1` is set. Use the PR #414 hotfix until the next upstream edge release:

```bash
./tools/install-edge-hotfix-pr414.sh
```

Rollback:

```bash
./tools/rollback.sh
```

## Helper Packages

For fuller Linux desktop-control behavior on Ubuntu/GNOME/X11:

```bash
sudo apt install xdotool scrot imagemagick wmctrl sqlite3 socat gnome-screenshot libnotify-bin
```

These give Claude's Linux repack access to screenshots, X11 input automation, window lookup, SQLite project detection, notifications, and Cowork socket checks.

## Claude Tools Included Or Expected

As of April 2026, this project is built around:

- Claude Desktop Linux community repack
- Claude Code CLI
- Cowork service
- Browser tools native host generated by Claude Desktop
- Computer Use helper tools on Linux
- MCP config at `~/.config/Claude/claude_desktop_config.json`

See [docs/TOOLS-APRIL-2026.md](docs/TOOLS-APRIL-2026.md) and [docs/ELITE-TOOLS-APRIL-2026.md](docs/ELITE-TOOLS-APRIL-2026.md).

## Troubleshooting

Run:

```bash
./tools/doctor.sh
```

Common issues:

- Desktop shortcut does nothing: right-click it and choose **Allow Launching**.
- App appears then disappears: check `~/.cache/claude-desktop-linux/launcher.log`.
- GPU fatal: keep `CLAUDE_DISABLE_GPU=full`.
- Cowork unavailable: run `./tools/install-cowork.sh`, then check `systemctl --user status claude-cowork`.
- MCP broken: validate `~/.config/Claude/claude_desktop_config.json` with `jq`.

## Community Standard

Credit upstream. Keep the unofficial status visible. Preserve user config. Prefer boring reliability over being first to a breaking release.

See [docs/CREDITS.md](docs/CREDITS.md).

## Disclaimer

This is an unofficial community project. It is not affiliated with, endorsed by, or supported by Anthropic. Claude Desktop is proprietary Anthropic software. This repository contains only wrapper scripts, documentation, and desktop integration files — no proprietary binaries.

Use at your own risk. If Anthropic requests changes or removal, this project will comply promptly.

## License

[MIT](LICENSE)
