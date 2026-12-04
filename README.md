# alkafory workstation

My personal Linux workstation: **CachyOS + Hyprland + Caelestia**, with a
Caelestia-styled SDDM login, a Fish/Kitty terminal stack, and reproducible
dotfiles.

This repo is the source of truth for the desktop. It is intentionally small,
readable, and reversible: everything is plain config, and `install.sh` backs up
anything it replaces.

> Private personal repo. It is not a distro, installer ISO, or supported
> product. Treat the package list as a snapshot, not a manifest.

## Table of contents

- [What this is](#what-this-is)
- [Screenshots](#screenshots)
- [Stack](#stack)
- [Repository layout](#repository-layout)
- [Install](#install)
- [Post-install steps](#post-install-steps)
- [Desktop behaviour](#desktop-behaviour)
- [Keyboard shortcuts](#keyboard-shortcuts)
- [Packages](#packages)
- [Design decisions](#design-decisions)
- [Restore / uninstall](#restore--uninstall)
- [Notes](#notes)

## What this is

| Area | Choice |
|---|---|
| Distro | CachyOS (Arch-based), `linux-cachyos` |
| Compositor | Hyprland (Lua config via `hyprland.lua`) |
| Desktop shell | [Caelestia](https://github.com/caelestia) (Quickshell) |
| Login | SDDM + `caelestia-sddm-locklike-git` (ly kept as fallback, disabled) |
| Terminal | Kitty |
| Shell | Fish + Starship, direnv, zoxide, eza |
| Editor | VS Code OSS (`code`), Zed theme included |
| Fonts | JetBrainsMono Nerd Font, CaskaydiaCove Nerd Font Mono (bar) |
| Cursor | Bibata-Modern-Ice, size 24 (Hyprland) / 48 (SDDM) |
| Monitor | `eDP-1` 3840×2400 at scale 2 |

## Screenshots

No screenshots are committed yet. Add them under `docs/images/` and link them
here when the desktop is in a state worth showing.

## Stack

- **Hyprland** tiles automatically (dwindle). Gaps, rounding, blur, shadows and
  borders are driven from `config/hypr/variables.lua` and the active Caelestia
  colour scheme.
- **Caelestia** owns the bar, launcher, notifications, lock screen, wallpapers,
  theme generation, and the SDDM theme sync.
- **Dark/light** are a matched pair: Caelestia `nordwalnut/default` (dark) and
  Warm Walnut (light). `SUPER + SHIFT + D` toggles the mode.
- **Arabic + English** input: `us,ara` with `grp:alt_shift_toggle`. The bar
  shows `En` / `ar`, with a small patch to `StatusIcons.qml`.
- **Pinned apps** (Brave and VS Code) live in the left bar above the clock,
  rendered by a patched Caelestia `AppDock.qml`.

## Repository layout

```text
.
├── config/                  # mirrors ~/.config
│   ├── hypr/                # Hyprland Lua config + user variables
│   ├── caelestia/           # shell.json, theme hook, SDDM template
│   ├── kitty/               # terminal config + shortcut notes
│   ├── fish/                # shell config, greeting, universal vars
│   ├── btop/                # config + Caelestia theme
│   ├── cava/                # audio visualiser
│   ├── fastfetch/           # greeting card
│   ├── starship.toml        # prompt
│   ├── zed/themes/          # Caelestia Zed theme
│   └── vscode/User/         # VS Code OSS settings
├── system/
│   ├── sddm.conf            # greeter theme + scaling + cursor
│   └── caelestia-patches/   # AppDock.qml + StatusIcons keyboard patch
├── packages/explicit.txt    # pacman -Qqe snapshot (reference only)
├── scripts/
│   ├── apply-caelestia-patches.sh
│   └── setup-sddm.sh
├── docs/
│   ├── SHORTCUTS.md
│   └── SDDM.md
└── install.sh
```

## Install

Requirements: Arch-based system with Caelestia already installed (the shell
package provides `~/.config/hypr` scaffolding and the `caelestia` CLI).

```bash
git clone <private-repo-url> ~/Projects/alkafory-workstation
cd ~/Projects/alkafory-workstation
./install.sh --dry-run   # inspect what would change
./install.sh
```

What `install.sh` does:

1. Creates a timestamped backup under
   `~/.local/state/backups/dotfiles-<timestamp>/`.
2. Moves existing targets there, then symlinks the repo versions into
   `~/.config`.
3. Writes `caelestia/cli.json` with this machine's `$HOME` (the hook path is
   machine-specific, so it is copied rather than symlinked).
4. Leaves generated/runtime Caelestia data (`scheme/current.*`, backups,
   monitor state) alone.

It does **not** install packages, edit `/etc`, or restart the shell.

## Post-install steps

```bash
# Reload Hyprland config
hyprctl reload

# Restart Caelestia after QML/config changes
caelestia shell -r

# Optional: Caelestia SDDM theme + 2x greeter scaling
sudo ./scripts/setup-sddm.sh

# Optional: pinned bar apps + En/ar keyboard label patches
pkexec ./scripts/apply-caelestia-patches.sh
```

The SDDM scaling change is read when the daemon starts, so reboot (not just
logout) after running `setup-sddm.sh`.

## Desktop behaviour

- **Bar**: logo, workspaces, active window, tray, `apps` (pinned Brave/VS Code),
  clock, status icons, power. The `apps` entry is a local Caelestia patch; see
  `system/caelestia-patches/`.
- **Launcher favourites**: `launcher.favouriteApps` in
  `config/caelestia/shell.json` pins `brave-browser` and `code-oss`.
- **Scheme toggle**: `SUPER + SHIFT + D` flips `caelestia scheme` between dark
  and light, and the GTK post-hook switches `adw-gtk3-dark` / `adw-gtk3`.
- **Login**: SDDM Caelestia Locklike theme, 12-hour clock, session picker,
  synced wallpaper/avatar, `QT_SCALE_FACTOR=2`, cursor size 48.
- **Input**: US + Arabic, Alt+Shift toggles layouts silently (no toast). The
  bar label is localised to `En` / `ar`.
- **Idle**: lock after 3 min, display off after 5 min, suspend after 10 min
  (managed by Caelestia).
- **Terminal**: Kitty replays Caelestia's last OSC palette at startup, then
  starts Fish. Transparency 0.90; blur comes from Hyprland.

## Keyboard shortcuts

Full list: [`docs/SHORTCUTS.md`](docs/SHORTCUTS.md). The essentials:

| Shortcut | Action |
|---|---|
| `SUPER` (tap) | Launcher |
| `SUPER + T / W / C / E` | Terminal / Brave / editor / files |
| `SUPER + ←/→/↑/↓` | Focus window |
| `SUPER + SHIFT + ←/→/↑/↓` | Move window |
| `SUPER + Q` | Close window |
| `SUPER + F` | Fullscreen |
| `SUPER + ALT + F` | Maximised (bordered fullscreen) |
| `SUPER + ALT + Space` | Toggle floating |
| `SUPER + P` | Pin window |
| `SUPER + - / =` | Shrink / grow width |
| `SUPER + SHIFT + - / =` | Shrink / grow height |
| `SUPER + 1…0` | Go to workspace |
| `SUPER + SHIFT + 1…0` | Move window to workspace (silent) |
| `SUPER + ALT + 1…0` | Move window and follow |
| `SUPER + S` | Special workspace |
| `SUPER + L` | Lock |
| `SUPER + SHIFT + D` | Dark / light mode |
| `CTRL + ALT + Delete` | Session menu |

All `kb…` values are editable in `config/hypr/variables.lua`.

## Packages

`packages/explicit.txt` is a `pacman -Qqe` snapshot taken on 2026-12-04. It
includes CachyOS base packages, kernels, firmware, and hardware-specific
drivers, so **do not** pipe it into `pacman -S` blindly.

For a fresh machine, install the desktop stack explicitly, for example:

```bash
paru -S --needed hyprland caelestia-shell caelestia-cli \
  caelestia-sddm-locklike-git sddm kitty fish starship \
  btop cava fastfetch zed code brave-bin
```

Then compare `pacman -Qqe` with the snapshot and cherry-pick what you need.

## Design decisions

1. **Symlink dotfiles, patch system files explicitly.** User config is safe to
   link. Files under `/etc` and `/usr/share` are package-owned, so they are
   handled by idempotent scripts with backups, never by blind symlinks.
2. **Never hardcode the Caelestia palette.** Hyprland reads
   `scheme/current.lua`; Caelestia writes it. The repo only ships
   `scheme/default.lua` as a seed.
3. **Keep generated state out of git.** `scheme/current.*`, Caelestia backups,
   `cli.json`'s absolute hook path, and monitor runtime files are not linked or
   tracked.
4. **Localise, don't replace.** The keyboard indicator keeps Hyprland's raw
   layout codes and only maps them for display (`us → En`, `ara → ar`).
5. **Bar pinned apps are a UI patch.** Caelestia 2.5.0 has no native dock, so
   the repo adds `AppDock.qml` and one `DelegateChoice` to `Bar.qml`. Re-apply
   after Caelestia updates with `scripts/apply-caelestia-patches.sh`.

## Restore / uninstall

Every `install.sh` run prints its backup directory. To restore a file:

```bash
BACKUP=~/.local/state/backups/dotfiles-YYYYMMDD-HHMMSS
rm ~/.config/kitty            # remove the symlink
mv "$BACKUP/.config/kitty" ~/.config/kitty
```

To remove all repo symlinks without restoring:

```bash
find ~/.config -maxdepth 3 -lname "$HOME/Projects/alkafory-workstation/*" -delete
```

System patches keep their own backups; see `docs/SDDM.md` and
`system/caelestia-patches/`.

## Notes

- Caelestia updates can overwrite `AppDock.qml` and `StatusIcons.qml`; re-run
  the patch script after major shell updates.
- `QT_SCALE_FACTOR=2` in `/etc/sddm.conf` matches Hyprland's 2× scale. Without
  it the greeter renders tiny on the 3840×2400 panel.
- The SDDM video wallpaper is optional; a static wallpaper is used because the
  current `qt6-multimedia` / `qt6-base` mismatch breaks video playback.
- Package updates are deliberately not automated here. This repo records
  configuration, not a rolling upgrade policy.
