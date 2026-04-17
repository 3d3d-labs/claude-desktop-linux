# Claude Tools And Linux Helpers, April 2026

This project aims to ship a practical Claude Desktop Linux experience, not a bare launcher.

## Included In The Setup

- **Claude Desktop AppImage**: Native Linux community repack of the real desktop app.
- **Claude Code CLI**: Detected through PATH, used by desktop features that call into Claude Code.
- **Cowork service**: `cowork-svc-linux` user service, listening on `/run/user/$UID/cowork-vm-service.sock`.
- **Browser tools native host**: Claude Desktop writes native host manifests for supported browsers.
- **Claude Desktop 3D3D launcher**: clears inherited Electron agent variables, disables the AppImage SUID sandbox path, and keeps a GPU-safe default.
- **Computer Use helper tools**:
  - `xdotool`
  - `scrot`
  - ImageMagick `import`
  - `wmctrl`
  - `gnome-screenshot`
  - `xdg-open`
- **Repair/doctor tooling**: Local Bash scripts that inspect the actual install state.

## MCP

Claude Desktop reads MCP config from:

```text
~/.config/Claude/claude_desktop_config.json
```

The project should not overwrite a user's MCP config. Repair scripts validate and preserve it.

Recommended optional MCP/tooling directions:

- Context7 for current library documentation
- Playwright MCP for browser QA and screenshots
- File/project tools scoped to trusted workspaces
- Figma MCP for design-to-code workflows
- GitHub/Linear connectors when credentials are deliberate
- Local manufacturing/business workflows for 3D3D-style operators

Example MCP config:

```text
config/mcp-presets/elite-local.example.json
```

## Stability Defaults

The launcher clears inherited Electron agent variables:

```text
ELECTRON_RUN_AS_NODE
ELECTRON_NO_ATTACH_CONSOLE
```

It also defaults to:

```text
CLAUDE_DISABLE_GPU=full
```

That avoids the Electron/NVIDIA crash observed on the target machine:

```text
GPU process isn't usable. Goodbye.
```

## What Not To Promise

- Do not promise official Anthropic Linux support.
- Do not promise every newest upstream release works immediately.
- Do not claim Cowork/Dispatch behavior is identical to macOS/Windows.
- Do not auto-destroy user config to "fix" problems.

## More

See:

```text
docs/ELITE-TOOLS-APRIL-2026.md
```
