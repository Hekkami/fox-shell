require("modules.autostart")
require("modules.env")
require("modules.input")
require("modules.keybinds")
require("modules.misc")
require("modules.monitors")
require("modules.permissions")
require("modules.ui")
require("modules.workspaces")

local localConfig = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr/local.lua"
local localFile = io.open(localConfig, "r")
if localFile then
	localFile:close()
	dofile(localConfig)
end
