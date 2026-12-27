local suppressMaximizeRule = hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})


hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name  = "imv-popup",
    match = { class = "^imv$" },

    float  = true,
    center = true,
    size = {"monitor_w * 0.7", "monitor_h * 0.7"},
})



hl.window_rule({
    match = { class = "^idle-screen-term$" },
    fullscreen = true,
    border_size = 0,
    rounding = 0,
    float = false,
})

hl.window_rule({
    name  = "loupe-center",
    match = {
        class = "^org\\.gnome\\.Loupe$",
    },

    float  = true,
    center = true,
    size   = {"monitor_w * 0.7", "monitor_h * 0.7"},
})

hl.window_rule({
    name  = "youtube-pip",
    match = {
        class = "^firefox$",
        title = "^(Picture-in-Picture|Incrustation vidéo)$",
    },

    float = true,
    pin   = true,
    size  = {"480", "270"},
    move  = "monitor_w-window_w-20 40",
})

hl.window_rule({
    name  = "satty-center",
    match = {
        class = "^com\\.gabm\\.satty$",
    },
    size = {"monitor_w * 0.75", "monitor_h * 0.75"},
    float  = true,
    center = true,
})

hl.window_rule({
    name = "mpv",
    match = {
        class = "^mpv$",
    },
    size = {"monitor_w * 0.75", "monitor_h * 0.75"},
    float = true,
    center = true,
})


hl.window_rule({
    name  = "swayimg-center-float",
    match = {
        class = "^(swayimg)$",
    },

    float  = true,
    center = true,
    size   = "(monitor_w*0.6) (monitor_h*0.7)",
})

-- rule for modal and dialog windows
hl.window_rule({
    name   = "modales-centrees",
    match  = { modal = true },
    float  = true,
    size   = { "monitor_w*0.6", "monitor_h*0.7" },
    center = true,
})

hl.window_rule({
    name   = "dialogues-centres",
    match  = { title = "^(Open File|Save As|Ouvrir.*|Enregistrer.*|Préférences|Preferences|Settings)$" },
    float  = true,
    size   = { "monitor_w*0.6", "monitor_h*0.7" },
    center = true,
})
--

require("fix")
