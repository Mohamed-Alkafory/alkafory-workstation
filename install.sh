#!/usr/bin/env bash
# Link this repo's user config into ~/.config, with backups.
#
# Usage:
#   ./install.sh            apply
#   ./install.sh --dry-run  print actions only
#   ./install.sh --help
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$STATE_DIR/backups/dotfiles-$STAMP"
DRY_RUN=0

usage() {
    sed -n '2,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $arg" >&2; usage; exit 2 ;;
    esac
done

say() { printf '%s\n' "$*"; }
run() {
    if ((DRY_RUN)); then
        printf '  [dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

backup_target() {
    local dest="$1"
    [[ -e "$dest" || -L "$dest" ]] || return 0

    local rel="${dest#"$HOME"/}"
    local out="$BACKUP_DIR/$rel"
    say "  backup: $dest"
    run mkdir -p "$(dirname "$out")"
    run mv "$dest" "$out"
}

link_path() {
    local src="$REPO_DIR/$1" dest="$2"

    if [[ ! -e "$src" ]]; then
        echo "Missing repo file: $src" >&2
        exit 1
    fi

    if [[ -L "$dest" ]] && [[ "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]]; then
        say "  ok:     $dest (already linked)"
        return 0
    fi

    backup_target "$dest"
    run mkdir -p "$(dirname "$dest")"
    run ln -s "$src" "$dest"
    say "  link:   $dest -> $src"
}

copy_with_home() {
    local src="$REPO_DIR/$1" dest="$2"

    [[ -f "$src" ]] || { echo "Missing repo file: $src" >&2; exit 1; }
    backup_target "$dest"
    run mkdir -p "$(dirname "$dest")"
    if ((DRY_RUN)); then
        say "  [dry-run] sed s|__HOME__|$HOME|g $src > $dest"
    else
        sed "s|__HOME__|$HOME|g" "$src" > "$dest"
    fi
    say "  copy:   $dest (template)"
}

if [[ "$REPO_DIR" == "$HOME" ]]; then
    echo "Refusing to install from \$HOME itself." >&2
    exit 1
fi

if [[ ! -d /usr/share/quickshell/caelestia && ! -d /etc/xdg/quickshell/caelestia ]]; then
    say "Warning: Caelestia does not appear to be installed." >&2
    say "Install caelestia-shell before using these dotfiles." >&2
    say ""
fi

say "Repo:   $REPO_DIR"
say "Config: $CONFIG_DIR"
say "Backup: $BACKUP_DIR"
((DRY_RUN)) && say "Mode:   DRY RUN"
say ""

# --- Hyprland -------------------------------------------------------------
say "Hyprland"
link_path "config/hypr/hyprland.lua" "$CONFIG_DIR/hypr/hyprland.lua"
link_path "config/hypr/variables.lua" "$CONFIG_DIR/hypr/variables.lua"
link_path "config/hypr/hyprland" "$CONFIG_DIR/hypr/hyprland"
link_path "config/hypr/utils" "$CONFIG_DIR/hypr/utils"
link_path "config/hypr/scheme/default.lua" "$CONFIG_DIR/hypr/scheme/default.lua"

# --- Caelestia ------------------------------------------------------------
say "Caelestia"
link_path "config/caelestia/shell.json" "$CONFIG_DIR/caelestia/shell.json"
link_path "config/caelestia/hypr-user.lua" "$CONFIG_DIR/caelestia/hypr-user.lua"
link_path "config/caelestia/hypr-vars.lua" "$CONFIG_DIR/caelestia/hypr-vars.lua"
link_path "config/caelestia/user-config.fish" "$CONFIG_DIR/caelestia/user-config.fish"
link_path "config/caelestia/hooks" "$CONFIG_DIR/caelestia/hooks"
link_path "config/caelestia/templates" "$CONFIG_DIR/caelestia/templates"
copy_with_home "config/caelestia/cli.json" "$CONFIG_DIR/caelestia/cli.json"

# --- Terminals & CLI tools ------------------------------------------------
say "Terminal and CLI tools"
link_path "config/kitty" "$CONFIG_DIR/kitty"
link_path "config/fish" "$CONFIG_DIR/fish"
link_path "config/starship.toml" "$CONFIG_DIR/starship.toml"
link_path "config/btop" "$CONFIG_DIR/btop"
link_path "config/cava" "$CONFIG_DIR/cava"
link_path "config/fastfetch" "$CONFIG_DIR/fastfetch"

# --- Editors --------------------------------------------------------------
say "Editors"
link_path "config/zed/themes" "$CONFIG_DIR/zed/themes"
link_path "config/vscode/User/settings.json" "$CONFIG_DIR/Code - OSS/User/settings.json"

say ""
if ((DRY_RUN)); then
    say "Dry run complete. Re-run without --dry-run to apply."
    exit 0
fi

say "Done. Existing files were moved to:"
say "  $BACKUP_DIR"
say ""
say "Next:"
say "  hyprctl reload"
say "  caelestia shell -r          # after Caelestia/QML changes"
say "  sudo ./scripts/setup-sddm.sh"
say "  pkexec ./scripts/apply-caelestia-patches.sh"
