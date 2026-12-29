require("modules.env")
require("modules.windowrules")
require("modules.autostart")
require("modules.binds")
require("modules.input")
require("modules.layers")
require("modules.looks")

require("modules.misc")
require("modules.monitor")

-- theme borders; ignored if no theme has been applied yet
pcall(dofile, os.getenv("HOME") .. "/.cache/theme/hyprland.lua")
