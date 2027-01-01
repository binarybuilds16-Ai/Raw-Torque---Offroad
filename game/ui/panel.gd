extends Control
const Atlas = preload("res://ui/trail_map.gd")
const INK: = Color("101c23")
const PALE: = Color("f5f2e9")
const GOLD: = Color("ffaa00")
const MUTED: = Color("9eafa9")
const BG: = Color("101c23e8")
var app
var car
var camera
var zones: = {}
var fingers: = {}
var points: = {}
var steering: = 0
var offset: = 0.0
var debug: = false
var info := StyleBoxFlat.new()
var margin: = 22.0
var wheel_turn: = 0.0
var accel: = 0.0

func _ready():
	info.bg_color = BG
	info.set_corner_radius_all(6)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS

func label(pos: Vector2, msg: String, px: = 22, tint: = PALE, width: = -1.0):
	draw_string(ThemeDB.fallback_font, pos, msg, HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT, width, px, tint)

func button(id: String, msg: String, rect: Rect2, active: = false):
	zones[id] = rect
	var lit: = active or id in fingers.values()
	if app.menu == "":
		var center: = rect.get_center()
		var fg: = INK if lit else PALE
		var bg: = GOLD if lit else Color("10191dd6")
		if not lit: bg.a = app.controls.data.button_opacity
		if id in ["left", "right", "reverse", "park", "pause", "camera", "reset"]:
			var radius: = minf(rect.size.y, rect.size.x) * 0.43
			draw_circle(center, radius, bg, true, -1, true)
			draw_arc(center, radius - 3, 0, TAU, 48, Color("dddcd880"), 1.4, true)
			match id:
				"left", "right":
					var dx: = 9 if id == "left" else -9
					draw_polyline(PackedVector2Array([center + Vector2(dx, -16), center - Vector2(dx, 0), center + Vector2(dx, 16)]), fg, 5, true)
				"camera":
					draw_rect(Rect2(center - Vector2(14, 10), Vector2(28, 20)), fg, false, 2)
					draw_circle(center, 6, fg, false, 2, true)
					draw_rect(Rect2(center - Vector2(7, 14), Vector2(14, 4)), fg)
				"pause":
					for k in [-1, 1]: draw_rect(Rect2(center + Vector2(k * 5 - 2, -9), Vector2(4, 18)), fg)
				"reset":
					draw_arc(center, 11, -1.1, 3.4, 31, fg, 2.5, true)
					draw_colored_polygon(PackedVector2Array([center + Vector2(-11, -9), center + Vector2(-17, 1), center + Vector2(-5, 1)]), fg)
				_: label(center + Vector2(-35, 6), msg, 16, fg, 70)
		elif id in ["gas", "brake"]:
			var shape: = rect.grow_individual(-12, -8, -12, -6)
			var style: = StyleBoxFlat.new()
			style.set_corner_radius_all(14)
			style.bg_color = bg
			style.border_color = Color("e7eeef9f")
			style.set_border_width_all(2)
			draw_style_box(style, shape)
			for i in (8 if id == "gas" else 5):
				var start: = shape.position + Vector2(14, 20 + i * 13)
				draw_line(start, start + Vector2(shape.size.x - 28, 0), Color("556064") if lit else Color("b9c1c3"), 3, true)
			label(Vector2(rect.position.x, shape.end.y - 16), msg, 15, fg, rect.size.x)
		else:
			var style: = StyleBoxFlat.new()
			style.set_corner_radius_all(6)
			style.bg_color = bg
			draw_style_box(style, rect.grow(-2))
			if lit:
				draw_rect(Rect2(rect.position.x + 5, center.y - 9, 4, 18), INK)
			else:
				draw_circle(center + Vector2(-rect.size.x * .36, 0), 3, GOLD, false, 1.5)
			label(rect.position + Vector2(5, rect.size.y * 0.5 + 6), msg, 15, fg, rect.size.x)
		return
	draw_rect(rect, GOLD if lit else BG)
	draw_rect(Rect2(rect.position, Vector2(4, rect.size.y)), GOLD if not lit else INK)
	label(rect.position + Vector2(0, rect.size.y * 0.5 + 7), msg, 21, INK if lit else PALE, rect.size.x)

func _draw():
	zones.clear()
	if not is_instance_valid(car): return
	var safe: = DisplayServer.get_display_safe_area()
	if OS.get_name() == "Android" and safe.size.x > 0:
		margin = maxf(22, maxf(safe.position.x, DisplayServer.window_get_size().x - safe.end.x) * size.x / DisplayServer.window_get_size().x + 8)
	var x: = margin
	var bottom: = size.y - 22 - offset
	var right: = size.x - margin
	if app.menu != "":
		app.draw_menu(self)
		return
	var center: = Vector2(x + 54, 72)
	draw_circle(center, 54, BG, true, -1, true)
	draw_arc(center, 48, 2.35, 7.08, 50, Color("74878a"), 4, true)
	draw_arc(center, 48, 2.35, 2.35 + 4.73 * clampf(car.rpm / 5600., 0., 1.), 35, GOLD, 4, true)
	label(center + Vector2(-44, 5), "%02d" % roundi(car.linear_velocity.length() * (2.23694 if app.career.save.data.speedometer else 3.6)), 36, PALE, 88)
	label(center + Vector2(-44, 26), "MPH" if app.career.save.data.speedometer else "KM/H", 12, MUTED, 88)
	draw_style_box(info, Rect2(x + 114, 33, 154, 77))
	label(Vector2(x + 125, 63), "R" if car.reverse else "D%d" % car.gear, 23, GOLD)
	label(Vector2(x + 177, 61), "%d L" % roundi(car.fuel), 16)
	var pitch_deg := roundi(rad_to_deg(car.rotation.x))
	var roll_deg := roundi(rad_to_deg(car.rotation.z))
	label(Vector2(x + 125, 94), "%d%% HULL  %d°/%d°" % [100 - car.damage, pitch_deg, roll_deg], 12, MUTED)
	draw_rect(Rect2(x + 176, 68, 79 * car.fuel / maxf(1.0, float(car.spec.fuel_capacity) if "fuel_capacity" in car.spec else 65.0), 4), GOLD)
	var critical: bool = car.fuel < 5 or car.damage >= 75.
	var status := "%d RPM   /   %d%% ENGINE" % [roundi(car.rpm), 100 - roundi(car.components.engine)]
	if critical: status = "LOW FUEL" if car.fuel < 5 else "HULL CRITICAL"
	draw_style_box(info, Rect2(x + 114, 110, 188, 25))
	label(Vector2(x + 121, 128), status, 13, Color("ff8881") if critical else PALE)
	for item in [["awd", ("6WD" if car.awd else "4WD") if car.wheel_count==6 else ("4WD" if car.awd else "2WD"), car.awd], ["low", "LOW", car.low], ["lock", "LOCK", car.locked], ["rope", "WINCH", car.anchor.is_finite()], ["descent", "HDC", car.descent]]:
		button(item[0], item[1], Rect2(x, 138, 84, 52), item[2])
		x += 85
	button("hood", "HOOD", Rect2(right - 388, 22, 86, 52), camera.hood)
	button("lights", ["AUTO", "LAMP", "OFF"][app.career.save.data.lights], Rect2(right - 298, 22, 86, 52), app.lamps.visible)
	button("camera", "VIEW", Rect2(right - 204, 16, 64, 64), camera.inspection or camera.cockpit)
	button("reset", "RESET", Rect2(right - 136, 16, 64, 64))
	button("pause", "II", Rect2(right - 68, 16, 64, 64))
	var config: Dictionary = app.controls.data
	var scale_factor: float = config.button_scale
	var pedal_x: float = margin - config.pedal_offset_x if config.left_handed else right - 314*scale_factor + config.pedal_offset_x
	var pedal := Vector2(pedal_x,bottom+config.pedal_offset_y)
	for item in [["reverse","REV",0,-86,92,86,car.reverse],["park","PARK",0,-181,92,85,car.park],
			["brake","BRAKE",102,-134,100,134,false],["gas","GAS",212,-181,102,181,false]]:
		button(item[0],item[1],Rect2(pedal+Vector2(item[2],item[3])*scale_factor,Vector2(item[4],item[5])*scale_factor),item[6])
	var steer_x: float = right - 258*scale_factor if config.left_handed else margin
	if steering == 0:
		for i in 2:
			button("left" if i==0 else "right","‹" if i==0 else "›",
				Rect2(Vector2(steer_x,bottom)+Vector2(135*i,-115)*scale_factor,Vector2(123,115)*scale_factor))
	elif steering == 1:
		var radius: float = config.wheel_size/2.
		var c := Vector2(right-radius if config.left_handed else margin+radius,bottom-radius)
		zones.wheel = Rect2(c-Vector2.ONE*radius,Vector2.ONE*radius*2)
		draw_circle(c,radius-3,Color(BG,config.button_opacity))
		draw_arc(c,radius*.84,0,TAU,48,PALE,8,true)
		draw_line(c,c+Vector2.UP.rotated(wheel_turn*2)*radius*.83,GOLD,13)
	else:
		label(Vector2(steer_x,bottom-36),"TILT   %+.1f" % car.turn,24)
	app.draw_hud(self)
	if debug:
		var w_count: int = int(car.wheel_count) if "wheel_count" in car else 4
		var wheel_names := ["FL", "FR", "ML", "MR", "RL", "RR"] if w_count == 6 else ["FL", "FR", "RL", "RR"]
		draw_rect(Rect2(margin, 194, 488, 65 + w_count * 36), INK)
		label(Vector2(margin + 12, 225), "%d FPS  %.1f m/s  %d RPM  G%d  %d μs  %d°/%d°" % [Engine.get_frames_per_second(), car.linear_velocity.length(), car.rpm, car.gear, car.solver_us, pitch_deg, roll_deg])
		for i in w_count:
			label(Vector2(margin + 12, 263 + i * 36), "%s   slip %+.2f   %+.0f mm   %d N" % [wheel_names[i], car.slip[i], car.travel[i] * 1000, car.loads[i]], 19)

func release_all():
	points.clear()
	fingers.clear()
	wheel_turn = 0
	accel = 0
	if car:
		car.throttle = 0
		car.brake = 0
		car.turn = 0

func press(id: int, pos: Vector2):
	if app.menu == "account":
		for field in [app.account.password, app.account.email]:
			if field.visible and field.get_global_rect().has_point(pos):
				field.grab_focus()
				return
	var owner: = "view" if app.menu.is_empty() else ("spin" if app.menu in ["garage", "home"] else "ignore")
	for zone in zones:
		if zones[zone].has_point(pos):
			owner = zone
			break
	points[id] = pos
	fingers[id] = owner
	if app.menu == "map" and (owner == "atlas" or owner.begins_with("pin_")):
		Atlas.choose(app, self, owner, pos)
	elif owner == "wheel": drag(id, pos)
	elif owner not in ["left", "right", "gas", "brake", "view", "ignore", "spin"]: app.action(owner)

func drag(id: int, pos: Vector2):
	if not points.has(id): return
	var last: Vector2 = points[id]
	points[id] = pos
	if fingers[id] == "wheel" and zones.has("wheel"):
		var center: Vector2 = zones.wheel.get_center()
		if last.distance_to(center) > 24 and pos.distance_to(center) > 24:
			wheel_turn = clampf(wheel_turn + (last - center).angle_to(pos - center) / 2.0, -1.0, 1.0)
		else:
			wheel_turn = clampf((pos.x - center.x) / 85, -1.0, 1.0)
	if fingers[id] == "spin":
		if app.menu == "home":
			app.gallery.home_angle -= (pos.x - last.x) * .008
			return
		for other in fingers:
			if other != id and fingers[other] == "spin":
				var ratio := maxf(last.distance_to(points[other]), 8.) / maxf(pos.distance_to(points[other]), 8.)
				app.gallery.magnification = clampf(app.gallery.magnification * ratio, .63, 1.28)
				return
		app.gallery.angle -= (pos.x - last.x) * 0.008
		app.gallery.elevation = clampf(app.gallery.elevation + (pos.y - last.y) * 0.014, 0.16, 4.7)
	if fingers[id] != "view": return
	for other in fingers:
		if other != id and fingers[other] == "view":
			camera.zoom(maxf(last.distance_to(points[other]), 8) / maxf(pos.distance_to(points[other]), 8))
			return
	camera.orbit(pos - last)

func release(id: int):
	if fingers.get(id) == "wheel": wheel_turn = 0
	fingers.erase(id)
	points.erase(id)

func _input(e):
	if e is InputEventScreenTouch:
		if e.pressed and not e.canceled: press(e.index, e.position)
		else: release(e.index)
	elif e is InputEventScreenDrag: drag(e.index, e.position)
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: press(-1, e.position)
			else: release(-1)
		elif e.pressed and app.menu == "garage" and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			app.gallery.magnification = clampf(app.gallery.magnification * (.9 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1), .63, 1.28)
		elif e.pressed and app.menu == "": camera.zoom(0.88 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.14)
	elif e is InputEventMouseMotion: drag(-1, e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE: app.navigate_back()
		elif app.menu.is_empty():
			var keys: = {KEY_X: "descent", KEY_H: "hood", KEY_B: "lights", KEY_R: "reset", KEY_C: "camera", KEY_V: "reverse", KEY_F: "awd", KEY_L: "low", KEY_K: "lock", KEY_J: "rope", KEY_SPACE: "park", KEY_F3: "debug"}
			if e.keycode in keys: app.action(keys[e.keycode])

func _physics_process(dt):
	if not app.menu.is_empty(): return
	var held: = fingers.values()
	var direction: = float("right" in held or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float("left" in held or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	if steering == 1: direction += wheel_turn
	if steering == 2:
		var tilt: = Input.get_accelerometer().x
		if absf(tilt) > 0.36: direction += signf(tilt) * (absf(tilt) - 0.36) / 3.64
	car.turn = clampf(direction * [0.7,1.,1.35][app.career.save.data.sensitivity] * app.controls.data.steering_sensitivity, -1, 1)
	car.brake = float("brake" in held or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var gas: = "gas" in held or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
	if car.brake > 0 or car.park: gas = false
	accel = move_toward(accel, float(gas), dt * (1.2 if gas else 6.0))
	car.throttle = accel if car.brake == 0 else 0.0

func _process(dt):
	if app.gallery and app.menu in ["home", "garage"]:
		app.gallery.update_view(dt)
	if app.menu.is_empty() or app.menu == "account":
		queue_redraw()
