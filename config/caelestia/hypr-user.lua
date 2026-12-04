-- User overrides for Caelestia (kept across updates).

-- Keyboard: English (US) + Arabic, with Alt+Shift to toggle layouts.
-- Existing input settings in hyprland/input.lua are left untouched.
hl.config({
    input = {
        kb_layout  = "us,ara",
        kb_options = "grp:alt_shift_toggle",
    },
})

-- Display: internal 3840x2400 panel. 2x integer scaling -> 1920x1200 logical,
-- crisp text without fractional-scaling blur.
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = 2,
})
