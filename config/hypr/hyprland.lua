-- Hyprland Lua Configuration
-- Migrated from hyprland.conf

------------------
---- MONITORS ----
------------------

-- Default fallback monitor configuration
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = 1,
})

-- Load dynamically managed monitor configuration if present
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/monitors.lua")

---------------------
---- MY PROGRAMS ----
---------------------

local terminal = "alacritty"
local fileManager = "thunar"
local menu = "wofi"

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
	hl.exec_cmd("wifi-manager")
	hl.exec_cmd("waybar")
	hl.exec_cmd("nm-applet --indicator")
end)

-----------------
---- PLUGINS ----
-----------------

pcall(hl.plugin.load, "/var/cache/hyprpm/" .. (os.getenv("USER") or "ataparlar") .. "/hy3/hy3.so")
pcall(hl.plugin.load, "/var/cache/hyprpm/" .. (os.getenv("USER") or "ataparlar") .. "/hyprexpo/hyprexpo.so")

hl.config({
	plugin = {
		hyprexpo = {
			overview_mode = "grid",
			dynamic_grid = 1,
			skip_empty = 1,
			fill_gaps = 0,
			mru_sort = 0,
			animate_entry = true,
			gaps_in = 10,
			gaps_out = 18,
			bg_col = "rgb(141816)",
			tile_rounding = 12,
			tile_rounding_power = 2.0,
			border_width = 2,
			border_color_current = "rgba(94c9b2ee)",
			border_color_focus = "rgba(94c9b2ff)",
			border_color_hover = "rgba(ffffffaa)",
			window_icon_enable = true,
			show_workspace_names = 1,
			label_pos = "top_right",
			label_size = 32,
			label_bg_enable = true,
			label_bg_rounding = 6,
			label_scale_hover = 1.1,
			workspace_method = "first 1",
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "up",
	action = function()
		if hl.plugin.hyprexpo then
			hl.plugin.hyprexpo.expo("on")
		end
	end,
})

hl.gesture({
	fingers = 3,
	direction = "down",
	action = function()
		if hl.plugin.hyprexpo then
			hl.plugin.hyprexpo.expo("off")
		end
	end,
})

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("LANG", "en_US.UTF-8")
hl.env("LC_ALL", "en_US.UTF-8")
hl.env("AQ_DRM_DEVICES", "/dev/dri/card1:/dev/dri/card0")
hl.env("WLR_DRM_DEVICES", "/dev/dri/card1:/dev/dri/card0")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 10,

		border_size = 2,

		col = {
			active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},

		resize_on_border = false,
		allow_tearing = false,

		layout = "hy3",
	},

	decoration = {
		rounding = 10,
		rounding_power = 2,

		active_opacity = 1.0,
		inactive_opacity = 1.0,

		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = "rgba(1a1a1aee)",
		},

		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
		},
	},

	animations = {
		enabled = true,
	},
})

-- Animation curves
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

-- Animations (workspaces use "slide" so 1:1 touchpad swipes track horizontally)
hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

-- Layout settings
hl.config({
	dwindle = {
		preserve_split = true,
	},
	master = {
		new_status = "master",
	},
})

----------------
----  MISC  ----
----------------

hl.config({
	misc = {
		force_default_wallpaper = -1,
		disable_hyprland_logo = true,
	},
	cursor = {
		no_hardware_cursors = true,
		zoom_disable_aa = true,
	},
})

---------------
---- INPUT ----
---------------

hl.config({
	input = {
		kb_layout = "tr",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",

		repeat_delay = 250,
		repeat_rate = 75,

		follow_mouse = 1,
		accel_profile = "adaptive",
		sensitivity = 0.0,

		touchpad = {
			natural_scroll = true,
			scroll_factor = 0.4, -- Smoother, fine-grained two-finger scroll
			clickfinger_behavior = true, -- 1/2/3-finger press = Left/Right/Middle click anywhere
			tap_to_click = true,
			tap_and_drag = true,
			drag_lock = false, -- Release drag immediately when finger lifts (macOS feel)
			disable_while_typing = true, -- Prevent palm/thumb jumps while typing
			-- drag_3fg          = 1,     -- Uncomment for macOS 3-finger drag (change workspace swipe to 4 fingers if enabled)
		},
	},
})

-- 1:1 Touchpad Gestures
hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

hl.gesture({
	fingers = 2,
	direction = "pinch",
	mods="SUPER",
	action = "cursor_zoom",
	mode = "live",
})

hl.gesture({
	fingers = 4,
	direction = "vertical",
	action = "special",
	workspace_name = "magic",
	disable_inhibit = true,
})

hl.gesture({
	fingers = 3,
	direction = "up",
	mods = "SUPER",
	scale = 1.5,
	action = "fullscreen",
})

hl.gesture({
	fingers = 3,
	direction = "down",
	mods = "SUPER",
	action = "float",
})

-- Per-device touchpad config (HP Victus 16 Synaptics clickpad)
hl.device({
	name = "syna32cc:00-06cb:ce7d-touchpad",
	accel_profile = "adaptive", -- macOS-like velocity curve (slow = precise, fast = flick)
	sensitivity = 0.25, -- Previously 0.6; adjust between 0.35 and 0.6 to taste
	natural_scroll = true,
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

-- Core application & window binds
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.workspace.move({ monitor = "r" }))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.workspace.move({ monitor = "l" }))
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + C", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("rofi -show drun"))
hl.bind(mainMod .. " + V", hl.plugin.hy3.make_group("opposite"))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("killall waybar && hyprctl reload"))
hl.bind(mainMod .. " + CTRL + E", hl.dsp.exit())

-- Move focus with mainMod + Vim keys (inter-monitor support)
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Move active window with mainMod + SHIFT + Vim keys (inter-monitor script)
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/hypr-move.sh l"))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/hypr-move.sh r"))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/hypr-move.sh u"))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/hypr-move.sh d"))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Workspaces 1 to 10
for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.plugin.hy3.move_to_workspace(i))
end

-- Workspaces 11 to 14
-- local extra_workspaces = {
-- 	{ key = "Insert", ws = 11 },
-- 	{ key = "Home", ws = 12 },
-- 	{ key = "Delete", ws = 13 },
-- 	{ key = "End", ws = 14 },
-- }

local extra_workspaces = {
	{ key = "Delete", ws = 11 },
	{ key = "XF86Launch2", ws = 12 },
	{ key = "XF86Calculator", ws = 13 },
	{ key = "Insert", ws = 14 },
}

for _, entry in ipairs(extra_workspaces) do
	hl.bind(mainMod .. " + " .. entry.key, hl.dsp.focus({ workspace = entry.ws }))
	hl.bind(mainMod .. " + SHIFT + " .. entry.key, hl.plugin.hy3.move_to_workspace(entry.ws))
end

-- Hy3 group focus and tiling controls
hl.bind(mainMod .. " + A", hl.plugin.hy3.change_focus("raise"))
hl.bind(mainMod .. " + W", hl.plugin.hy3.make_group("tab"))
hl.bind(mainMod .. " + S", hl.plugin.hy3.make_group("tab"))
hl.bind(mainMod .. " + E", hl.plugin.hy3.change_group("toggletab"))

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + Tab", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + Tab", hl.plugin.hy3.move_to_workspace("special:magic"))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Playerctl media keys
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Screenshot keybinding: Print key to capture a selected area and edit in Swappy GUI
hl.bind("Print", hl.dsp.exec_cmd([[bash -c 'grim -g "$(slurp)" - | swappy -f -']]))

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },
	move = "20 monitor_h-120",
	float = true,
})

hl.window_rule({
	name = "gridcraft-scroll",
	match = { class = "^(ai\\.storyteller\\.)?gridcraft(\\.nightly)?$" },
	scroll_touchpad = 2.0,
	scroll_mouse = 2.0,
})

hl.window_rule({
	name = "pdfcraft-scroll",
	match = { class = "^(ai\\.storyteller\\.)?pdfcraft(\\.nightly)?$" },
	scroll_touchpad = 5.0,
	scroll_mouse = 2.0,
})

hl.layer_rule({
	name = "rofi-launcher",
	match = { namespace = "rofi" },
	animation = "popin 85%",
	blur = true,
	ignore_alpha = 0.5,
})
