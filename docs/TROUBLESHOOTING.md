# Troubleshooting

## First Command

```bash
./tools/doctor.sh
```

## App Does Not Launch From Desktop

On GNOME, desktop `.desktop` launchers may require trust.

Right-click:

```text
Claude Desktop.desktop
```

Then choose:

```text
Allow Launching
```

If that option does not appear, launch from the app grid by searching:

```text
Claude Desktop
```

## App Opens Then Disappears

Check:

```bash
tail -n 200 ~/.cache/claude-desktop-linux-3d3d/launcher.log
tail -n 200 ~/.config/Claude/logs/main.log
```

If you see:

```text
GPU process isn't usable. Goodbye.
```

Keep the default GPU-safe mode:

```bash
CLAUDE_DISABLE_GPU=full claude-desktop-linux
```

## Cannot Find Module `electron`

Some agent/terminal environments set:

```text
ELECTRON_RUN_AS_NODE=1
```

The launcher clears this. If you are running the AppImage manually, use:

```bash
env -u ELECTRON_RUN_AS_NODE -u ELECTRON_NO_ATTACH_CONSOLE /opt/claude-desktop-linux/ClaudeDesktop.AppImage
```

## Cowork Socket Missing

Install/reinstall Cowork:

```bash
./tools/install-cowork.sh
systemctl --user status claude-cowork
```

Expected socket:

```text
/run/user/$UID/cowork-vm-service.sock
```

## Repair Everything

```bash
./tools/repair.sh
```

This backs up config before reinstalling the wrapper layer.

