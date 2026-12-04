# Keyboard shortcuts

Source of truth: `config/hypr/variables.lua` (`kb…` values) and
`config/hypr/hyprland/keybinds.lua`. `SUPER` is the Windows key.

After editing, reload with `hyprctl reload`.

## Applications

| Shortcut | Action |
|---|---|
| `SUPER` (tap/release) | Caelestia launcher |
| `SUPER + T` | Kitty terminal |
| `SUPER + W` | Brave |
| `SUPER + C` | VS Code OSS (`codium`) |
| `SUPER + E` | Thunar file manager |
| `CTRL + ALT + V` | Audio settings (`pwvucontrol`) |
| `SUPER + N` | Caelestia sidebar |
| `SUPER + K` | Show all shell panels |

## Window management

Windows tile automatically with Hyprland's dwindle layout.

### Focus and movement

| Shortcut | Action |
|---|---|
| `SUPER + ← / → / ↑ / ↓` | Focus window in that direction |
| `SUPER + SHIFT + ← / → / ↑ / ↓` | Move active window in that direction |
| `ALT + TAB` / `SHIFT + ALT + TAB` | Cycle windows forward / back |
| `SUPER + Z` or `SUPER + left-drag` | Move floating window with mouse |
| `SUPER + X` or `SUPER + right-drag` | Resize window with mouse |

### Size and layout

| Shortcut | Action |
|---|---|
| `SUPER + -` / `SUPER + =` | Decrease / increase width (10% steps) |
| `SUPER + SHIFT + -` / `SUPER + SHIFT + =` | Decrease / increase height |
| `SUPER + ALT + ← / →` | Decrease / increase width (alternate) |
| `SUPER + ALT + ↑ / ↓` | Decrease / increase height (alternate) |
| `CTRL + SUPER + \` | Center window |
| `CTRL + SUPER + ALT + \` | Resize to 55% × 70% and center |
| `SUPER + ALT + \` | Picture-in-picture: float, pin, quarter-height, bottom-right |
| `SUPER + F` | Fullscreen |
| `SUPER + ALT + F` | Maximised (fullscreen with border) |
| `SUPER + ALT + Space` | Toggle floating / tiling |
| `SUPER + P` | Pin window (visible on all workspaces) |
| `SUPER + Q` | Close active window |

## Workspaces

Workspaces are numbered in blocks of 10: `1–10`, `11–20`, `21–30`, …

| Shortcut | Action |
|---|---|
| `SUPER + 1…0` | Go to workspace 1–10 in the current block |
| `SUPER + SHIFT + 1…0` | Move window there, stay on the current workspace |
| `SUPER + ALT + 1…0` | Move window there and follow it |
| `CTRL + SUPER + 1…0` | Jump to the same slot in another block |
| `CTRL + SUPER + ALT + 1…0` | Move window to that slot in another block |
| `SUPER + Page_Down` / `Page_Up` | Next / previous workspace |
| `CTRL + SUPER + →` / `←` | Next / previous workspace |
| `SUPER + mouse wheel ↓` / `↑` | Next / previous workspace |
| `CTRL + SUPER + mouse wheel ↓` / `↑` | Next / previous workspace block |
| `SUPER + ALT + Page_Down` / `Page_Up` | Move window to next / previous workspace |
| `CTRL + SUPER + SHIFT + →` / `←` | Move window to next / previous workspace |
| `SUPER + ALT + mouse wheel ↓` / `↑` | Move window to next / previous workspace |

## Special workspaces

| Shortcut | Action |
|---|---|
| `SUPER + S` | Toggle the special workspace |
| `SUPER + M` | Toggle music workspace |
| `SUPER + D` | Toggle communication workspace |
| `SUPER + R` | Toggle todo workspace |
| `CTRL + SHIFT + Esc` | Toggle system-monitor workspace |
| `SUPER + ALT + S` or `CTRL + SUPER + SHIFT + ↑` | Move window into special workspace |
| `CTRL + SUPER + SHIFT + ↓` | Move window out of special workspace |

## Window groups

| Shortcut | Action |
|---|---|
| `SUPER + ,` | Toggle group |
| `SUPER + SHIFT + ,` | Lock group |
| `SUPER + U` | Remove window from group |
| `CTRL + ALT + TAB` / `CTRL + SHIFT + ALT + TAB` | Cycle inside group forward / back |

## Screenshots and recording

| Shortcut | Action |
|---|---|
| `Print` | Screenshot (Caelestia) |
| `SUPER + SHIFT + S` | Freeze screen for screenshot |
| `SUPER + SHIFT + ALT + S` | Region screenshot |
| `CTRL + ALT + R` | Record screen |
| `SUPER + ALT + R` | Record with sound |
| `SUPER + SHIFT + ALT + R` | Record region |
| `SUPER + SHIFT + C` | Colour picker (`hyprpicker`) |

## Media and system

| Shortcut | Action |
|---|---|
| `CTRL + SUPER + Space` | Play / pause media |
| `CTRL + SUPER + Equal` / `Minus` | Next / previous track |
| `CTRL + SUPER + Backspace` | Stop media |
| `SUPER + SHIFT + M` | Mute audio |
| `XF86AudioRaiseVolume` / `LowerVolume` | Volume up / down |
| `XF86AudioMicMute` | Mute microphone |
| `XF86MonBrightnessUp` / `Down` | Brightness up / down |
| `SUPER + L` | Lock screen |
| `SUPER + ALT + L` | Restore shell + lock (recovery) |
| `SUPER + SHIFT + L` | Sleep |
| `CTRL + ALT + Delete` | Session menu |
| `SUPER + SHIFT + D` | Toggle dark / light scheme |

## Clipboard and emoji

| Shortcut | Action |
|---|---|
| `SUPER + V` | Clipboard history |
| `SUPER + ALT + V` | Delete from clipboard history |
| `CTRL + SHIFT + ALT + V` | Copy the newest clipboard entry (press `Ctrl+V` to paste) |
| `SUPER + .` | Emoji picker |

## Shell maintenance

| Shortcut | Action |
|---|---|
| `CTRL + SUPER + SHIFT + R` | Kill Caelestia shell |
| `CTRL + SUPER + ALT + R` | Restart Caelestia shell |
| `SUPER + ALT + F12` | Test notification |

## Mouse gestures

| Gesture | Action |
|---|---|
| 3-finger swipe | Workspace swipe (Caelestia/Hyprland gestures) |
| `SUPER + left-drag` | Move window |
| `SUPER + right-drag` | Resize window |
| `SUPER + wheel` | Switch workspace |
| `CTRL + SUPER + wheel` | Switch workspace block |
