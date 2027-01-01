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

	xwayland = {force_zero_scaling = true,},
	dwindle = {preserve_split = true,},
	master = {new_status = "master",},
	scrolling = {fullscreen_on_one_column = true,},
	misc = {
		allow_session_lock_restore = true,
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		background_color = 0x111111,
	},
	input = {
		kb_layout = "fr",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",
		follow_mouse = 1,
		sensitivity = 0,
		touchpad = {natural_scroll = false,},
	}
})

hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})

hl.layer_rule({
	name = "quickshell-blur",
	match = {
		namespace = "^(quickshell-wallpaper-picker|quickshell-launcher|quickshell-power-menu|notifications|control-center|osd|idle-screen)$",
	},
	blur = true,
})

require("env")
require("animations")
require("gestures")
require("keybinding")
require("windows")
require("autostart")
require("monitor")
require("cursor")

