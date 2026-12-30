extends Node3D
const S = preload("res://world/shapes.gd")
const Shell = preload("res://physics/bodywork.gd")
var model: = -1
var spec
var mounts: = []
var spin: = [0.0, 0.0, 0.0, 0.0]
var travel: = [0.0, 0.0, 0.0, 0.0]
var steer: = 0.0
var pads: Array[MeshInstance3D] = []
var showcase
var angle: = 2.41
var elevation: = 1.54
var lens: = Camera3D.new()
var home_lens: = Camera3D.new()
var app
var clock: = 0.0

func bar(p, size, c, glow: = false):
	var obj = S.box(self, p, size, Color(c))
	if glow: obj.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return obj

func _ready():
	app = get_parent()
	position = Vector3(0, 350, 0)
	add_child(lens)
	lens.fov = 34
	lens.far = 45
	app.add_child(home_lens)
	home_lens.fov = 40
	var floor_panel = bar(Vector3(0, - 0.93, 0), Vector3(26, 0.16, 26), "353e45")
	floor_panel.material_override.roughness = 0.39
	for i in range(-6, 7):
		for axis in [0, 1]:
			var seam = bar(Vector3(2 * i if axis == 0 else 0, - 0.846, 2 * i if axis == 1 else 0), Vector3(0.018, 0.009, 24), "14191c")
			seam.rotation.y = axis * PI / 2
	for i in 4:
		var a: = i * PI / 2
		var b: = Basis(Vector3.UP, a)
		var wall = bar(b * Vector3(0, 2.1, 9), Vector3(18.1, 6, 0.24), "1d292f")
		wall.rotation.y = a
		for y in [0.08, 0.28]:
			var stripe = bar(b * Vector3(0, y, 8.855), Vector3(18, 0.075, 0.085), "dd8b32")
			stripe.rotation.y = a
		for j in range(-4, 5):
			var pillar = bar(b * Vector3(j * 2, 2.1, 8.71), Vector3(0.18, 6, 0.31), "10171c")
			pillar.rotation.y = a
			var strip = bar(b * Vector3(j * 2, 2.15, 8.53), Vector3(0.055, 2.61, 0.044), "b0c9d8", true)
			strip.rotation.y = a
		var rail = bar(b * Vector3(0, - 0.83, 3.1), Vector3(5.85, 0.012, 0.062), "ffae33", true)
		rail.rotation.y = a
	for i in 3:
		var lamp: = OmniLight3D.new()
		lamp.position = [Vector3(-2, 2, 1), Vector3(2, 2, -3), Vector3(0, 2, 3)][i]
		lamp.light_color = Color("ffe1aa") if i == 0 else Color("cbecff")
		lamp.light_energy = 2.24
		lamp.omni_range = 7.5
		add_child(lamp)
	for i in 3:
		var pad: = CylinderMesh.new()
		pad.radial_segments = 80
		pad.top_radius = 2.87 - i * 0.052
		pad.bottom_radius = pad.top_radius
		pad.height = 0.042
		var obj = S.mesh(self, pad, Vector3(0, - 0.826 + i * 0.024, 0), Color(["141b20", "f4ac32", "424950"][i]))
		if i == 1: obj.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var gradient: = GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = PackedColorArray([Color(0, 0, 0, 0.85), Color(0, 0, 0, 0)])
	gradient.fill = GradientTexture2D.FILL_RADIAL
	gradient.fill_from = Vector2(0.5, 0.5)
	gradient.fill_to = Vector2(1, 0.5)
	var contact: = StandardMaterial3D.new()
	contact.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	contact.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	contact.albedo_texture = gradient
	var plane: = PlaneMesh.new()
	plane.size = Vector2(0.8, 1.02)
	plane.material = contact
	for i in 4:
		var pad: = MeshInstance3D.new()
		pad.mesh = plane
		pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(pad)
		pads.append(pad)
	visible = false

func sync():
	var car = app.car
	if model != car.model:
		if showcase: showcase.free()
		model = car.model
		spec = car.spec
		mounts = car.mounts.duplicate()
		for i in 4: pads[i].position = mounts[i] - Vector3.UP * 0.754
		travel.fill(car.mass * 2.45 / spec.spring)
		showcase = Shell.new()
		add_child(showcase)
		showcase.position.y = spec.radius + spec.rest - travel[0] - 0.757
	showcase.finish(car.paint, app.career.save.data.tyres, app.career.save.data.light)
	showcase.set_lamps(app.lamps.visible)
	showcase.apply_soil(app.body.mud)
	showcase.rack.visible = app.body.rack.visible
	showcase.cargo.visible = app.body.cargo.visible

func select(screen: String):
	visible = screen == "garage"
	if visible:
		sync()
		lens.make_current()
	elif screen == "home":
		home_lens.make_current()
	else: app.camera.make_current()
	update_view(0)

func update_view(dt: float):
	clock += dt
	if visible:
		var radius: float = [8.05, 8.87, 7.52, 7.58][model]
		lens.position = Vector3(radius * sin(angle), elevation, radius * cos(angle))
		lens.look_at(global_position + Vector3.UP * 0.31)
		lens.h_offset = -1.25
	elif home_lens.current:
		var car = app.car
		var yaw: float = car.rotation.y + 2.29 + 0.115 * sin(clock * 0.23)
		var focus: Vector3 = car.global_position + Vector3.UP * 0.29
		home_lens.global_position = focus + Vector3(sin(yaw), 0, cos(yaw)) * float([7.22, 8.25, 6.94, 6.94][car.model]) + Vector3.UP * 1.42
		home_lens.look_at(focus)
		home_lens.h_offset = -1.13
		home_lens.v_offset = - 0.17
