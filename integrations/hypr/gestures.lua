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
