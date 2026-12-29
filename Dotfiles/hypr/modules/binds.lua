---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

local terminal = "kitty"
local fileManager = "nautilus"
local yazi = "kitty --class=fileManager -e yazi"
local menu = "qs ipc call launcher toggle"
local wallpaper = "qs ipc call wallpaper toggle"
local clipboard = "qs ipc call clipboard toggle"
local theme = "qs ipc call theme toggle"

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
--
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + Alt + space", hl.dsp.exec_cmd(theme))
--
hl.bind(mainMod .. " + W", hl.dsp.window.close())
hl.bind(mainMod .. " + Alt + W", hl.dsp.exec_cmd(wallpaper))
--
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + alt + F", hl.dsp.exec_cmd(yazi))
--
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
--
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(clipboard))

-- lock and screenshots (Print = select area, Shift+Print = full screen)
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind("Print", hl.dsp.exec_cmd([[sh -c 'a=$(slurp) && grim -g "$a" - | wl-copy']]))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd([[sh -c 'mkdir -p "$HOME/Pics/Screenshots" && grim "$HOME/Pics/Screenshots/$(date +%F_%H-%M-%S).png"']]))

-- volume, media and brightness keys
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), held)
