extends Camera3D
var car
var yaw: = 0.48
var pitch: = 0.168
var distance: = 6.8
var boom: = 6.8
var delay: = 0.0
var stable := false
var hood: = false
var follow_rate: = 3.4
var query: = PhysicsShapeQueryParameters3D.new()
var inspection: = false
var sensitivity: = 1.0
var target: = Vector3.ZERO
var shape: = SphereShape3D.new()

func _ready():
	fov = 57
	near = 0.07
	query.shape = shape
	query.collision_mask = 1
	shape.radius = 0.22
	snap()
	yaw = 0.685
	_physics_process(0.016)

func snap():
	yaw = car.rotation.y
	target = car.global_position + Vector3.UP
	boom = distance
	global_position = target + Vector3(0, 2, 6)
	look_at(target)

func orbit(motion: Vector2):
	if hood: return
	yaw -= motion.x * 0.006 * sensitivity
	pitch = clampf(pitch + motion.y * 0.005 * sensitivity, -0.12, 1.15)
	delay = 3.0

func zoom(factor: float):
	if hood: return
	distance = clampf(distance * factor, 3.5, 11)

func _physics_process(dt):
	if hood:
		var eye: Vector3 = car.to_global([Vector3(0, 1.09, -1.24), Vector3(0, 1.12, -1.14), Vector3(0, 0.97, - 0.76), Vector3(0, 0.87, - 0.801)][car.model])
		global_transform = Transform3D(car.global_basis, eye)
		rotate_object_local(Vector3.RIGHT, - 0.17)
		if stable: rotation.z = 0.
		else: rotate_object_local(Vector3.BACK, - clampf(car.rotation.z * 0.4, - 0.19, 0.19))
		return
	delay -= dt
	if delay <= 0 and car.linear_velocity.length() > 0.8 and not inspection:
		yaw = lerp_angle(yaw, car.rotation.y, 1 - exp( - dt * follow_rate))
	var focus: Vector3 = car.global_position + Vector3.UP * 0.94 + car.linear_velocity.limit_length(10) * (0. if stable else .12)
	if inspection: focus = car.to_global(Vector3(car.spec.track * 0.5, -0.18, car.spec.wheelbase * 0.5))
	target = target.lerp(focus, 1 - exp( - dt * 14))
	var arm: = Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var goal: = distance * 0.36 if inspection else distance
	query.transform = Transform3D(Basis.IDENTITY, target)
	query.motion = arm * goal
	query.collision_mask = 1
	var fraction: = get_world_3d().direct_space_state.cast_motion(query)[0]
	var safe: = maxf(0.15, goal * fraction - 0.08)
	boom = minf(safe, lerpf(boom, safe, 1 - exp( - dt * 5)))
	global_position = target + arm * boom
	look_at(target, Vector3.UP)
	if not stable: rotate_object_local(Vector3.BACK, clampf(car.rotation.z * 0.15, -0.09, 0.09))
