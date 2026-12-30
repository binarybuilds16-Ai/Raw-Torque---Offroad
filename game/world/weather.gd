extends GPUParticles3D

var drops := ParticleProcessMaterial.new()

func _ready():
	emitting = false
	local_coords = false
	layers = 2
	visibility_aabb = AABB(Vector3(-13,-23,-13),Vector3(26,26,26))
	drops.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	drops.emission_box_extents = Vector3(10,2,10)
	drops.direction = Vector3(.11,-1,0)
	drops.spread = 2
	drops.gravity = Vector3(.7,-2,0)
	drops.initial_velocity_min = 13
	drops.initial_velocity_max = 16
	process_material = drops
	var streak := QuadMesh.new()
	streak.size = Vector2(.018,.32)
	var finish := StandardMaterial3D.new()
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	finish.vertex_color_use_as_albedo = true
	finish.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	streak.material = finish
	draw_pass_1 = streak
	lifetime = 1.1
	preprocess = .4
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func configure(raining: bool, tier: int, light: int):
	var count := 160 + 108 * tier
	if amount != count: amount = count
	drops.color = Color(.74,.84,.94,.36 if light != 2 else .21)
	emitting = raining
	visible = raining
