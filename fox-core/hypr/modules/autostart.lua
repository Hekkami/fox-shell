-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function()
	hl.exec_cmd("awww-daemon")
	hl.exec_cmd(
		"sh -c 'sleep 1 && $HOME/.local/bin/fox-theme set -sw && $HOME/.local/bin/fox-wall set && exec quickshell'"
	)
	hl.exec_cmd("~/.config/hypr/scripts/start-hypridle.sh")
	hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
	hl.exec_cmd("udiskie")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
