# SDDM + Caelestia Locklike

## Goal

Replace the text `ly` greeter with the Caelestia-styled SDDM greeter, matched
to the Hyprland desktop (same wallpaper/avatar/colours), and fix the tiny UI on
the 3840×2400 internal panel.

## Components

| Piece | Value |
|---|---|
| Display manager | `sddm` |
| Theme package | `caelestia-sddm-locklike-git` |
| Theme path | `/usr/share/sddm/themes/caelestia/` |
| Main config | `/etc/sddm.conf` |
| Caelestia template | `config/caelestia/templates/sddm-theme.conf` |
| Greeter backend | X11 (`QT_QPA_PLATFORM=xcb`) |

`ly` is still installed but disabled, so it remains a fallback.

## `/etc/sddm.conf`

```ini
[General]
DisplayServer=x11
GreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1,QT_QPA_PLATFORM=xcb,QT_SCALE_FACTOR=2

[Theme]
Current=caelestia
CursorTheme=Bibata-Modern-Ice
CursorSize=48
```

Why these values:

- `QT_SCALE_FACTOR=2` — the panel is 3840×2400 and Hyprland runs at scale 2.
  The Locklike theme is built for a 1920×1080 logical canvas, so 2× makes the
  greeter readable instead of tiny.
- `CursorSize=48` — 24 (Hyprland) × 2 = 48 in the greeter.
- `QML_XHR_ALLOW_FILE_READ=1` — lets the theme read local assets.
- `DisplayServer=x11` — the greeter runs on XCB; the session itself remains
  Wayland.

SDDM reads this file **when the daemon starts**. Changing scale requires a
reboot, not only a logout.

## Theme settings

Caelestia generates/syncs the theme's `theme.conf` from
`config/caelestia/templates/sddm-theme.conf`. Local choices:

- `ap=true` — 12-hour clock.
- `sessionPicker=true` — session picker on the login screen.
- `backgroundVideoEnabled=true` — requested, but currently the static wallpaper
  is what renders.
- Colours are template variables; do not hardcode them.

## Install

```bash
sudo ./scripts/setup-sddm.sh
sudo reboot
```

The script:

1. Backs up `/etc/sddm.conf` (and the previous unit state) to
   `/var/backups/caelestia-sddm-<timestamp>/`.
2. Installs `system/sddm.conf`.
3. Disables `ly@tty1.service`, enables `sddm.service`.

## Verify

```bash
systemctl status sddm --no-pager
cat /etc/sddm.conf
```

At the greeter you should see the Caelestia card, a 12-hour clock, the session
picker, and a readable cursor at 2× scale.

## Known issue: video wallpaper

`qt6-multimedia` and `qt6-base` are temporarily out of sync on this machine
(`6.12.1` vs `6.12.0`), which breaks the greeter's video wallpaper. The static
wallpaper path works and the log noise is harmless. Do not run a full system
update just for this.

## Revert

```bash
sudo systemctl disable --now sddm.service
sudo cp /var/backups/caelestia-sddm-<timestamp>/sddm.conf /etc/sddm.conf
sudo systemctl enable --now ly@tty1.service
```

Or reinstall the stock SDDM config:

```bash
sudo pacman -S sddm
```
