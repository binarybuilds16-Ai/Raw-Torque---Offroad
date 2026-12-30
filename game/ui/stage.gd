extends Node3D

const Palettes := [
	["ff932c","ffdfbe","b6ddff"],
	["63d9ff","caeaff","619aff"],
	["ff5328","ff9955","ffd2aa"]
]
var lighting := 0
var finishes: Array[ShaderMaterial] = []
var lamps: Array[OmniLight3D] = []

func piece(mesh: Mesh, y: float, shader: Shader) -> ShaderMaterial:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position.y = y
	var mat := ShaderMaterial.new()
	mat.shader = shader
	item.material_override = mat
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	finishes.append(mat)
	return mat

func _ready():
	var wall := CylinderMesh.new()
	wall.height = 8
	wall.top_radius = 11
	wall.bottom_radius = 11
	wall.radial_segments = 72
	piece(wall,3.1,preload("res://art/bay.gdshader"))
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(24,24)
	var deck := preload("res://art/deck.gdshader")
	piece(floor_mesh,-.92,deck).set_shader_parameter("platform",false)
	# A tapered shoulder on the turntable catches the key light.
	var pad := CylinderMesh.new()
	pad.height = .18
	pad.top_radius = 2.8
	pad.bottom_radius = 2.93
	pad.radial_segments = 96
	piece(pad,-.847,deck)
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color("333e47")
	steel.metallic = .68
	steel.roughness = .32
	var rib := BoxMesh.new()
	rib.size = Vector3(.25,7.7,.31)
	rib.material = steel
	var poses := []
	for i in 24:
		var rotation_basis := Basis(Vector3.UP,TAU*i/24.)
		poses.append(Transform3D(rotation_basis,rotation_basis*Vector3(0,3.1,10.73)))
	var ribs = preload("res://world/pines.gd").batch(self,rib,poses,40.)
	ribs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 2:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(-2,2,1) if i==0 else Vector3(2,2,-3)
		lamp.light_energy = 2.0 if i==0 else 2.45
		lamp.omni_range = 7.5
		add_child(lamp)
		lamps.append(lamp)
	apply(0)

func apply(index: int):
	lighting = index
	for mat in finishes:
		mat.set_shader_parameter("accent",Color(Palettes[index][0]))
	for i in lamps.size():
		lamps[i].light_color = Color(Palettes[index][i+1])
