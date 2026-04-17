# Elite Tools, April 2026

This project should make Claude Desktop useful on Linux without turning a user's machine into a mystery box. Tools are grouped by trust level.

## Built Into Claude Desktop Now

Official Claude Desktop currently centers on Chat, Cowork, and Code. The current desktop experience includes desktop extensions, local connectors, Claude Code inside the app, preview panes, diff review, terminal panes, plugins, skills, SSH sessions, and computer use toggles where the account and platform support them.

Linux is still unofficial. Anthropic's Claude Code Desktop docs state the desktop app is available on macOS and Windows only, so Linux builds must stay clear about being community repacks.

## Safe Defaults

These are useful for most developers and operators:

- `ripgrep`, `fd-find`, `bat`, `eza`, `git-delta`, `lazygit`
- `btop`, `nvtop`, `tldr`, `shellcheck`, `shfmt`
- `jq`, `curl`, `wget`, `gh`, `fzf`, `tmux`
- `xdotool`, `scrot`, ImageMagick `import`, `wmctrl`, `gnome-screenshot`
- `sqlite3`, `socat`, `libnotify-bin`

Run:

```bash
./tools/install-power-tools.sh
```

To install missing packages:

```bash
./tools/install-power-tools.sh --install
```

## MCP And Plugin Stack

Recommended starting point:

- Context7: live, version-specific docs for coding work.
- Playwright MCP: browser automation, screenshots, and UI QA.
- Filesystem MCP: only scoped to trusted folders.
- Git/GitHub tools: only when the user understands repository and token access.
- Figma connector/MCP: only when a design workflow needs it.
- Linear/Notion/Slack/Google Drive connectors: prefer official Claude connectors when available.

Example config lives at:

```text
config/mcp-presets/elite-local.example.json
```

Do not overwrite `~/.config/Claude/claude_desktop_config.json`. Merge intentionally and keep secrets out of git.

## Bleeding Edge Rules

- Track official Claude Desktop releases, but do not silently install a known-broken Linux repack.
- Keep a root fallback and a user-level active AppImage.
- Back up before every user AppImage update.
- Keep `./tools/rollback.sh` working.
- Credit upstream maintainers and link exact release/PR provenance.

## Current April 17, 2026 Edge State

- Official Windows download redirects to Claude Desktop `1.3109.0`.
- `aaddrick/claude-desktop-debian` released `v1.3.31+claude1.3109.0`.
- That release has a known Cowork startup regression: `e.existsSync is not a function`.
- PR #414 fixes the `$`-prefixed minified variable capture bug and passed CI for amd64 AppImage/deb/rpm.
- This project can install the PR #414 amd64 AppImage as a temporary hotfix until a new upstream release lands:

```bash
./tools/install-edge-hotfix-pr414.sh
```
