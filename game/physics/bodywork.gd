extends Node3D
const S = preload("res://world/shapes.gd")
const Fleet = preload("res://physics/fleet.gd")
const WHEEL = preload("res://art/wheel.glb")
const BOG = preload("res://art/bog.glb")
const BASKET = preload("res://art/rack.glb")
var car
var hubs: = []
var rims: = []
var paint_material: ShaderMaterial
var mud: = 0.0
var glazing: ShaderMaterial
var spare: Node3D
var bog_tread: = false
var headlights: StandardMaterial3D
var tail: StandardMaterial3D
var dampers: Array[Node3D] = []
var arms: Array[Node3D] = []
var axles: Array[Node3D] = []
var rack
var cargo

func _ready():
	car = get_parent()
	name = "Bodywork"
	var shell = preload("res://physics/vehicle_meshes.gd").build(car.model) if car.model >= 4 else Fleet.MODELS[car.model].instantiate()
	add_child(shell)
	for mesh in shell.find_children("*", "MeshInstance3D", true, false):
		for slot in mesh.mesh.get_surface_count():
			var material = mesh.get_active_material(slot)
			if not material: continue
			if material.resource_name.begins_with("Glass"):
				glazing = ShaderMaterial.new()
				glazing.shader = preload("res://art/glass.gdshader")
				glazing.set_shader_parameter("panorama", preload("res://art/sky.hdr"))
				glazing.set_shader_parameter("studio", not car is RigidBody3D)
				mesh.set_surface_override_material(slot, glazing)
			if material.resource_name.begins_with("Lens"):
				if not headlights: headlights = material.duplicate()
				headlights.emission = Color("fff1cd")
				mesh.set_surface_override_material(slot, headlights)
			if material.resource_name.begins_with("Lamp"):
				if not tail:
					tail = material.duplicate()
					tail.emission_enabled = true
					tail.emission = Color("ff1a06")
				mesh.set_surface_override_material(slot, tail)
			if material.resource_name.begins_with("Paint"):
				if paint_material:
					mesh.set_surface_override_material(slot, paint_material)
					continue
				paint_material = ShaderMaterial.new()
				paint_material.shader = preload("res://art/enamel.gdshader")
				paint_material.set_shader_parameter("panorama", preload("res://art/sky.hdr"))
				paint_material.set_shader_parameter("soil", preload("res://art/forest_ground_04.jpg"))
				paint_material.set_shader_parameter("studio", not car is RigidBody3D)
				mesh.set_surface_override_material(slot, paint_material)
	if not paint_material:
		push_error("Missing vehicle Paint surface")
	rack = BASKET.instantiate()
	add_child(rack)
	if car.model == 1:
		rack.scale.z = 0.47
		rack.position.z = - 0.49
	elif car.model >= 2:
		rack.scale.z = 0.42
		rack.position = Vector3(0, - 0.175, - 0.08) if car.model == 2 else Vector3(0, - 0.268, - 0.15)
	cargo = S.box(self, Vector3(0, 1.68, 0.7), Vector3(1.24, 0.52, 1.08), Color("b09561"))
	if car.model == 1: cargo.position = Vector3(0, 0.762, 1.42)
	if car.model >= 2:
		cargo.position = Vector3(0, 0.78 if car.model == 2 else 0.974, 1.31)
		cargo.scale.z = 0.66
	cargo.visible = false
	var plate: = Label3D.new()
	plate.text = Fleet.NAMES[car.model].to_upper() + " 04"
	plate.font_size = 48
	plate.pixel_size = 0.0018
	plate.modulate = Color("192328")
	plate.outline_size = 0
	plate.position = Vector3(0.409, 0.269, 2.122)
	if car.model != 0: plate.position = Vector3(0, 0.24, 2.404 if car.model == 1 else 1.824)
	add_child(plate)
	for pair in range(2,car.mounts.size(),2):
		axles.append(S.box(self, Vector3.ZERO, Vector3(car.spec.track, 0.11, 0.13), Color("192328")))
	var w_count: int = int(car.wheel_count) if "wheel_count" in car else 4
	for i in w_count:
		var hub: = Node3D.new()
		add_child(hub)
		hubs.append(hub)
		var shock := MeshInstance3D.new()
		shock.mesh = preload("res://physics/coilover.gd").mesh()
		shock.visibility_range_end = 13.
		shock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shock)
		dampers.append(shock)
		arms.append(S.box(self, Vector3.ZERO, Vector3(1, 0.061, 0.092), Color("2c3436")))
	set_wheels(false)
	_process(0.0)

func set_lamps(enabled: bool):
	if headlights:
		headlights.emission_enabled = enabled
		headlights.emission_energy_multiplier = 2.2

func finish(color: Color, bog: bool, light: int):
	paint_material.set_shader_parameter("tint", color)
	paint_material.set_shader_parameter("brightness", [1.0, 0.63, 0.12][light] if car is RigidBody3D else 1.0)
	if glazing: glazing.set_shader_parameter("brightness", [1.0, 0.79, 0.4][light] if car is RigidBody3D else 1.0)
	if bog_tread != bog: set_wheels(bog)

func set_wheels(bog: bool):
	bog_tread = bog
	var scene: PackedScene = BOG if bog else WHEEL
	if spare: spare.free()
	if car.model == 0:
		spare = scene.instantiate()
		spare.position = Vector3( - 0.153, 0.64, 2.34)
		spare.rotation.y = PI / 2
		add_child(spare)
	for old in rims: old.free()
	rims.clear()
	for hub in hubs:
		var rim: = scene.instantiate()
		hub.add_child(rim)
		rim.scale = Vector3.ONE * (car.spec.radius / 0.405)
		rims.append(rim)

func apply_soil(amount: float):
	var next: = clampf(amount, 0.0, 1.0)
	if next == mud: return
	mud = next
	paint_material.set_shader_parameter("mud", mud)

func _physics_process(dt):
	if not car is RigidBody3D: return
	var distance: float = minf(car.linear_velocity.length(), 14.0) * dt
	if distance < 0.001: return
	var rate: = 0.0
	for surface in car.surface:
		match surface:
			"water": rate -= 0.045
			"mud": rate += 0.012
			"deep_mud": rate += 0.022
	if rate != 0: apply_soil(mud + rate * distance)

func _process(dt):
	if not is_instance_valid(car): return
	if tail and car is RigidBody3D:
		tail.emission_energy_multiplier = 3.2 if car.brake > 0 or car.assist_brake > 0.01 or car.park else 0.13
	for i in hubs.size():
		hubs[i].position = car.mounts[i] - Vector3.UP * (car.spec.rest - (car.spec.mass_kg * 9.8 / hubs.size() / car.spec.spring if dt == 0 else car.travel[i]))
		var side: = signf(hubs[i].position.x)
		var foot: Vector3 = hubs[i].position - Vector3.RIGHT * side * 0.208
		var cap: Vector3 = car.mounts[i] - Vector3.RIGHT * side * 0.338 + Vector3.UP * 0.158
		dampers[i].position = (cap + foot) * 0.5
		dampers[i].rotation.z = atan2(foot.x - cap.x, cap.y - foot.y)
		dampers[i].scale.y = foot.distance_to(cap)
		var pivot: Vector3 = car.mounts[i] - Vector3.RIGHT * side * 0.644 - Vector3.UP * 0.177
		arms[i].position = (pivot + foot) * 0.5
		arms[i].scale.x = pivot.distance_to(foot)
		arms[i].rotation.z = atan2((foot.y - pivot.y) * side, absf(foot.x - pivot.x))
		hubs[i].rotation.y = car.steer if i < 2 else 0
		rims[i].rotate_x( - car.spin[i] * dt)
	for i in axles.size():
		var left := 2 + i * 2
		axles[i].position = (hubs[left].position + hubs[left+1].position) / 2
		axles[i].rotation.z = atan2(car.travel[left+1] - car.travel[left], car.spec.track)
