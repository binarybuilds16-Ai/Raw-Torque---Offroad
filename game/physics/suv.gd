extends RigidBody3D

const SPEC = preload("res://physics/mica.tres")
var spec = SPEC
var model: = 0
var hull: = CollisionShape3D.new()
const Fleet = preload("res://physics/fleet.gd")
var mounts: Array[Vector3] = []
var loads: = [0.0, 0.0, 0.0, 0.0]
var travel: = [0.0, 0.0, 0.0, 0.0]
var slip: = [0.0, 0.0, 0.0, 0.0]
var spin: = [0.0, 0.0, 0.0, 0.0]
var contact: = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var surface: = ["", "", "", ""]
var steer: = 0.0
var throttle: = 0.0
var brake: = 0.0
var turn: = 0.0
var rpm: = 800.0
var gear: = 1
var awd: = true
var low: = false
var locked: = false
var reverse: = false
var park: = false
var descent: = false
var assist_brake: = 0.0
var anchor: = Vector3.INF
var home: = Transform3D.IDENTITY
var fuel: = 65.0
var damage: = 0.0

func _ready():
	if not spec.valid():
		push_error("Invalid Mica configuration")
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

func configure(index: int):
	assert (index >= 0 and index < Fleet.SPECS.size() and Fleet.SPECS[index].valid())
	model = index
	spec = Fleet.SPECS[index]
	mass = spec.mass_kg
	hull.shape.size.z = Fleet.LENGTHS[index]
	mounts.clear()
	for z in [-1, 1]:
		for x in [-1, 1]:
			mounts.append(Vector3(x * spec.track / 2, 0, z * spec.wheelbase / 2))

func reset(pose: Transform3D):
	global_transform = pose

	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, pose)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	spin.fill(0.0)
	travel.fill(0.0)
	sink.fill(0.0)
	slip.fill(0.0)
	rpm = 800
	shift_wait = 0
	anchor = Vector3.INF
	throttle = 0
	turn = 0
	brake = 0
	gear = 1
	reverse = false
	park = false
	assist_brake = 0.0
	reset_physics_interpolation()

var rays: Array[PhysicsRayQueryParameters3D] = []
var solver_us: = 0
func _physics_process(dt: float):
	var start_us: = Time.get_ticks_usec()
	if rays.is_empty():
		for i in 4: rays.append(PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.DOWN, 1))
	var space: = get_world_3d().direct_space_state
	var up: = global_basis.y
	var normals: = [up, up, up, up]
	for i in 4:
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
		depth[i] = maxf(0, float(hit.collider.get_meta("level", 0.32)) - hit.position.y) if surface[i] == "water" else 0.0
		sink[i] = move_toward(sink[i], profile[2] * clampf(0.6 + absf(slip[i]), 0, 1), dt * 0.18)
		var length: float = start.distance_to(hit.position) - spec.radius + sink[i]
		travel[i] = clampf(spec.rest - length, -0.2, 0.2)
		var compression_speed: = - point_velocity(hit.position).dot(hit.normal)
		loads[i] = clampf(travel[i] * spec.spring + spec.damper * compression_speed + maxf(0, travel[i] - 0.17) * 100000, 0, 15500)
	if minf(loads[2], loads[3]) > 0:
		var transfer: = clampf((travel[2] - travel[3]) * 2500, - minf(loads[2], 15500 - loads[3]), minf(loads[3], 15500 - loads[2]))
		loads[2] += transfer
		loads[3] -= transfer
	for i in 4:
		if loads[i] > 0:
			apply_force(normals[i] * loads[i], contact[i] - global_position)
	drive(dt, normals)
	solver_us = Time.get_ticks_usec() - start_us
	if global_position.y < -20 or not linear_velocity.is_finite():
		reset(home)

func point_velocity(point: Vector3) -> Vector3:
	return linear_velocity + angular_velocity.cross(point - to_global(center_of_mass))

var shift_wait: = 0.0
var paint: = Color("df642c")
var tyre_grip: = 1.0
var engine_gain: = 1.0
const Profiles = preload("res://world/surfaces.gd")
var depth: = [0.0, 0.0, 0.0, 0.0]
var sink: = [0.0, 0.0, 0.0, 0.0]

func drive(dt: float, normals: Array):
	var speed: = linear_velocity.length()
	steer = move_toward(steer, - turn * 0.59 / (1 + speed * 0.07), dt * 1.8)
	var ratio: float = (3.9 if reverse else spec.gears[gear - 1]) * spec.final_drive * (spec.low_range if low else 1.0)
	var shaft: float = (spin[2] + spin[3]) * 0.5
	if awd: shaft = (shaft * 2 + spin[0] + spin[1]) * 0.25
	rpm = move_toward(rpm, clampf(absf(shaft) * ratio * 9.55, 800, 5600), dt * 8500)
	shift_wait -= dt
	if not reverse and shift_wait <= 0:
		var old: = gear
		if rpm > 4400 and speed > (gear * 2.5 if low else gear * 6.0) and gear < spec.gears.size(): gear += 1
		elif rpm < 1550 and gear > 1: gear -= 1
		if old != gear: shift_wait = 0.55
	var gas: = throttle if fuel > 0 and not park else 0.0

	var downhill: bool = linear_velocity.y < - 0.12 and loads.max() > 0
	var demand: = 0.65 * smoothstep(2.1, 3.6, speed) if descent and downhill and gas < 0.01 else 0.0
	assist_brake = move_toward(assist_brake, demand, dt * 2.8) if descent and gas < 0.01 else 0.0
	var power: float = spec.torque_at(minf(rpm, 5200)) * (1.0 - smoothstep(5200, 5600, rpm)) * ratio * gas * engine_gain * 0.84 * (0.3 if shift_wait > 0.43 else 1.0)
	fuel = maxf(0, fuel - dt * (0.00025 + power * absf(shaft) * 1.2e-07))
	var torque: float = power * (-1 if reverse else 1) / (4 if awd else 2)
	for i in 4:
		var driven: = awd or i >= 2
		var stopping: float = 2200 * maxf(brake, assist_brake) + (3200 if park and i >= 2 else 0)
		if driven and gas < 0.01: stopping += minf(140, ratio * 6)
		var input: float = torque if driven else 0.0
		slip[i] = 0.0
		if loads[i] <= 0:
			spin[i] = move_toward(clampf(spin[i] + input * dt / 2.2, -120, 120), 0, stopping * dt / 2.2)
			continue
		var normal: Vector3 = normals[i]
		var forward: = ( - global_basis.z).rotated(global_basis.y, steer if i < 2 else 0.0).slide(normal).normalized()
		var side: = forward.cross(normal)
		var velocity: = point_velocity(contact[i])
		var u: = forward.dot(velocity)
		var v: = side.dot(velocity)
		var profile: Array = Profiles.DATA[surface[i]]
		var grip: float = loads[i] * 0.96 * profile[0] * (tyre_grip if profile[2] > 0 else 1.0)
		var resistance: float = profile[1] + sink[i] * 0.42
		if depth[i] > 0:
			apply_central_force( - velocity.normalized() * minf(2800, depth[i] * velocity.length_squared() * 95))
		var force: = 0.0
		var radius: float = spec.radius


		var h: = dt / 6
		var lateral: = clampf( - v * 4300 * profile[3], - grip, grip)
		var limit: = sqrt(maxf(0, grip * grip - lateral * lateral))
		for step in 6:
			spin[i] = move_toward(spin[i] + input * h / 2.2, 0, stopping * h / 2.2)
			var delta_speed: float = spin[i] * radius - u
			var fx: = clampf(delta_speed / (h * radius * radius / 2.2 + 0.00016), - limit, limit)
			spin[i] = clampf(spin[i] - fx * radius * h / 2.2, -120, 120)
			force += fx / 6
		slip[i] = (spin[i] * radius - u) / maxf(0.5, maxf(absf(u), absf(spin[i] * radius)))
		force = clampf(force - tanh(u * 3) * loads[i] * resistance, - limit, limit)
		if brake > 0.95 or park:
			force = clampf( - u * 9500 + mass * 2.45 * forward.y, - limit, limit)
			spin[i] = move_toward(spin[i], 0, dt * 700)
		apply_force(forward * force + side * lateral, contact[i] - global_position)
	if locked:
		var correction: = clampf((spin[2] - spin[3]) * 0.5, -18, 18)
		spin[2] -= correction
		spin[3] += correction
	if anchor.is_finite():
		var line: = anchor - global_position
		if line.length() < 3 or line.length() > 30: anchor = Vector3.INF
		else: apply_central_force(line.normalized() * clampf(11500 - 2400 * linear_velocity.dot(line.normalized()), 0, 11500))
	apply_central_force( - linear_velocity * speed * 2.5)
