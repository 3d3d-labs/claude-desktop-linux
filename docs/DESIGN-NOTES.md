# Design Notes

The user experience should be boring in the best way: install, search "Claude Desktop Linux", launch, work.

These notes borrow from Ken's local UX research direction:

- Trust beats hype. Show exactly what is installed and where.
- Use plain repair paths. A non-expert should know what button/script to run.
- Make failures visible. Log to `~/.cache/claude-desktop-linux/launcher.log` and send desktop notifications when possible.
- Preserve agency. Never silently delete `~/.config/Claude`.
- Credit upstream. Community software gets stronger when provenance is clear.
- Conservative defaults win. Newest is not best if newest breaks login, GPU, or Cowork.

## Desktop UX Requirements

- App menu entry named **Claude Desktop Linux**
- Desktop shortcut named **Claude Desktop Linux**
- Icon should render from the system icon theme path
- Launcher should work without VS Code, Codex, terminal env, or agent shell variables
- If the user double-clicks and nothing happens, the repair script should be discoverable

## Copy Tone

Created by Ken @ 3d3d.ca.

Voice: practical, generous, slightly rebellious, no fake corporate fog.

Useful line:

> We take good things and make them better.
