extends Node

# The river has a single flat surface. Exclude it and the rain from the mirror.
const WATER_LAYER := 1 << 9
var surface: MeshInstance3D
var water: ShaderMaterial
var mirror: SubViewport
var eye: Camera3D
var active := false
var skip := false
var last_eye := Transform3D.IDENTITY
var last_fov := 0.

func bind(waves: MeshInstance3D) -> void:
	surface = waves
	surface.layers = WATER_LAYER
	water = waves.material_override

func allocate() -> void:
	mirror = SubViewport.new()
	mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
	mirror.canvas_cull_mask = 0
	add_child(mirror)
	eye = Camera3D.new()
	eye.cull_mask = 1
	eye.far = 108.
	mirror.add_child(eye)
	water.set_shader_parameter("mirror_map", mirror.get_texture())

func stop() -> void:
	if not active: return
	active = false
	mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
	water.set_shader_parameter("mirror_enabled", false)

func sync(camera: Camera3D, tier: int) -> void:
	if not surface or tier < 4 or not camera.current:
		stop()
		return
	var plane := surface.global_position
	var pos := camera.global_position
	var delta_z := absf(pos.z-plane.z)
	if delta_z > 40. or pos.y < plane.y+.12 or not camera.is_position_in_frustum(Vector3(pos.x,plane.y,plane.z)) and delta_z > 10.:
		stop()
		return
	if not mirror: allocate()
	var width := 416 if tier == 5 else 288
	var view := get_viewport().get_visible_rect().size
	var dims := Vector2i(width, maxi(1,roundi(width*view.y/view.x)))
	if mirror.size != dims: mirror.size = dims
	elif active and camera.global_transform.is_equal_approx(last_eye) and camera.fov == last_fov:
		return
	elif active and skip:
		skip = false
		return
	skip = true
	last_eye = camera.global_transform
	last_fov = camera.fov
	active = true
	var flip := Basis.from_scale(Vector3(1,-1,1))
	pos.y = plane.y*2.-pos.y
	eye.global_transform = Transform3D(flip*camera.global_basis*flip,pos)
	eye.fov = camera.fov
	mirror.render_target_update_mode = SubViewport.UPDATE_ONCE
	water.set_shader_parameter("mirror_enabled",true)
