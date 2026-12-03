--background
-- Wallpaper: awww (daemon + transitions) with wallust palette generation.

local mainMod = "SUPER"

-- Pick a random wallpaper and regenerate the palette.
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("~/.config/hypr/scripts/wallpaper-switch.sh next"))

hl.on("hyprland.start", function()
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper-switch.sh restore")
end)
