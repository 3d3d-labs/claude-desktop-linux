# Assets

This folder may hold local install payloads while developing or repairing an install.

Do not commit Claude Desktop binaries. The `.gitignore` intentionally excludes:

- `*.AppImage`
- `*.deb`
- `*.rpm`
- `*.msix`
- `*.dmg`
- `*.pkg`

The community installer should download upstream release artifacts or use a local file placed here by the user.

