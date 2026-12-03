--omarchy_windows
-- Float common utility windows (omarchy does this per-app in default/hypr/apps).

local float_classes = {
    "pavucontrol",
    "org.pulseaudio.pavucontrol",
    "blueman-manager",
    "nm-connection-editor",
    "nwg-look",
    "lxappearance",
    "yad",
    "zenity",
    "pinentry",
    "Gcr-prompter",
    "org.gnome.Calculator",
    "filechooser",
}

for _, class in ipairs(float_classes) do
    hl.window_rule({ match = { class = "(" .. class .. ")" }, float = true })
end

-- File manager properties / rename dialogs.
hl.window_rule({
    match = { class = "^(org\\.gnome\\.Nautilus)$", title = "^(Properties|Rename.*)$" },
    float = true,
})
