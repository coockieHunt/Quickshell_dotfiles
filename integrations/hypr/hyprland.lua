------------------
---- SNIPETS  ----
------------------
local QS = "qs ipc call " --WARN SPACE

----------------
---- CURSOR ----
----------------
hl.config({
	cursor = {
		no_hardware_cursors = 0,
		inactive_timeout = 0,
	},
})

------------------
---- MONITORS ----
------------------

hl.monitor({ output = "DP-3", mode = "1920x1080@100", position = "0x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "1920x0", scale = 1 })
hl.workspace_rule({ workspace = "1", monitor = "DP-3", default = true })
hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-1", default = true })

---------------------
---- MY PROGRAMS ----
---------------------

local terminal = "kitty"
local fileManager = "dolphin"

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 3,

		border_size = 1,

		col = {
			active_border = "rgb(a6d394)",
			inactive_border = "rgb(272b25)",
		},

		resize_on_border = true,
		allow_tearing = false,

		layout = "dwindle",
	},

	decoration = {
		rounding = 4,
		rounding_power = 2,

		active_opacity = 1.0,
		inactive_opacity = 0.99,

		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = 0xee1a1a1a,
		},

		blur = {
			enabled = true,
			size = 10,
			passes = 1,
			vibrancy = 0.1,
		},
	},

	xwayland = {
		force_zero_scaling = true,
	},
})

hl.layer_rule({
	name = "quickshell-blur",
	match = {
		namespace = "^(quickshell-wallpaper-picker|quickshell-launcher|quickshell-power-menu|notifications|control-center|osd|idle-screen)$",
	},
	blur = true,
})

hl.config({
	dwindle = {
		preserve_split = true,
	},
})

hl.config({
	master = {
		new_status = "master",
	},
})

hl.config({
	scrolling = {
		fullscreen_on_one_column = true,
	},
})

----------------
----  MISC  ----
----------------

hl.config({
	misc = {
		allow_session_lock_restore = true,
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		background_color = 0x111111,
	},
})

---------------
---- INPUT ----
---------------

hl.config({
	input = {
		kb_layout = "fr",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",

		follow_mouse = 1,

		sensitivity = 0,

		touchpad = {
			natural_scroll = false,
		},
	},
})

hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})

------------------
--- ANIMATIONS ---
------------------
require("animations")

------------------
---- GESTURES ----
------------------
require("gestures")

---------------------
---- KEYBINDINGS ----
---------------------
require("keybinding")

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------
require("windows")

-------------------
---- AUTOSTART ----
-------------------
require("autostart")
