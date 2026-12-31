extends RigidBody3D

const SPEC = preload("res://physics/mica.tres")
const Fleet = preload("res://physics/fleet.gd")
const Profiles = preload("res://world/surfaces.gd")
const EngineMod = preload("res://physics/drivetrain/engine.gd")
const TransMod = preload("res://physics/drivetrain/transmission.gd")
const SuspMod = preload("res://physics/suspension/suspension.gd")
const TyreMod = preload("res://physics/tyres/tyre_model.gd")
const RecoveryMod = preload("res://physics/recovery/winch_damage.gd")
const Deformation = preload("res://terrain/deformation.gd")

var spec = SPEC
var model: = 0
var wheel_count: = 4
var hull: = CollisionShape3D.new()
var mounts: Array[Vector3] = []
var loads: = [0.0, 0.0, 0.0, 0.0]
var travel: = [0.0, 0.0, 0.0, 0.0]
var slip: = [0.0, 0.0, 0.0, 0.0]
var spin: = [0.0, 0.0, 0.0, 0.0]
var contact: = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var surface: = ["", "", "", ""]
var depth: = [0.0, 0.0, 0.0, 0.0]
var sink: = [0.0, 0.0, 0.0, 0.0]
var steer: = 0.0
var throttle: = 0.0
var brake: = 0.0
var turn: = 0.0
var rpm: = 800.0
var gear: = 1
var awd: = true
var low: = false
var locked: = false
var front_lock: = false
var center_lock: = false
var reverse: = false
var park: = false
var descent: = false
var manual_mode: = false
var simulation_mode: = false
var tyre_pressure_psi: = 32.0
var assist_brake: = 0.0
var anchor: = Vector3.INF
var home: = Transform3D.IDENTITY
var fuel_mult := 1.0
var impact_mult := 1.0
var fuel: = 65.0
var damage: = 0.0
var components: Dictionary = RecoveryMod.default_components()
var deformation := Deformation.new()
var shift_wait: = 0.0
var paint: = Color("df642c")
var tyre_grip: = 1.0
var engine_gain: = 1.0
var cargo_ratio: = 0.0
var rays: Array[PhysicsRayQueryParameters3D] = []
var solver_us: = 0

func _ready():
	if not spec.valid():
		push_error("Invalid vehicle configuration")
		freeze = true
		set_physics_process(false)
		return
	mass = spec.mass_kg
	center_of_mass_mode = CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, -0.15, 0)
	collision_layer = 2
	collision_mask = 1
	can_sleep = false
	continuous_cd = true
	linear_damp = 0.03
	angular_damp = 0.65
	hull.shape = BoxShape3D.new()
	hull.shape.size = Vector3(1.78, 1.22, 3.95)
	hull.position.y = 0.25
	add_child(hull)
	home = global_transform
	configure(model)

func _resize_wheel_state(count: int):
	wheel_count = count
	loads.resize(count)
	travel.resize(count)
	slip.resize(count)
	spin.resize(count)
	contact.resize(count)
	surface.resize(count)
	depth.resize(count)
	sink.resize(count)
	loads.fill(0.0)
	travel.fill(0.0)
	slip.fill(0.0)
	spin.fill(0.0)
	contact.fill(Vector3.ZERO)
	surface.fill("")
	depth.fill(0.0)
	sink.fill(0.0)
	rays.clear()
	for _i in count:
		rays.append(PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.DOWN, 1))

func configure(index: int):
	assert(index >= 0 and index < Fleet.SPECS.size() and Fleet.SPECS[index].valid())
	model = index
	spec = Fleet.SPECS[index]
	mass = spec.mass_kg
	if hull.shape:
		hull.shape.size.z = Fleet.LENGTHS[index]
	var count := int(spec.wheel_count) if "wheel_count" in spec else 4
	_resize_wheel_state(count)
	mounts = SuspMod.build_mounts(spec)
	fuel = float(spec.fuel_capacity) if "fuel_capacity" in spec else 65.0

func shift_manual(delta: int):
	if not manual_mode or reverse: return
	var next := TransMod.manual_shift(spec, gear, delta)
	if next != gear:
		gear = next
		shift_wait = TransMod.SHIFT_COOLDOWN

func apply_impact(delta_speed: float):
	RecoveryMod.apply_impact_damage(components, delta_speed, simulation_mode)
	damage = float(components.hull)

func repair_all():
	components = RecoveryMod.default_components()
	damage = 0.0
	fuel = float(spec.fuel_capacity) if "fuel_capacity" in spec else 65.0

func reset(pose: Transform3D):
	global_transform = pose
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, pose)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	spin.fill(0.0)
	travel.fill(0.0)
	sink.fill(0.0)
	slip.fill(0.0)
	rpm = EngineMod.IDLE_RPM
	shift_wait = 0.0
	anchor = Vector3.INF
	throttle = 0.0
	turn = 0.0
	brake = 0.0
	gear = 1
	reverse = false
	park = false
	assist_brake = 0.0
	reset_physics_interpolation()

func _physics_process(dt: float):
	var start_us: = Time.get_ticks_usec()
	if rays.size() != wheel_count:
		_resize_wheel_state(wheel_count)
	var space: = get_world_3d().direct_space_state
	var up: = global_basis.y
	var normals: Array = []
	normals.resize(wheel_count)
	normals.fill(up)
	var susp_health := RecoveryMod.health_factor(components, "suspension")
	for i in wheel_count:
		var start: = to_global(mounts[i])
		var query: = rays[i]
		query.from = start
		query.to = start - up * (spec.rest + spec.radius + 0.2)
		var hit: = space.intersect_ray(query)
		loads[i] = 0.0
		travel[i] = -0.2
		surface[i] = ""
		if hit.is_empty() or hit.normal.dot(up) < 0.4: continue
		contact[i] = hit.position
		normals[i] = hit.normal
		surface[i] = hit.collider.get_meta("surface", "asphalt")
		if hit.collider.has_method("surface_at"):
			surface[i] = hit.collider.surface_at(hit.position)
		var profile: Array = Profiles.DATA[surface[i]]
		depth[i] = maxf(0.0, float(hit.collider.get_meta("level", 0.32)) - hit.position.y) if surface[i] == "water" else 0.0
		sink[i] = move_toward(sink[i], float(profile[2]) * clampf(0.6 + absf(slip[i]), 0.0, 1.0), dt * 0.18)
		var length: float = start.distance_to(hit.position) - spec.radius + sink[i]
		travel[i] = clampf(spec.rest - length, -0.2, 0.2)
		var compression_speed: = -point_velocity(hit.position).dot(hit.normal)
		loads[i] = SuspMod.compute_load(travel[i], compression_speed, spec.spring, spec.damper, susp_health)
	var is_solid: bool = ("suspension_type" in spec and spec.suspension_type == "solid_axle")
	SuspMod.apply_anti_roll(loads, travel, wheel_count, is_solid)
	for i in wheel_count:
		if loads[i] > 0.0:
			apply_force(normals[i] * loads[i], contact[i] - global_position)
	drive(dt, normals)
	solver_us = Time.get_ticks_usec() - start_us
	if global_position.y < -20 or not linear_velocity.is_finite():
		reset(home)

func point_velocity(point: Vector3) -> Vector3:
	return linear_velocity + angular_velocity.cross(point - to_global(center_of_mass))

func drive(dt: float, normals: Array):
	var speed: = linear_velocity.length()
	steer = move_toward(steer, -turn * 0.59 / (1.0 + speed * 0.07), dt * 1.8)
	var ratio := TransMod.total_ratio(spec, gear, reverse, low)
	var drivetrain_kind: String = spec.drivetrain if "drivetrain" in spec else "4WD"
	var driven_mask := TransMod.driven_wheels(wheel_count, drivetrain_kind, awd)
	var shaft := TransMod.average_shaft_speed(spin, driven_mask)
	rpm = EngineMod.update_rpm(rpm, shaft, ratio, dt)
	shift_wait -= dt
	if not reverse and not manual_mode and shift_wait <= 0.0:
		var next_gear := TransMod.auto_shift(spec, gear, rpm, speed, low)
		if next_gear != gear:
			gear = next_gear
			shift_wait = TransMod.SHIFT_COOLDOWN
	var gas: = throttle if fuel > 0.0 and not park else 0.0
	var downhill: bool = linear_velocity.y < -0.12 and loads.max() > 0.0
	var demand: = 0.65 * smoothstep(2.1, 3.6, speed) if descent and downhill and gas < 0.01 else 0.0
	assist_brake = move_toward(assist_brake, demand, dt * 2.8) if descent and gas < 0.01 else 0.0
	var eng_health := RecoveryMod.health_factor(components, "engine")
	var power := EngineMod.compute_output_torque(spec, rpm, ratio, gas, engine_gain, shift_wait > 0.43, eng_health)
	fuel = EngineMod.consume_fuel(fuel, power, shaft, dt * fuel_mult, simulation_mode, cargo_ratio)
	var driven_count := 0
	for d in driven_mask:
		if d: driven_count += 1
	var torque: float = power * (-1.0 if reverse else 1.0) / float(maxi(1, driven_count))
	for i in wheel_count:
		var driven: bool = driven_mask[i]
		var stopping: float = 2200.0 * maxf(brake, assist_brake) + (3200.0 if park and i >= 2 else 0.0)
		if driven and gas < 0.01:
			stopping += EngineMod.engine_braking_torque(ratio)
		var input: float = torque if driven else 0.0
		slip[i] = 0.0
		if loads[i] <= 0.0:
			spin[i] = move_toward(clampf(spin[i] + input * dt / TyreMod.WHEEL_INERTIA, -TyreMod.MAX_WHEEL_SPIN, TyreMod.MAX_WHEEL_SPIN), 0.0, stopping * dt / TyreMod.WHEEL_INERTIA)
			continue
		var normal: Vector3 = normals[i]
		var forward: = (-global_basis.z).rotated(global_basis.y, steer if i < 2 else 0.0).slide(normal).normalized()
		var side: = forward.cross(normal)
		var velocity: = point_velocity(contact[i])
		var u: = forward.dot(velocity)
		var v: = side.dot(velocity)
		var profile: Array = Profiles.DATA[surface[i]]
		var extra_rut := deformation.deform(contact[i], surface[i], absf(slip[i]), loads[i], dt)
		var result := TyreMod.solve_wheel(
			loads[i], u, v, spin[i], input, stopping, spec.radius, profile,
			surface[i], tyre_grip, sink[i], extra_rut, depth[i], brake, park,
			mass, forward.y, tyre_pressure_psi, dt
		)
		spin[i] = result.spin
		slip[i] = result.slip
		if result.water_drag > 0.0:
			apply_central_force(-velocity.normalized() * result.water_drag)
		if result.buoyancy > 0.0:
			apply_central_force(Vector3.UP * result.buoyancy)
		apply_force(forward * result.force + side * result.lateral, contact[i] - global_position)
	TransMod.apply_diff_locks(spin, front_lock, locked, center_lock, wheel_count)
	if anchor.is_finite():
		var w_dist := global_position.distance_to(anchor)
		if w_dist < RecoveryMod.WINCH_MIN_DIST or w_dist > RecoveryMod.WINCH_MAX_DIST:
			anchor = Vector3.INF
		else:
			var w_rating := float(spec.winch_rating) if "winch_rating" in spec else 1.0
			apply_central_force(RecoveryMod.winch_force(global_position, anchor, linear_velocity, w_rating))
	apply_central_force(-linear_velocity * speed * 2.5)
