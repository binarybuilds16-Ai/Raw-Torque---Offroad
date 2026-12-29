extends Node3D

var road := ShaderMaterial.new()
var grade := ShaderMaterial.new()
var mirror := SubViewport.new()
var reflected := Camera3D.new()
var rain := GPUParticles3D.new()
var sun := DirectionalLight3D.new()
var env := Environment.new()
var storm := true
var high := true
var motion := false

func _ready() -> void:
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("223950")
	sky.sky_horizon_color = Color("f2b995")
	sky.ground_horizon_color = sky.sky_horizon_color
	sky.ground_bottom_color = Color("282939")
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.77
	env.fog_enabled = true
	env.fog_light_color = Color("8997ac")
	var atmosphere := WorldEnvironment.new()
	atmosphere.environment = env
	add_child(atmosphere)
	sun.rotation_degrees = Vector3(-26,138,0)
	sun.light_color = Color("ffd29b")
	sun.directional_shadow_max_distance = 54
	add_child(sun)
	mirror.size = Vector2i(480,270)
	add_child(mirror)
	mirror.add_child(reflected)
	reflected.cull_mask = 1
	road.shader = preload("res://world/asphalt.gdshader")
	road.set_shader_parameter("mirror",mirror.get_texture())
	var layer := CanvasLayer.new()
	layer.layer = 1
	add_child(layer)
	var film := ColorRect.new()
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grade.shader = preload("res://world/film.gdshader")
	film.material = grade
	layer.add_child(film)
	var drops := ParticleProcessMaterial.new()
	drops.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	drops.emission_box_extents = Vector3(9,0.3,10)
	drops.direction = Vector3(.1,-1,0)
	drops.spread = 2
	drops.initial_velocity_min = 15
	drops.initial_velocity_max = 19
	rain.process_material = drops
	rain.amount = 1300
	rain.lifetime = .73
	rain.preprocess = .67
	rain.visibility_aabb = AABB(Vector3(-12,-19,-12),Vector3(24,20,24))
	var streak := BoxMesh.new()
	streak.size = Vector3(.009,.16,.009)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(.78,.87,1,.34)
	streak.material = mat
	rain.draw_pass_1 = streak
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.layers = 2
	add_child(rain)
	configure()

func configure() -> void:
	env.fog_density = .014 if storm else .008
	sun.light_energy = 1.12 if storm else 1.36
	sun.shadow_enabled = high
	rain.emitting = storm
	rain.visible = storm
	rain.amount_ratio = 1. if high else .36
	road.set_shader_parameter("wet",float(storm))
	road.set_shader_parameter("has_mirror",storm and high)
	mirror.render_target_update_mode = SubViewport.UPDATE_ALWAYS if storm and high else SubViewport.UPDATE_DISABLED

func sync(camera: Camera3D, speed: float) -> void:
	rain.global_position = camera.global_position - camera.global_basis.z*6 + Vector3.UP*8
	grade.set_shader_parameter("blur",.011*smoothstep(6.,26.,absf(speed)) if motion else 0.)
	if high and storm:
		var eye := camera.global_transform
		var flip := Basis.from_scale(Vector3(1,-1,1))
		reflected.global_transform = Transform3D(flip*eye.basis*flip,flip*eye.origin)
		reflected.fov = camera.fov
		reflected.far = camera.far
		var size := get_viewport().get_visible_rect().size
		mirror.size = Vector2i(480,maxi(1,roundi(480*size.y/size.x)))
