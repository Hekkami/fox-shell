---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal = "kitty"
local fileManager = "nemo"
local menu = "qs ipc call launcher toggle"
local browser = "if command -v zen-browser >/dev/null 2>&1; then zen-browser; else chromium; fi"

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier
local secondMod = "SUPER + SHIFT"
local thirdMod = "SUPER + SHIFT + CTRL"

-- Exec programs
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal), { description = "Open Terminal" })
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(fileManager), { description = "Open File Manager" })
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser), { description = "Open Browser" })
hl.bind("ALT + SPACE", hl.dsp.exec_cmd(menu), { description = "Open Launcher" })

-- System actions
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Close Window" })
hl.bind(secondMod .. " + Q", hl.dsp.exec_cmd("qs ipc call power toggle"), { description = "Power Menu" })
hl.bind(
	thirdMod .. " + Q",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"),
	{ description = "Log out" }
)
hl.bind(thirdMod .. " + L", hl.dsp.exec_cmd("qs ipc call lock lock"), { description = "Lock Screen" })

-- Windows managment
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating window" })
hl.bind(secondMod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "Maximize window" })

hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }), { description = "Focus Left" })
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }), { description = "Focus Right" })
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }), { description = "Focus Up" })
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }), { description = "Focus Down" })

hl.bind(secondMod .. " + h", hl.dsp.window.move({ direction = "left" }), { description = "Move Window Left" })
hl.bind(secondMod .. " + l", hl.dsp.window.move({ direction = "right" }), { description = "Move Window Right" })
hl.bind(secondMod .. " + k", hl.dsp.window.move({ direction = "up" }), { description = "Move Window Up" })
hl.bind(secondMod .. " + j", hl.dsp.window.move({ direction = "down" }), { description = "Move Window Down" })
-- hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
-- hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only

-- Workspaces
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	local go = i == 1 and { description = "Go to Workspace 1 to 10" } or {}
	local send = i == 1 and { description = "Move Window to Workspace 1 to 10" } or {}
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }), go)
	hl.bind(secondMod .. " + " .. key, hl.dsp.window.move({ workspace = i }), send)
end

hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"), { description = "Toggle Scratchpad" })
hl.bind(
	secondMod .. " + S",
	hl.dsp.window.move({ workspace = "special:magic" }),
	{ description = "Move Window to Scratchpad" }
)

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Next Workspace" })
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), { description = "Previous Workspace" })

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Drag Window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize Window" })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("$HOME/.local/bin/fox-osd volume up"),
	{ locked = true, repeating = true, description = "Volume Up" }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("$HOME/.local/bin/fox-osd volume down"),
	{ locked = true, repeating = true, description = "Volume Down" }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("$HOME/.local/bin/fox-osd volume mute"),
	{ locked = true, description = "Mute Volume" }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("$HOME/.local/bin/fox-osd mic mute"),
	{ locked = true, description = "Mute Microphone" }
)
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("$HOME/.local/bin/fox-osd brightness up"),
	{ locked = true, repeating = true, description = "Brightness Up" }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("$HOME/.local/bin/fox-osd brightness down"),
	{ locked = true, repeating = true, description = "Brightness Down" }
)

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true, description = "Next Track" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Play or Pause" })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Play or Pause" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "Previous Track" })

-- Screenshots
hl.bind(
	mainMod .. " + P",
	hl.dsp.exec_cmd("$HOME/.local/bin/fox-screenshot area"),
	{ description = "Screenshot of an Area" }
)
hl.bind(
	mainMod .. " + CTRL + P",
	hl.dsp.exec_cmd("$HOME/.local/bin/fox-screenshot file"),
	{ description = "Screenshot of an Area as a File" }
)
hl.bind(
	secondMod .. " + P",
	hl.dsp.exec_cmd("$HOME/.local/bin/fox-screenshot full"),
	{ description = "Screenshot of the Screen" }
)

-- Clipboard
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("qs ipc call clipboard toggle"), { description = "Clipboard History" })

-- Helper
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("qs ipc call keybinds toggle"), { description = "Keybinding guide" })
