--omarchy_look
-- Omarchy look'n'feel (default/hypr/looknfeel.lua), adapted:
--   gaps 5/10, border 2, rounding 0, shadows off.
-- Blur is intentionally left to settings/blur_system.lua (kept on).

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        layout = "dwindle",
    },

    decoration = {
        rounding = 0,
        shadow = {
            enabled = false,
        },
    },

    dwindle = {
        preserve_split = true,
        force_split = 2,
    },

    master = {
        new_status = "master",
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        background_color = "rgb(000000)",
        focus_on_activate = true,
        vrr = 0,
    },

    cursor = {
        hide_on_key_press = true,
        warp_on_change_workspace = 1,
    },
})
