-- Shared keyboard and mouse bindings.

local settings = dofile(os.getenv("XDG_CONFIG_HOME") .. "/hypr/settings.lua")
local main_mod = settings.main_mod

hl.bind(main_mod .. " + Return", hl.dsp.exec_cmd(settings.programs.terminal))
hl.bind(main_mod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(main_mod .. " + SHIFT + E", hl.dsp.exit())
hl.bind(main_mod .. " + SHIFT + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(main_mod .. " + SHIFT + F", hl.dsp.exec_cmd("hyprctl dispatch togglefullscreen"))
hl.bind(main_mod .. " + D", hl.dsp.exec_cmd(settings.programs.menu))
hl.bind(main_mod .. " + P", hl.dsp.window.pseudo())

hl.bind(main_mod .. " + CTRL + 4", hl.dsp.exec_cmd("$HOME/.local/bin/capture-screen --annotate"))
hl.bind(main_mod .. " + CTRL + SHIFT + 4", hl.dsp.exec_cmd("$HOME/.local/bin/capture-screen --clipboard"))
hl.bind(main_mod .. " + CTRL + SHIFT + L", hl.dsp.exec_cmd("swaylock -c 111111"))
hl.bind(main_mod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client -t -sw"))

hl.bind("ALT + Space", hl.dsp.exec_cmd("hex dictation toggle"))
hl.bind("ALT + Shift + Space", hl.dsp.exec_cmd("hex paste-last"))

hl.bind("CTRL + Space", hl.dsp.exec_cmd(settings.programs.launcher))

-- Focus windows
hl.bind(main_mod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(main_mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(main_mod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(main_mod .. " + down", hl.dsp.focus({ direction = "down" }))
hl.bind(main_mod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(main_mod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(main_mod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(main_mod .. " + j", hl.dsp.focus({ direction = "down" }))

-- Move windows
hl.bind(main_mod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hl.bind(main_mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(main_mod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(main_mod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))
hl.bind(main_mod .. " + SHIFT + h", hl.dsp.window.move({ direction = "left" }))
hl.bind(main_mod .. " + SHIFT + l", hl.dsp.window.move({ direction = "right" }))
hl.bind(main_mod .. " + SHIFT + k", hl.dsp.window.move({ direction = "up" }))
hl.bind(main_mod .. " + SHIFT + j", hl.dsp.window.move({ direction = "down" }))

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.bind(main_mod .. " + CTRL + left", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(main_mod .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(main_mod .. " + SHIFT + CTRL + left", hl.dsp.window.move({ workspace = "e-1" }))
hl.bind(main_mod .. " + SHIFT + CTRL + right", hl.dsp.window.move({ workspace = "e+1" }))
hl.bind(main_mod .. " + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind(main_mod .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind(main_mod .. " + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind(main_mod .. " + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
hl.bind(main_mod .. " + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind(main_mod .. " + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind(main_mod .. " + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind(main_mod .. " + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind(main_mod .. " + 5", hl.dsp.focus({ workspace = 5 }))
hl.bind(main_mod .. " + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
hl.bind(main_mod .. " + 6", hl.dsp.focus({ workspace = 6 }))
hl.bind(main_mod .. " + SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))
hl.bind(main_mod .. " + 7", hl.dsp.focus({ workspace = 7 }))
hl.bind(main_mod .. " + SHIFT + 7", hl.dsp.window.move({ workspace = 7 }))
hl.bind(main_mod .. " + 8", hl.dsp.focus({ workspace = 8 }))
hl.bind(main_mod .. " + SHIFT + 8", hl.dsp.window.move({ workspace = 8 }))
hl.bind(main_mod .. " + 9", hl.dsp.focus({ workspace = 9 }))
hl.bind(main_mod .. " + SHIFT + 9", hl.dsp.window.move({ workspace = 9 }))
hl.bind(main_mod .. " + 0", hl.dsp.focus({ workspace = 10 }))
hl.bind(main_mod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))

hl.bind(main_mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(main_mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(main_mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(main_mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

local repeating = { locked = true, repeating = true }

local function volume_cmd(command)
	return hl.dsp.exec_cmd("$HOME/.local/bin/volume-change " .. command)
end

local function brightness_cmd(change)
	return hl.dsp.exec_cmd(
		"brightnessctl -e4 -n2 set "
			.. change
			.. " && value=$(brightnessctl -e4 -n2 -m | cut -d, -f4 | tr -d '%')"
			.. " && notify-send -a 'Brightness'"
			.. " --expire-time=1000"
			.. " --hint=string:x-canonical-private-synchronous:brightness"
			.. ' --hint=int:value:"$value" "Brightness" "$value%"'
	)
end

hl.bind("XF86AudioRaiseVolume", volume_cmd("increase"), repeating)
hl.bind("XF86AudioLowerVolume", volume_cmd("decrease"), repeating)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), repeating)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), repeating)
hl.bind("XF86MonBrightnessUp", brightness_cmd("5%+"), repeating)
hl.bind("XF86MonBrightnessDown", brightness_cmd("5%-"), repeating)

local locked = { locked = true }
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), locked)
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), locked)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), locked)
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), locked)
