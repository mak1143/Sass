-- Hotkeys ported from omarchy's tiling set, renamed and adapted to this layout.
-- Loaded last so these win over the older manual_settings binds.

local mainMod = "SUPER"

-- Minimize: hide the window on a special workspace. There is no dock here, so
-- SUPER+ALT+M brings the whole minimised set back.
hl.bind(mainMod .. " + M", hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
hl.bind(mainMod .. " + ALT + M", hl.dsp.workspace.toggle_special("minimized"))

-- Full width (maximized). Maximise used to sit on SUPER+M, which is now minimise.
hl.bind(mainMod .. " + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))

-- Tiling
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + SHIFT + TAB", hl.dsp.focus({ workspace = "m-1" }))
hl.bind("ALT + TAB", hl.dsp.window.cycle_next())
hl.bind("ALT + SHIFT + TAB", hl.dsp.window.cycle_next({ next = false }))

-- Window groups
hl.bind(mainMod .. " + G", hl.dsp.group.toggle())
hl.bind(mainMod .. " + ALT + G", hl.dsp.window.move({ out_of_group = true }))
hl.bind(mainMod .. " + ALT + LEFT", hl.dsp.window.move({ into_group = "l" }))
hl.bind(mainMod .. " + ALT + RIGHT", hl.dsp.window.move({ into_group = "r" }))
hl.bind(mainMod .. " + ALT + UP", hl.dsp.window.move({ into_group = "u" }))
hl.bind(mainMod .. " + ALT + DOWN", hl.dsp.window.move({ into_group = "d" }))
hl.bind(mainMod .. " + ALT + TAB", hl.dsp.group.next())
hl.bind(mainMod .. " + SHIFT + ALT + TAB", hl.dsp.group.prev())

-- Themes: pick a theme (palette + wallpaper), or cycle the current theme's wallpapers.
-- paused: theme switching
-- hl.bind(mainMod .. " + CTRL + T", hl.dsp.exec_cmd("~/.config/theme/scripts/theme-picker.sh"))
-- hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd("~/.config/theme/scripts/theme-bg-next.sh"))
