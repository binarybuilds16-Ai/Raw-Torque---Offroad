extends RefCounted

# Modular suspension solver supporting independent and solid-axle layouts
# across variable wheel counts (4x4, 6x6, etc.).

const MAX_TRAVEL := 0.2
const MAX_LOAD := 15500.0
const BUMP_STOP_START := 0.17
const BUMP_STOP_STIFFNESS := 100000.0

static func build_mounts(spec) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var count: int = int(spec.wheel_count) if "wheel_count" in spec else 4
	var half_track: float = spec.track * 0.5
	var half_base: float = spec.wheelbase * 0.5
	if count == 6:
		var mid_z: float = half_base * 0.22
		for z in [-half_base, mid_z, half_base]:
			for x in [-half_track, half_track]:
				out.append(Vector3(x, 0.0, z))
	else:
		for z in [-half_base, half_base]:
			for x in [-half_track, half_track]:
				out.append(Vector3(x, 0.0, z))
	return out

static func compute_load(travel: float, compression_speed: float, spring_rate: float, damper_rate: float, health_factor: float = 1.0) -> float:
	var eff_damper := damper_rate * clampf(health_factor, 0.45, 1.0)
	var bump := maxf(0.0, travel - BUMP_STOP_START) * BUMP_STOP_STIFFNESS
	return clampf(travel * spring_rate + eff_damper * compression_speed + bump, 0.0, MAX_LOAD)

static func apply_anti_roll(loads: Array, travel: Array, wheel_count: int, solid_axle: bool = false) -> void:
	var stiffness := 3400.0 if solid_axle else 2500.0
	var idx := 2
	while idx + 1 < wheel_count:
		if minf(loads[idx], loads[idx + 1]) > 0.0:
			var lo_a := minf(loads[idx], MAX_LOAD - loads[idx + 1])
			var lo_b := minf(loads[idx + 1], MAX_LOAD - loads[idx])
			var transfer := clampf((travel[idx] - travel[idx + 1]) * stiffness, -lo_a, lo_b)
			loads[idx] += transfer
			loads[idx + 1] -= transfer
		idx += 2
