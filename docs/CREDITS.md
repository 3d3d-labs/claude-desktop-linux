# Credits

This project exists because other people did the hard reverse-engineering, packaging, and maintenance work first.

## Core Software

- **Anthropic**: Claude, Claude Desktop, Claude Code, and related desktop features.
- **Electron**: The desktop runtime used by Claude Desktop.

## Linux Community Work

- **patrickjaja/claude-desktop-bin**: Active Linux packages/AppImages, Computer Use helper integration, browser tools support, Cowork/Dispatch notes, and `claude-cowork-service`.
- **aaddrick/claude-desktop-debian**: Broad Debian/RPM/AppImage/Nix packaging work, diagnostics, Cowork/bubblewrap work, Linux launcher logic, and community issue triage.
- **RayCharlizard and aaddrick contributors**: PR #414 fix for the Claude Desktop `1.3109.0` `$`-prefixed minified variable capture bug that caused `e.existsSync is not a function` during Cowork startup.
- **k3d3/claude-desktop-linux-flake**: Early Nix/Linux implementation that helped prove native Linux execution.
- **emsi/claude-desktop** and other community contributors: title bar fixes, native bindings work, and alternate implementation ideas.

## Ken / 3d3d.ca Stewardship

Created by **Ken @ 3d3d.ca** as a reliability and community distribution layer:

- Stable launcher defaults
- Repair/update tooling
- GNOME app integration
- User-first docs
- Credit-preserving packaging

Motto: **We take good things and make them better.**

## Important Legal / Ethical Note

Claude Desktop is proprietary Anthropic software. This repository should not redistribute Anthropic binaries unless permission and licensing are clear. Scripts may help users download or install community repacks, but credits and unofficial status must remain visible.
