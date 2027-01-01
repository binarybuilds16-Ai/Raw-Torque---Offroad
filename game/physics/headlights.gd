extends Node3D

# Two local additive halos and one shared tapered mesh. No full-screen bloom pass.
const OFFSETS := [
	Vector3(.714,.345,-2.206),Vector3(.74,.36,-2.44),
	Vector3(.61,.34,-1.87),Vector3(.62,.33,-1.87),
	Vector3(.66,.58,-2.16),Vector3(.78,.88,-2.72),
	Vector3(.74,.62,-2.42),Vector3(.74,.66,-2.10)]
var scatter := ShaderMaterial.new()
var cones := Node3D.new()

func _ready():
	add_child(cones)
	scatter.shader = preload("res://art/shaft.gdshader")
	var cone := CylinderMesh.new()
	cone.height = 6.2
	cone.top_radius = .11
	cone.bottom_radius = 1.28
	cone.radial_segments = 18
	cone.cap_top = false
	cone.cap_bottom = false
	cone.material = scatter
	var halo := QuadMesh.new()
	halo.size = Vector2(1.13,.88)
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://art/lens_glow.gdshader")
	halo.material = glow
	for side in [-1,1]:
		var beam := MeshInstance3D.new()
		beam.mesh = cone
		cones.add_child(beam)
		beam.rotation.x = PI/2-.074
		beam.position = Vector3(side*.7,-.228,-3.09)
		var light := MeshInstance3D.new()
		light.mesh = halo
		add_child(light)
		light.rotation.y = PI
		light.position.x = side*.7
		for part in [beam,light]:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.layers = 2

func configure(model: int, enabled: bool, weather: int, tier: int):
	visible = enabled and tier >= 3
	cones.visible = weather != 0 and tier >= 4
	scatter.set_shader_parameter("strength",.16 if weather == 2 else .078)
	var offset: Vector3 = OFFSETS[clampi(model, 0, OFFSETS.size() - 1)]
	position = Vector3(0,offset.y,offset.z)
	scale.x = offset.x/.7
