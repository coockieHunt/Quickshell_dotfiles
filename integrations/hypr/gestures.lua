-- File: gestures.lua
-- Purpose: Defines touchpad gestures for workspace and window controls
-- Last modified: 2026-10-27
-- Imported by: hyprland.lua

local QS = "qs ipc call "

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

hl.gesture({
    fingers = 3,
    direction = "up",
    action = function() hl.exec_cmd(QS .. "bar toggle") end,
})

hl.gesture({ fingers = 3, direction = "down", action = "fullscreen" })
