extends CPUParticles3D

func _ready():
	emitting = false
	local_coords = false
	emission_shape = EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(10, 2, 10)
	var streak: = BoxMesh.new()
	streak.size = Vector3(0.022, 0.38, 0.022)
	var finish: = StandardMaterial3D.new()
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	finish.vertex_color_use_as_albedo = true
	streak.material = finish
	mesh = streak
	direction = Vector3(0.05, -1, 0)
	spread = 2
	gravity = Vector3(0.7, -2, 0)
	initial_velocity_min = 13
	initial_velocity_max = 16
	lifetime = 1.1
	preprocess = 0.7
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func configure(raining: bool, tier: int, light: int):
	var count: = 160 + 108 * tier
	if amount != count: amount = count
	color = Color(0.74, 0.84, 0.94, 0.32 if light != 2 else 0.17)
	emitting = raining
	visible = raining
