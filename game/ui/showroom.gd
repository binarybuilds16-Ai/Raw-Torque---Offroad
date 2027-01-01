extends Node3D
const Shell = preload("res://physics/bodywork.gd")
var wheel_count := 4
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

var bay := preload("res://ui/stage.gd").new()
var home_angle := 0.
var home_view := 0.
var magnification := 1.
var view_zoom := 1.
var view_angle := angle
var view_height := elevation

func _ready():
	app = get_parent()
	position = Vector3(0, 350, 0)
	add_child(lens)
	lens.fov = 34
	lens.far = 45
	app.add_child(home_lens)
	home_lens.fov = 40
	add_child(bay)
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
	for i in 6:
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
		wheel_count = mounts.size()
		spin.resize(wheel_count)
		spin.fill(0.)
		travel.resize(wheel_count)
		for i in pads.size():
			pads[i].visible = i < wheel_count
			if i < wheel_count: pads[i].position = mounts[i] - Vector3.UP * 0.754
		travel.fill(car.mass * 9.8 / wheel_count / spec.spring)
		showcase = Shell.new()
		add_child(showcase)
		showcase.position.y = spec.radius + spec.rest - travel[0] - 0.757
	spec = car.spec
	travel.fill(car.mass * 9.8 / wheel_count / spec.spring)
	showcase.position.y = spec.radius + spec.rest - travel[0] - 0.757
	showcase.finish(car.paint, app.body.bog_tread, app.career.save.data.light)
	showcase.set_lamps(app.lamps.visible)
	showcase.apply_soil(app.body.mud)
	showcase.rack.visible = app.body.rack.visible
	showcase.cargo.visible = app.body.cargo.visible
	update_view(0.)

func select(screen: String):
	visible = screen in ["garage","parts","fleet"]
	if visible:
		sync()
		lens.make_current()
	elif screen == "home":
		home_lens.make_current()
	else: app.camera.make_current()
	update_view(0)

func update_view(dt: float):
	var still: bool = app.career.save.data.reduced_motion or app.tier <= 1
	if not still and home_lens.current: clock += dt
	if visible:
		if dt>0 and is_equal_approx(view_angle,angle) and is_equal_approx(view_height,elevation) and is_equal_approx(view_zoom, magnification): return
		var radius: float = [8.05, 8.87, 7.52, 7.58, 8.8, 9.45, 9.6, 8.7][model]
		var blend := 1. if still or dt==0 else 1.-exp(-14.*dt)
		view_angle = lerpf(view_angle,angle,blend)
		view_height = lerpf(view_height,elevation,blend)
		lens.position = Vector3(radius * sin(view_angle), view_height, radius * cos(view_angle))
		lens.look_at(global_position + Vector3.UP * 0.31)
		view_zoom = lerpf(view_zoom, magnification, blend)
		lens.fov = (43. if model == 5 else 34.) * view_zoom
		lens.h_offset = -1.7 if model == 5 else -1.25
	elif home_lens.current:
		if dt > 0 and still and is_equal_approx(home_view, home_angle): return
		home_view = lerpf(home_view, home_angle, 1. if still or dt == 0 else 1. - exp(-14. * dt))
		var car = app.car
		var yaw: float = car.rotation.y + home_view + 2.50 + (0. if still else 0.115 * sin(clock * 0.23))
		var focus: Vector3 = car.global_position + Vector3.UP * 0.29
		home_lens.global_position = focus + Vector3(sin(yaw), 0, cos(yaw)) * float([7.22, 8.25, 6.94, 6.94, 8.1, 10.9, 8.9, 8.1][car.model]) + Vector3.UP * .84
		home_lens.look_at(focus)
		home_lens.h_offset = -1.40
		home_lens.v_offset = -.10
