extends RefCounted
const Atlas = preload("res://ui/trail_map.gd")
const Dashboard = preload("res://ui/dashboard.gd")
const H = preload("res://ui/panel.gd")
const Jobs = preload("res://core/jobs.gd")
const TIERS = preload("res://graphics/quality_presets.gd").NAMES
const PAINT = ["Ember", "Spruce", "Glacier", "Sand", "Slate", "Pacific", "Mulberry"]
const TINT = ["dc5826", "32735c", "c8dadb", "c99d64", "536477", "1668be", "942764"]
const MODES = ["Buttons", "Wheel", "Tilt"]

static func menu(app, ui):
	if app.menu == "map":
		Atlas.atlas(app, ui)
		return
	if app.menu in ["missions","controls","fleet","parts"]:
		Dashboard.expansion(app,ui)
		return
	if app.menu == "account":
		app.account.draw_panel(ui)
		return
	if app.menu == "store":
		Dashboard.store(app, ui)
		return
	if app.menu == "settings":
		Dashboard.settings(app, ui)
		return
	if app.menu in ["home", "garage", "career"]:
		Dashboard.menu(app, ui)
		return
	var p = app.career.save.data
	var x: float = ui.margin + 24
	var y: float = ui.size.y * 0.5 - 324
	ui.draw_rect(Rect2(0, 0, x + 462, ui.size.y), Color("101c20f5"))
	ui.draw_rect(Rect2(x + 462, 0, 5, ui.size.y), H.GOLD)
	for j in 3:
		ui.draw_line(Vector2(x + 8 + j * 17, y + 32), Vector2(x + 18 + j * 17, y + 5), H.GOLD, 9)
	ui.label(Vector2(x + 72, y + 26), "B I N A R Y   B U I L D S", 17, H.MUTED)
	var title: String = app.menu.to_upper()
	Dashboard.text(ui, x, y + 96, title, 62, Dashboard.WHITE, true)
	var subtitle: = "M O S S G A T E    /    0 1"
	var items: Array = []
	match app.menu:
		"pause":
			subtitle = "M O S S G A T E    /    PAUSED"
			items = [["pause", "Resume"], ["missions", "Challenges"], ["garage", "Garage"], ["map", "Trail map"], ["settings", "Settings"], ["home", "Main menu"]]
			if app.lab: items = [["pause", "Resume lab"], ["settings", "Settings"], ["guide", "Driving guide"], ["region", "Mossgate Ridge"]]
		"classic":
			subtitle = "Start a new run from the garage"
			for id in Jobs.ROUTES:
				items.append(["job_" + id, Jobs.ROUTES[id].name + ("     /   DONE" if id in p.done else "")])
			items.append(["job_", "Abandon   /   Free roam"])
		"guide":
			subtitle = "Crawl slowly. Read the ground."
			var lines: = ["Hold GAS to move. Brake before REV.", "Stop to shift LOW for mud and climbs.", "LOCK couples the rear wheels.", "WINCH pulls toward a nearby post.", "Drag to orbit. Pinch to zoom.", "RESET returns to the last checkpoint.", "Stop 2 s to unload at the lookout.", "HDC slows descents when you lift off."]
			for i in lines.size(): ui.label(Vector2(x, y + 185 + 40 * i), lines[i], 20)
			items = [["region", "Mossgate Ridge" if app.lab else "Open physics lab"]]
		"results":
			subtitle = "CONTRACT COMPLETE"
			ui.label(Vector2(x, y + 230), app.career.result, 17, H.GOLD)
			items = [["pause", "Keep exploring"], ["missions", "Next challenge"]]
	ui.label(Vector2(x, y + 131), subtitle, 17, H.GOLD)
	if app.menu not in ["home", "pause", "results"]: items.append(["back_classic" if app.menu == "classic" else "back", "Back"])
	for i in items.size():
		var top: float = y + 150 + 56 * i
		if app.menu == "classic": top = y + 145 + 53 * i
		if app.menu == "guide": top = y + 488 + 61 * i
		if app.menu == "results": top = y + 300 + 65 * i
		Dashboard.tile(ui, items[i][0], Rect2(x, top, 421, 51), items[i][1].to_upper(), "", i == 0 and app.menu != "settings")
	if app.menu not in ["settings", "missions"]:
		ui.label(Vector2(x, y + 628), "%d COINS      /      %d XP      /      %d OF %d CLEARED" % [p.credits, p.xp, p.done.size(), Jobs.ROUTES.size()+app.Catalog.VERTICAL_SLICE_10.size()], 18, H.MUTED)
	if app.career.error or app.career.save.warning != "":
		ui.label(Vector2(x, y + 657), "Save failed" if app.career.error else app.career.save.warning, 18, H.GOLD)

static func drive(app, ui):
	if not app.lab:
		Atlas.mini(app, ui, Vector2(ui.size.x - ui.margin - 81, 159))
		var target: String = app.career.target()
		var msg: = "M O S S G A T E    •    FREE ROAM"
		if target != "":
			var distance: float = app.car.position.distance_to(app.world.locations[target])
			msg = "%s     /     %s    %d m" % [app.Catalog.route(app.career.save.data.job).name, target, distance]
			if app.career.save.data.job == "trial": msg += "   %.1f s" % (app.career.ticks / 60.0)
			if app.Catalog.unload(app.career.save.data.job,target) and distance < 8: msg = "Stop here for 2 seconds"
		var strip: = StyleBoxFlat.new()
		strip.bg_color = H.BG
		strip.set_corner_radius_all(6)
		var left: float = ui.margin + 281
		var width: float = minf(442., ui.size.x - ui.margin - 398 - left)
		var start: float = minf((ui.size.x - width) / 2, ui.size.x - ui.margin - 398 - width)
		ui.draw_style_box(strip, Rect2(start, 20, width, 38))
		var px := 16
		while px > 12 and Dashboard.TEXT.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width - 12:
			px -= 1
		ui.draw_string(Dashboard.TEXT, Vector2(start + 6, 45), msg, HORIZONTAL_ALIGNMENT_CENTER, width - 12, px, H.GOLD)
	if app.timer > 0:
		ui.draw_rect(Rect2(ui.size.x / 2 - 195, 194, 390, 46), H.INK)
		ui.label(Vector2(0, 225), app.message, 21, H.PALE, ui.size.x)
