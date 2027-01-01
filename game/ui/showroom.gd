extends Node3D
const Shell = preload("res://physics/bodywork.gd")
const GARAGE_RADII := [8.05, 8.87, 7.52, 7.58, 8.65, 11.20, 9.25, 8.40]
const HOME_RADII := [7.22, 8.25, 6.94, 6.94, 7.85, 10.40, 8.60, 7.75]

var model: = -1
var spec
var wheel_count: = 4
var mounts: = []
var spin: = [0.0, 0.0, 0.0, 0.0]
var travel: = [0.0, 0.0, 0.0, 0.0]
var steer: = 0.0
var pads: Array[MeshInstance3D] = []
var pad_plane: PlaneMesh
var showcase
var angle: = 2.41
var elevation: = 1.54
var lens: = Camera3D.new()
var home_lens: = Camera3D.new()
var app
var clock: = 0.0

var bay := preload("res://ui/stage.gd").new()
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
	pad_plane = PlaneMesh.new()
	pad_plane.size = Vector2(0.8, 1.02)
	pad_plane.material = contact
	_ensure_pads(6)
	visible = false

func _ensure_pads(count: int):
	while pads.size() < count:
		var pad: = MeshInstance3D.new()
		pad.mesh = pad_plane
		pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(pad)
		pads.append(pad)

func sync():
	var car = app.car
	if model != car.model:
		if showcase: showcase.free()
		model = car.model
		spec = car.spec
		wheel_count = int(car.wheel_count) if "wheel_count" in car else 4
		mounts = car.mounts.duplicate()
		spin.resize(wheel_count)
		spin.fill(0.0)
		travel.resize(wheel_count)
		travel.fill(car.mass * 2.45 / spec.spring)
		_ensure_pads(wheel_count)
		for i in pads.size():
			pads[i].visible = i < wheel_count
			if i < wheel_count:
				pads[i].position = mounts[i] - Vector3.UP * 0.754
		showcase = Shell.new()
		add_child(showcase)
		showcase.position.y = spec.radius + spec.rest - travel[0] - 0.757
	showcase.finish(car.paint, app.career.save.data.tyres, app.career.save.data.light)
	showcase.set_lamps(app.lamps.visible)
	showcase.apply_soil(app.body.mud)
	showcase.rack.visible = app.body.rack.visible
	showcase.cargo.visible = app.body.cargo.visible
	update_view(0.)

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
	var still: bool = app.career.save.data.reduced_motion
	if not still and home_lens.current: clock += dt
	if visible:
		if dt > 0 and is_equal_approx(view_angle, angle) and is_equal_approx(view_height, elevation): return
		var radius: float = GARAGE_RADII[clampi(model, 0, GARAGE_RADII.size() - 1)]
		var blend := 1. if still or dt == 0 else 1. - exp(-14. * dt)
		view_angle = lerpf(view_angle, angle, blend)
		view_height = lerpf(view_height, elevation, blend)
		lens.position = Vector3(radius * sin(view_angle), view_height, radius * cos(view_angle))
		lens.look_at(global_position + Vector3.UP * 0.31)
		lens.h_offset = -1.25
	elif home_lens.current:
		if dt > 0 and still: return
		var car = app.car
		var yaw: float = car.rotation.y + 2.29 + (0. if still else 0.115 * sin(clock * 0.23))
		var focus: Vector3 = car.global_position + Vector3.UP * 0.29
		var dist: float = HOME_RADII[clampi(car.model, 0, HOME_RADII.size() - 1)]
		home_lens.global_position = focus + Vector3(sin(yaw), 0, cos(yaw)) * dist + Vector3.UP * 1.42
		home_lens.look_at(focus)
		home_lens.h_offset = -1.13
		home_lens.v_offset = -0.17
