# Troubleshooting

## First Command

```bash
./tools/doctor.sh
```

## App Does Not Launch From Desktop

On GNOME, desktop `.desktop` launchers may require trust.

Right-click:

```text
Claude Desktop Linux.desktop
```

Then choose:

```text
Allow Launching
```

If that option does not appear, launch from the app grid by searching:

```text
Claude Desktop Linux
```

## App Does Not Launch From App Manager

Check the user app entry first:

```bash
desktop-file-validate ~/.local/share/applications/claude-desktop-linux.desktop
grep '^Exec=' ~/.local/share/applications/claude-desktop-linux.desktop
```

It should point at:

```text
~/.local/bin/claude-desktop-linux
```

If the app grid still finds a stale system entry, search for:

```text
Claude Desktop Linux
```

That entry is intentionally unique and points at the user wrapper.

To refresh the user-owned app-menu entry without admin access:

```bash
./tools/install-user.sh
```

To refresh an older root-owned launcher or system app entry:

```bash
sudo install -m 755 bin/claude-desktop-linux /usr/local/bin/claude-desktop-linux
sudo install -m 644 packaging/claude-desktop-linux.desktop /usr/share/applications/claude-desktop-linux.desktop
sudo update-desktop-database /usr/share/applications
```

## App Opens Then Disappears

Check:

```bash
tail -n 200 ~/.cache/claude-desktop-linux/launcher.log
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

If you see:

```text
The SUID sandbox helper binary was found, but is not configured correctly.
```

Use the wrapper, not the raw AppImage. The wrapper sets:

```text
ELECTRON_DISABLE_SANDBOX=1
--no-sandbox
```

This is the AppImage-safe mode on Ubuntu-style systems where the mounted AppImage cannot provide a root-owned `chrome-sandbox`.

## Window Resize Or Focus Feels Wrong

After opening Claude from the app menu, run:

```bash
./tools/window-check.sh
```

It reports the detected Claude window IDs and geometry through `xdotool`. If the app is open but no window is found, check `StartupWMClass` in the desktop file and the current window manager class with `wmctrl -lx`.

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

## Roll Back A Bad Edge Build

```bash
./tools/rollback.sh
```

If no user backup exists, remove the user AppImage to fall back to the root copy:

```bash
rm ~/.local/share/claude-desktop-linux/ClaudeDesktop.AppImage
```
