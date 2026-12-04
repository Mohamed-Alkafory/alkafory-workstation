#!/bin/sh
# Caelestia theme post-hook.
# Caelestia hardcodes the GTK3 theme to adw-gtk3-dark on every apply, which
# leaves GTK3 apps dark even when the scheme mode is light. This hook runs
# after Caelestia's own apply step and picks the matching theme variant.
# Receives SCHEME_MODE=light|dark from Caelestia.

[ -n "$SCHEME_MODE" ] || exit 0

case "$SCHEME_MODE" in
    light)
        dconf write /org/gnome/desktop/interface/gtk-theme "'adw-gtk3'"
        ;;
    dark)
        dconf write /org/gnome/desktop/interface/gtk-theme "'adw-gtk3-dark'"
        ;;
esac
