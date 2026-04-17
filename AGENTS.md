# AGENTS.md

## Project Intent

This project packages a community Linux install/repair/update layer around the unofficial native Linux repack of Claude Desktop.

The project does not own Claude Desktop. Do not remove upstream credits, hide the unofficial status, or imply Anthropic supports Linux Desktop unless Anthropic publishes that support.

## Safety Rules

- Do not commit Anthropic app binaries (`.AppImage`, `.deb`, `.msix`, `.dmg`, `.pkg`).
- Keep install scripts readable Bash, with clear paths and rollback behavior.
- Preserve user config under `~/.config/Claude`; repair scripts may back it up but must not delete it without an explicit flag.
- Default to conservative/stable releases over newest upstream if the newest repack has known launch bugs.
- Credit upstream projects and maintainers clearly in docs and release notes.

## Runtime Defaults

- Installed app path: `/opt/claude-desktop-linux/ClaudeDesktop.AppImage`
- Launcher path: `/usr/local/bin/claude-desktop-linux`
- User fallback launcher: `~/.local/bin/claude-desktop-linux-stable`
- App menu entry: `/usr/share/applications/claude-desktop-linux.desktop`
- Desktop shortcut: `~/Desktop/Claude Desktop.desktop`
- Default Electron workaround: `CLAUDE_DISABLE_GPU=full`

