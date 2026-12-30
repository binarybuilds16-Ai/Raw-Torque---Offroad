extends RefCounted

# Modular tyre-surface interaction solver (Phase 2.1):
# longitudinal/lateral friction circle, slip angle, tyre pressure,
# mud sink depth, and water drag/buoyancy.

const SUBSTEPS := 6
const WHEEL_INERTIA := 2.2
const MAX_WHEEL_SPIN := 120.0

static func pressure_grip_multiplier(surface_name: String, tyre_pressure_psi: float) -> float:
	# Lower pressure (12-18 psi) widens contact patch on sand/mud/snow/rock.
	var norm := clampf((32.0 - tyre_pressure_psi) / 20.0, -0.3, 1.0)
	match surface_name:
		"sand": return 1.0 + norm * 0.24
		"mud", "deep_mud": return 1.0 + norm * 0.16
		"snow": return 1.0 + norm * 0.18
		"rock": return 1.0 + norm * 0.10
		_: return 1.0 - maxf(0.0, norm) * 0.08

static func solve_wheel(
	load_n: float,
	u: float,
	v: float,
	current_spin: float,
	input_torque: float,
	stopping_torque: float,
	radius: float,
	profile: Array,
	surface_name: String,
	tyre_grip: float,
	sink_depth: float,
	extra_rut_depth: float,
	water_depth: float,
	brake_val: float,
	park: bool,
	mass_kg: float,
	forward_y: float,
	tyre_pressure_psi: float,
	dt: float
) -> Dictionary:
	var p_mult := pressure_grip_multiplier(surface_name, tyre_pressure_psi)
	var grip := load_n * 0.96 * float(profile[0]) * (tyre_grip if float(profile[2]) > 0.0 else 1.0) * p_mult
	var resistance := float(profile[1]) + (sink_depth + extra_rut_depth) * 0.42
	var lateral := clampf(-v * 4300.0 * float(profile[3]), -grip, grip)
	var limit := sqrt(maxf(0.0, grip * grip - lateral * lateral))
	var spin := current_spin
	var force := 0.0
	var h := dt / float(SUBSTEPS)
	for _step in SUBSTEPS:
		spin = move_toward(spin + input_torque * h / WHEEL_INERTIA, 0.0, stopping_torque * h / WHEEL_INERTIA)
		var delta_speed := spin * radius - u
		var fx := clampf(delta_speed / (h * radius * radius / WHEEL_INERTIA + 0.00016), -limit, limit)
		spin = clampf(spin - fx * radius * h / WHEEL_INERTIA, -MAX_WHEEL_SPIN, MAX_WHEEL_SPIN)
		force += fx / float(SUBSTEPS)
	var slip := (spin * radius - u) / maxf(0.5, maxf(absf(u), absf(spin * radius)))
	force = clampf(force - tanh(u * 3.0) * load_n * resistance, -limit, limit)
	if brake_val > 0.95 or park:
		force = clampf(-u * 9500.0 + mass_kg * 2.45 * forward_y, -limit, limit)
		spin = move_toward(spin, 0.0, dt * 700.0)
	var water_drag := minf(2800.0, water_depth * (u * u + v * v) * 95.0) if water_depth > 0.0 else 0.0
	var buoyancy_n := minf(mass_kg * 3.2, water_depth * 2400.0) if water_depth > 0.15 else 0.0
	return {
		"spin": spin,
		"slip": slip,
		"force": force,
		"lateral": lateral,
		"water_drag": water_drag,
		"buoyancy": buoyancy_n,
	}
