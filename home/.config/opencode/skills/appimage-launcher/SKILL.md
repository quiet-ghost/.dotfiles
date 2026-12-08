---
name: appimage-launcher
description: Add a downloaded AppImage to the omacast/app launcher on the user's Arch/Omarchy machines. Use when the user downloads an AppImage, asks to put it in the launcher, or mentions appimage-sync, ~/Applications, or OpenCode Rune updates.
---

# AppImage launcher (appimage-sync)

`~/Applications` is watched by `appimage-sync.path`. The script `~/.local/bin/appimage-sync` reads each AppImage's embedded name and icon and writes launcher entries to `~/.local/share/applications`, which omacast reads. It never executes the AppImage.

## Add or update an app

1. Download the AppImage.
2. Move it into `~/Applications`. No chmod needed; the sync makes it executable.

The sync runs automatically. The newest build of an app takes over its launcher entry, so delete old builds whenever; entries and icons for deleted files are cleaned up too.

## Gotchas

- File names may contain only letters, digits, spaces and `._+-`. Browsers save re-downloads as `Name...(1).AppImage`; rename before moving or the file is skipped.
- If the entry does not appear, run `omacast reload`, then check the sync: `systemctl --user start appimage-sync.service`.
- The sync needs `unsquashfs` from `squashfs-tools` (`sudo pacman -S squashfs-tools`). Without it, it exits without changing anything.

## Setup locations

- Script: `~/.local/bin/appimage-sync` (dotfiles `home/.local/bin/`).
- Units: `~/.config/systemd/user/appimage-sync.{path,service}` (dotfiles `home/.config/systemd/user/`).
- Same setup on `ghost-dev` (SSH).
