extends Node3D
const Car = preload("res://physics/suv.gd")
const Lab = preload("res://world/lab.gd")
const Bodywork = preload("res://physics/bodywork.gd")
const Orbit = preload("res://orbit.gd")
const Hud = preload("res://ui/panel.gd")
signal built
var loading
var world
var car
var camera
var hud
var menu: = ""
var message: = ""
var timer: = 0.0
const Fleet = preload("res://physics/fleet.gd")
var gallery
var waypoint := ""
var atlas_relief: Texture2D
var origin_screen: = "home"
var sky_env: Environment
var rain: = preload("res://world/weather.gd").new()
const Economy = preload("res://core/economy.gd")
var account: = preload("res://ui/account.gd").new()
var store_note: = ""
var selection: = ""
var beams := preload("res://physics/headlights.gd").new()
var lamps: = SpotLight3D.new()
var river := preload("res://world/ford_reflection.gd").new()
var film := ColorRect.new()
var grading := ShaderMaterial.new()
var sun: = DirectionalLight3D.new()

func _ready():
	var environment: = WorldEnvironment.new()
	var env: = Environment.new()
	sky_env = env
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky: = PanoramaSkyMaterial.new()
	sky.panorama = preload("res://art/sky.hdr")
	sky.energy_multiplier = 1.15
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d9edff")
	env.ambient_light_energy = 0.33
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.06
	env.fog_sun_scatter = .18
	env.fog_enabled = true
	env.fog_sky_affect = 0.36
	env.fog_density = 0.0029
	env.fog_light_color = Color("acbfcb")
	environment.environment = env
	add_child(environment)
	sun.rotation_degrees = Vector3(-32, 118, 0)
	sun.light_color = Color("ffe3bf")
	sun.light_energy = 0.91
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 65
	add_child(sun)
	world = Lab.new() if switch_lab or "--lab" in OS.get_cmdline_user_args() else preload("res://world/mossgate.gd").new()
	if loading and not world is Lab: world.loader = loading
	add_child(world)
	if loading and not world is Lab: await world.generated
	if loading: loading.stage = "SETTING UP GARAGE"
	car = Car.new()
	car.position = world.spawn
	body = Bodywork.new()
	add_child(car)
	car.add_child(body)
	camera = Orbit.new()
	camera.car = car
	add_child(camera)
	add_child(river)
	if not world is Lab: river.bind(world.waves)
	grading.shader = preload("res://world/film.gdshader")
	film.material = grading
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(film)
	film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud = Hud.new()
	hud.app = self
	hud.car = car
	hud.camera = camera
	add_child(hud)
	account.app = self
	hud.add_child(account)
	gallery = preload("res://ui/showroom.gd").new()
	add_child(gallery)
	add_child(rain)
	car.add_child(lamps)
	car.add_child(beams)
	lamps.position = Vector3(0, 0.39, -2.26)
	lamps.spot_range = 36
	lamps.spot_angle = 35
	lamps.light_color = Color("fff0cb")
	lamps.light_energy = 12
	camera.make_current()
	setup()
	loading = null
	built.emit()

func notify(msg):
	message = msg
	timer = 2.0

func navigate_back():
	# Continue is an explicit choice, never a side effect of Back on Home.
	if menu == "home":
		if OS.has_feature("android"): get_tree().quit()
		return
	action("pause")

func action(id):
	if hud and not menu.is_empty(): hud.queue_redraw()
	if feedback: feedback.cue(1.0, -12, true)
	match id:
		"descent":
			car.descent = not car.descent
			notify("Descent assist  /  Lift off gas" if car.descent else "Descent assist off")
		"park": car.park = not car.park
		"reverse", "low":
			if car.linear_velocity.length() > 1.6: notify("Stop before shifting")
			elif id == "reverse": car.reverse = not car.reverse
			else:
				car.low = not car.low
				car.gear = 1
		"awd": car.awd = not car.awd
		"lock": car.locked = not car.locked
		"reset":
			if Catalog.route(career.save.data.job).get("allow_recovery", true):
				recover()
			else: notify("Recovery disabled • restart in Challenges")
		"hood":
			camera.cockpit = false
			camera.hood = not camera.hood
			body.visible = true
			camera.inspection = false
			camera.snap()
		"camera":
			notify(camera.cycle_mode().capitalize() + " view")
			camera.delay = 0.
			body.visible = not camera.cockpit
		"debug": hud.debug = OS.is_debug_build() and not hud.debug
		"rope":
			if car.anchor.is_finite(): car.anchor = Vector3.INF
			else:
				var distance: = 30.0
				for p in world.anchors:
					var gap: float = car.global_position.distance_to(p)
					if gap > 3 and gap < distance:
						distance = gap
						car.anchor = p
				if not car.anchor.is_finite(): notify("No anchor within 30 m")
		"account":
			if account.enabled(): show_screen("account")
		"signup", "login", "checkout", "logout": account.send(id)
		"store":
			store_note = ""
			selection = ""
			show_screen("store")
		"confirm":
			store_note = Economy.trade(career, selection)
			selection = ""
		"home": show_screen("home")
		"pause":
			if menu in ["fleet","parts"]: show_screen("garage")
			elif menu == "controls": show_screen("settings")
			elif menu == "classic": show_screen("missions")
			elif menu in ["settings", "guide", "map", "missions", "garage", "career", "store", "account"]: action("back")
			else: show_screen("pause" if menu == "" else "")
		"vehicle_prev", "vehicle_next":
			var direction := 1 if id == "vehicle_next" else -1
			var index := posmod(car.model + direction, Fleet.SPECS.size())
			if index == 3 and "kestrel" not in career.save.data.owned:
				index = posmod(index + direction, Fleet.SPECS.size())
			select_vehicle(index)
		"upgrade_1", "upgrade_2": action("parts")
		"fleet", "parts", "controls", "classic":
			store_note = ""
			show_screen(id)
		"back_parts": show_screen("garage")
		"back_controls": show_screen("settings")
		"back_classic": show_screen("missions")
		"studio": gallery.bay.apply((gallery.bay.lighting+1)%3)
		"rotate": gallery.angle += PI / 3
		"drive": show_screen("")
		"back": show_screen(origin_screen)
		"garage", "settings", "guide", "map", "missions", "career": show_screen(id)
		"region":
			switch_lab = not lab
			get_tree().paused = false
			get_tree().reload_current_scene()
		"wash":
			body.apply_soil(0.0)
			gallery.sync()
		"service":
			if not career.start(""): return
			body.apply_soil(0.0)
			car.repair_all()
			begin_drive()
		_:
			if id.begins_with("rig_"):
				select_vehicle(id.trim_prefix("rig_").to_int())
			elif id.begins_with("control_"):
				var key: String = id.trim_prefix("control_")
				var options: Array = Controls.CHOICES[key]
				var p = career.save.data.duplicate(true)
				p.controls[key] = options[(options.find(p.controls[key])+1)%options.size()]
				if career.commit(p): apply_options()
			elif id.begins_with("fit:"):
				var args = id.split(":")
				store_note = Parts.equip(career,args[1],args[2])
				apply_options()
			elif id.begins_with("buy_"):
				selection = id.trim_prefix("buy_")
				store_note = "Confirm purchase below"
			elif id.begins_with("claim_"):
				selection = ""
				store_note = Economy.trade(career, id.trim_prefix("claim_"))
			elif id.begins_with("job_"):
				if career.start(id.trim_prefix("job_")): begin_drive()
			elif id in ["reduced_motion", "blur", "weather", "fps", "scale", "follow", "shadows", "speedometer", "lights", "light", "paint", "tyres", "tune", "rack", "graphics", "steering", "sensitivity", "layout", "audio", "vibrate"]:
				var p = career.save.data.duplicate(true)
				var limits: = {"weather": 3, "fps": 3, "scale": 4, "follow": 3, "lights": 3, "light": 3, "graphics": 7, "paint": 5, "steering": 3, "sensitivity": 3, "layout": 3}
				if id == "paint":
					p.paint = (p.paint + 1) % 7
					while not Economy.paint_ok(p, p.paint): p.paint = (p.paint + 1) % 7
				elif id in limits: p[id] = (p[id] + 1) % limits[id]
				else: p[id] = not p[id]
				if id == "reduced_motion" and p.reduced_motion: p.blur = false
				if id == "blur" and p.blur: p.reduced_motion = false
				if career.commit(p):
					if id in ["tyres", "tune", "rack"]: career.record_ok = false
					if id == "lights":
						set_light(p.light)
						return
					if id in ["fps", "graphics", "scale"]:
						adaptive.reset()
						adaptive.cooldown = 0.
						if id == "graphics" and p.graphics == 0: tier = 3
					apply_options()

const Screens = preload("res://ui/screens.gd")
var career = preload("res://core/career.gd").new()
var body
var feedback
var lab: = false
static var switch_lab: = false
var tier: = 3
var adaptive := preload("res://core/adaptive.gd").new()
var target_fps := 60
var goal
var previous_speed: = 0.0

func setup():
	feedback = preload("res://world/feedback.gd").new()
	add_child(feedback)
	lab = world is Lab
	if not career.Jobs.valid():
		push_error("Invalid route catalogue")
		return
	career.save.restore()
	if OS.has_feature("mobile") and OS.get_processor_count() <= 4: tier = 2
	apply_options()
	if not lab:
		goal = Label3D.new()
		goal.modulate = Hud.GOLD
		goal.outline_size = 15
		goal.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		goal.pixel_size = 0.023
		add_child(goal)
		if career.save.data.pad != "Garage": recover()
		show_screen("home")
	else:
		hud.debug = OS.is_debug_build()
		get_tree().paused = false

const Controls = preload("res://controls/control_config.gd")
const Parts = preload("res://garage/customization.gd")
const Catalog = preload("res://missions/challenge_catalog.gd")
const Presets = preload("res://graphics/quality_presets.gd")
var controls := Controls.new()

func select_vehicle(index: int):
	var p = career.save.data.duplicate(true)
	if index < 0 or index >= Fleet.SPECS.size(): return
	if index == 3 and "kestrel" not in p.owned:
		action("store")
		return
	if index != p.vehicle:
		if not Catalog.route(p.job).get("allow_recovery",true):
			store_note = "Finish or abandon this expedition before switching."
			show_screen("fleet")
			return
		Fleet.switch(p,index)
		if not career.commit(p): return
		apply_options()
		recover()
	show_screen("garage")

func apply_options():
	var p = career.save.data
	if car.model != p.vehicle:
		body.free()
		car.configure(p.vehicle)
		body = Bodywork.new()
		car.add_child(body)
	# Copy the base specification so upgrades cannot mutate the shared fleet.
	car.spec = Fleet.SPECS[p.vehicle].duplicate()
	car.paint = Color(Screens.TINT[p.paint])
	var fitted: Dictionary = p.parts.get(str(p.vehicle),{}).get("fitted",{})
	var cargo := Catalog.cargo(p.job) and not lab
	body.finish(car.paint, fitted.get("wheels","") == "tyre_mt" if fitted.has("wheels") else p.tyres, p.light)
	body.rack.visible = p.rack or (cargo and car.model == 0)
	body.cargo.visible = cargo
	car.center_of_mass = Vector3(0, -0.04, 0.04) if cargo else Vector3(0, -0.15, 0)
	Parts.apply_vehicle(car,p,cargo)
	lamps.spot_range = 36. + Parts.part("lighting",fitted.get("lighting","")).get("beam_range_bonus",0.)
	controls.apply(p.controls)
	hud.steering = p.steering
	hud.offset = p.layout * 42
	camera.stable = p.reduced_motion
	camera.follow_rate = [1.9, 3.4, 6.2][p.follow]
	camera.sensitivity = [0.7, 1.0, 1.35][p.sensitivity] * controls.data.camera_sensitivity
	AudioServer.set_bus_mute(0, not p.audio)
	quality(p.graphics - 1 if p.graphics else tier)
	set_light(p.light)
	if gallery.visible: gallery.sync()

func set_light(index: int):
	sun.rotation_degrees = [Vector3(-32, 118, 0), Vector3(-13, -48, 0), Vector3(-43, 68, 0)][index]
	sun.light_color = Color(["ffe3bf", "ffa568", "97b3e9"][index])
	sun.light_energy = [0.91, 1.18, 0.39][index]
	sky_env.sky.sky_material.energy_multiplier = [1.15, 0.68, 0.11][index]
	sky_env.fog_light_color = Color(["acbfcb", "d7946d", "253e5b"][index])
	sky_env.ambient_light_energy = [0.33, 0.29, 0.16][index]
	sky_env.fog_density = [0.0029, 0.0045, 0.006][index]
	var p = career.save.data
	lamps.visible = (index != 0 or p.weather != 0) if p.lights == 0 else p.lights == 1
	lamps.position.z = - Fleet.LENGTHS[car.model] * 0.5 - 0.18
	body.set_lamps(lamps.visible)
	beams.configure(car.model,lamps.visible,p.weather,tier)
	if p.weather != 0:
		sun.light_energy *= 0.54 if p.weather == 1 else 0.69
		sky_env.sky.sky_material.energy_multiplier *= 0.61
		sky_env.fog_density += 0.007 if p.weather == 1 else 0.021
		sky_env.fog_light_color = Color("758392") if index != 2 else Color("25384a")
	if not lab: world.material.set_shader_parameter("rain", p.weather == 1)
	var wet := 1.0 if p.weather == 1 else 0.0
	body.paint_material.set_shader_parameter("wet",wet)
	if body.glazing: body.glazing.set_shader_parameter("wet",wet)

func quality(value: int):
	tier = clampi(value, 0, 5)
	var preset := Presets.for_tier(tier+1)
	var p = career.save.data
	rain.configure(p.weather == 1, tier, p.light)
	beams.configure(car.model,lamps.visible,p.weather,tier)
	film.visible = preset.film
	grading.set_shader_parameter("blur",0.0)
	if not preset.reflections: river.stop()
	target_fps = preset.target_fps if p.fps == 0 else [0, 30, 60][p.fps]
	Engine.max_fps = target_fps if menu.is_empty() else 30
	get_viewport().scaling_3d_scale = preset.scale if p.scale == 0 else [1.0, 0.7, 0.85, 1.0][p.scale]
	sun.shadow_enabled = preset.shadows and p.shadows
	sun.directional_shadow_max_distance = maxf(1.,preset.shadow_dist)
	camera.far = preset.far
	if not lab:
		world.material.set_shader_parameter("detail", preset.detail)
		for group in world.verges:
			group.visible = preset.verge_ratio > 0
			group.multimesh.visible_instance_count = int(group.multimesh.instance_count * preset.verge_ratio)
		world.ring.set_quality(tier)

func begin_drive():
	apply_options()
	previous_speed = 0.0
	var start: Transform3D = car.home
	if career.save.data.job == "dunes": start.basis = Basis(Vector3.UP, PI)
	if not lab: world.ring.update(world,start.origin,Vector3.ZERO)
	car.reset(start)
	camera.snap()
	show_screen("")

func recover():
	career.pending = 0
	career.record_ok = false
	var pose: Transform3D = car.home
	if not lab:
		var id: String = career.save.data.pad
		pose.origin = world.locations[id] + Vector3.UP * 1.04
		if id in ["Summit", "Dunes", "Bowl"] or (id == "Garage" and career.save.data.job == "dunes"): pose.basis = Basis(Vector3.UP, PI)
	previous_speed = 0.0
	if not lab: world.ring.update(world,pose.origin,Vector3.ZERO)
	car.reset(pose)
	camera.snap()

func show_screen(screen: String):
	if screen == "home" and career.save.data.pad != "Garage": camera._physics_process(0.016)
	hud.release_all()
	hud.zones.clear()
	if screen in ["home", "pause"]: origin_screen = screen
	if screen == "map" and menu.is_empty(): origin_screen = ""
	if menu == "account": account.leave()
	if screen == "account": account.show()
	menu = screen
	adaptive.reset()
	Engine.max_fps = target_fps if screen.is_empty() else 30
	if menu != "":
		river.stop()
		grading.set_shader_parameter("blur",0.0)
	# Cockpit is a driver-eye view. The exterior shells have opaque interiors.
	body.visible = not camera.cockpit or screen == "home"
	gallery.select(screen)
	get_tree().paused = menu != ""
	hud.queue_redraw()

func draw_hud(ui):
	Screens.drive(self, ui)

func draw_menu(ui):
	Screens.menu(self, ui)

func _process(dt):
	timer -= dt
	river.sync(camera,tier)
	if film.visible and career.save.data.blur:
		grading.set_shader_parameter("blur", .009*smoothstep(9.,24.,car.linear_velocity.length()) if not camera.inspection else 0.)
	if rain.visible: rain.global_position = camera.global_position + Vector3.UP * 6.0 - camera.global_basis.z * 4.0
	if not lab: world.material.set_shader_parameter("vehicle", car.position)
	if career.save.data.graphics == 0 and menu.is_empty():
		var next := adaptive.tick(tier,target_fps)
		if next != tier: quality(next)

func _physics_process(_dt):
	var speed: float = car.linear_velocity.length()
	if previous_speed - speed > 3.5:
		feedback.cue(0.44, -4)
		car.apply_impact((previous_speed - speed) * car.impact_mult)
		if career.save.data.vibrate and OS.get_name() == "Android": Input.vibrate_handheld(60,controls.data.vibration_intensity)
	previous_speed = speed
	if lab: return
	if absf(car.position.x) > 391 or car.position.z > 391 or car.position.z < -631 or car.position.y < -8:
		recover()
		return
	world.ring.update(world,car.position,car.linear_velocity)
	var target: String = career.target()
	goal.visible = target != ""
	if goal.visible:
		career.ticks += 1
		goal.position = world.locations[target] + Vector3.UP * 4.2
		goal.text = "▼  " + target.to_upper()
	if career.error:
		notify("Save failed • retry from menu")
		return
	for id in world.locations:
		var gap: float = car.position.distance_to(world.locations[id])
		if gap < 6.0:
			if career.visit(id, speed < 0.5):
				notify("Checkpoint  •  " + id if id == target else "Discovered  •  " + id + "   +50 COINS")
				if career.result != "":
					apply_options()
					show_screen("results")
			return
	career.pending = 0

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(hud) and hud.is_processing_input(): navigate_back()
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT] and is_instance_valid(hud):
		career.record_ok = false
		career.pending = 0
		if menu == "": show_screen("pause")
		else: hud.release_all()
