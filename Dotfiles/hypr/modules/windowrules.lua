-- impala, bluetui and wiremix opened from the Quickshell bar
hl.window_rule({
	name = "bar-tuis",
	match = { class = "^(tui-float)$" },
	float = true,
	center = true,
	size = { 760, 520 },
})

-- file pickers
hl.window_rule({
	name = "file-dialogs",
	match = { class = "^(xdg-desktop-portal-gtk)$" },
	float = true,
	center = true,
	size = { 800, 560 },
})

-- picture-in-picture: small, bottom right, on every workspace
hl.window_rule({
	name = "pip",
	match = { title = "^(Picture-in-Picture)$" },
	float = true,
	pin = true,
	size = { 384, 216 },
	move = { "monitor_w - 396", "monitor_h - 228" },
})

-- apps may not maximize themselves
hl.window_rule({ name = "no-maximize", match = { class = ".*" }, suppress_event = "maximize" })

-- keep the screen awake during fullscreen video
hl.window_rule({ name = "awake", match = { class = ".*" }, idle_inhibit = "fullscreen" })

-- Quickshell panels are layer surfaces: no compositor animation (saves GPU)
hl.layer_rule({ name = "quickshell", match = { namespace = "^(quickshell)$" }, no_anim = true })
