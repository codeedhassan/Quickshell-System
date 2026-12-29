-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
	hl.exec_cmd("udiskie")
	hl.exec_cmd("qs")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("hyprctl setcursor capitaine-cursors 24")
	hl.exec_cmd("hypridle")
end)
