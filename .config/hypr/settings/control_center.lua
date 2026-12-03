--control_center
-- Floating macOS-style control center panel, anchored under the bar icon.

hl.window_rule({
    name = "control-center",
    match = {
        class = "^(org\\.shoyo\\.ControlCenter|cc)$",
    },
    float = true,
    move = "monitor_w-440 45",
    rounding = 22,
    border_size = 0,
})
