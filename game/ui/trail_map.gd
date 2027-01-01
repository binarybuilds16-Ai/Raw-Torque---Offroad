extends RefCounted

const D = preload("res://ui/dashboard.gd")
const Ridge = preload("res://world/mossgate.gd")
const Ford = preload("res://world/ford_details.gd")
const CENTER := Vector2(0, -120)
const EXTENT := Vector2(800, 1040)
const MINT := Color("55edbf")
const BLUE := Color("67c8e8")

static func flat(pos: Vector3) -> Vector2:
	return Vector2(pos.x, pos.z)

# One small height sample per 10 metres. Reuse across menu visits.
static func relief() -> Texture2D:
	var img := Image.create(80, 104, false, Image.FORMAT_RGB8)
	for row in 104:
		for col in 80:
			var h := Ridge.height(col * 10 - 395, 665 - row * 10)
			var tint := Color("163438").lerp(Color("647365"), clampf(h / 150., 0., 1.))
			img.set_pixel(col, row, tint.darkened(.15) if fposmod(h, 12.) < 2. else tint)
	return ImageTexture.create_from_image(img)

static func arrow(ui, car, at: Vector2):
	var forward := flat(-car.global_basis.z).normalized()
	if forward.is_zero_approx(): forward = Vector2.UP
	ui.draw_circle(at, 12, D.INK)
	ui.draw_colored_polygon(PackedVector2Array([at + forward * 12, at + forward.rotated(2.48) * 10, at + forward.rotated(-2.48) * 10]), MINT)

static func roads(ui, center: Vector2, origin: Vector2, scale: float, radius: float):
	var reach := radius / scale
	for bypass in [true, false]:
		var segment := PackedVector2Array()
		for d in range(maxi(-240, floori(150 - origin.y - reach)), mini(791, ceili(150 - origin.y + reach)), 4):
			var delta := (Vector2(Ridge.road(d, bypass), 150 - d) - origin) * scale
			if delta.length() < radius:
				segment.append(center + delta)
			elif not segment.is_empty():
				if segment.size() > 1: ui.draw_polyline(segment, D.SOFT if bypass else D.WHITE, 3, true)
				segment.clear()
		if segment.size() > 1: ui.draw_polyline(segment, D.SOFT if bypass else D.WHITE, 3, true)

static func marker(bounds: Rect2, pos: Vector3) -> Vector2:
	return bounds.get_center() + (flat(pos) - CENTER) * bounds.size.y / EXTENT.y

static func tag(bounds: Rect2, at: Vector2, id: String) -> Rect2:
	var right := id in ["Bridge", "Spur", "Pines", "Fork", "Lookout", "Bowl", "Saddle"]
	var offset := bounds.size.x * .23
	return Rect2(bounds.get_center().x + (offset if right else -offset - 78), at.y - 9, 78, 18)

static func choose(app, ui, zone: String, pos: Vector2):
	var id := zone.trim_prefix("pin_")
	if zone == "atlas":
		id = ""
		var closest := 26.
		for key in app.world.locations:
			var at := marker(ui.zones.atlas, app.world.locations[key])
			if tag(ui.zones.atlas, at, key).has_point(pos):
				id = key
				break
			var dist := at.distance_to(pos)
			if dist < closest:
				closest = dist
				id = key
	if id in app.world.locations:
		app.waypoint = "" if app.waypoint == id else id
		ui.queue_redraw()

static func atlas(app, ui):
	var p = app.career.save.data
	var x: float = ui.margin + 20
	var height: float = ui.size.y - 158
	var list_width: float = minf(550., (ui.size.x - 2*x) * .49)
	var list_x: float = ui.size.x - x - list_width
	var scale := minf((list_x - x - 24) / EXTENT.x, height / EXTENT.y)
	var center := Vector2((x + list_x - 24) * .5, 86 + height * .5)
	var bounds := Rect2(center - EXTENT * scale * .5, EXTENT * scale)
	ui.draw_rect(Rect2(Vector2.ZERO, ui.size), D.INK)
	D.text(ui, x, 57, "MOSSGATE RIDGE", 40, D.WHITE, true)
	D.tile(ui, "back", Rect2(ui.size.x - x - 165, 17, 165, 54), "BACK")
	if app.lab:
		D.text(ui, x, 130, "Leave the physics lab to explore the ridge.", 24)
		return
	if app.atlas_relief == null: app.atlas_relief = relief()
	ui.zones.atlas = bounds
	ui.draw_texture_rect(app.atlas_relief, bounds, false)
	var water := PackedVector2Array()
	for east in range(-396, 397, 8):
		water.append(center + (Vector2(east, 56 + Ford.bend(east)) - CENTER) * scale)
	ui.draw_polyline(water, Color("4284a1"), scale * 14., true)
	roads(ui, center, CENTER, scale, 520 * scale)
	D.text(ui, bounds.end.x - 48, bounds.position.y + 28, "↑  N", 20)
	var target: String = app.career.target()
	var row := height / 8.0
	var col := (list_width - 10.) * .5
	var index := 0
	for id in app.world.locations:
		var pos: Vector3 = app.world.locations[id]
		var at := marker(bounds, pos)
		var known: bool = id == "Garage" or id in p.found
		var pinned: bool = id == app.waypoint
		var tint: Color = D.GOLD if pinned else (BLUE if target == id else D.WHITE)
		ui.draw_circle(at, 6, D.INK)
		ui.draw_circle(at, 4, tint, known, -1 if known else 1.5, true)
		if pinned or id == target: ui.draw_arc(at, 10, 0, TAU, 24, tint, 2, true)
		var rect := Rect2(list_x + floori(index / 8.) * (col + 10), 86 + (index % 8) * row, col, row - 6)
		ui.zones["pin_" + id] = rect
		ui.draw_rect(rect, D.GOLD if pinned else Color("20343b"))
		var fg: Color = D.INK if pinned else tint
		D.text(ui, rect.position.x + 12, rect.position.y + 25, id.to_upper(), 22, fg, true)
		var state: String = "OBJECTIVE" if target == id else ("VISITED" if known else "EXPLORE")
		if pinned: state = "PINNED"
		D.text(ui, rect.position.x + 12, rect.position.y + 46, "%s    /    %d m" % [state, app.car.position.distance_to(pos)], 16, fg)
		index += 1
		var box := tag(bounds, at, id)
		ui.draw_line(at, box.get_center(), Color(tint, .48), 1., true)
		ui.draw_rect(box, D.INK)
		ui.label(box.position + Vector2(0, 14), id, 13, tint, 78)
	var vehicle := marker(bounds, app.car.position)
	vehicle = vehicle.clamp(bounds.position + Vector2.ONE * 12, bounds.end - Vector2.ONE * 12)
	arrow(ui, app.car, vehicle)
	D.text(ui, x, ui.size.y - 33, "RECOVERY   /   %s" % p.pad.to_upper(), 19, MINT)
	D.text(ui, list_x, ui.size.y - 33, "Tap a destination to pin it. Tap again to clear." if app.waypoint == "" else "PIN   /   %s    •    Tap again to clear" % app.waypoint, 20, D.GOLD)

static func mini(app, ui, center: Vector2):
	var origin := flat(app.car.position)
	ui.zones.map = Rect2(center - Vector2.ONE * 68, Vector2.ONE * 136)
	ui.draw_circle(center, 68, D.INK)
	ui.draw_arc(center, 68, 0, TAU, 56, D.SOFT, 2, true)
	roads(ui, center, origin, 1.1, 66.)
	var target: String = app.career.target()
	for id in app.world.locations:
		var delta := (flat(app.world.locations[id]) - origin) * 1.1
		var pinned: bool = id == app.waypoint
		if delta.length() > 62 and id != target and not pinned: continue
		var at := center + delta.limit_length(60.)
		ui.draw_circle(at, 6 if target == id else 4, BLUE if target == id else D.WHITE)
		if pinned: ui.draw_arc(at, 7, 0, TAU, 20, D.GOLD, 3, true)
	arrow(ui, app.car, center)
	D.text(ui, center.x - 5, center.y - 47, "N", 16, D.GOLD, true)
	if app.waypoint in app.world.locations:
		var distance: float = app.car.position.distance_to(app.world.locations[app.waypoint])
		ui.draw_rect(Rect2(center.x - 80, center.y + 71, 160, 29), D.INK)
		ui.label(center + Vector2(-80, 92), "%s   %d m" % [app.waypoint, distance], 15, D.GOLD, 160)
