extends RefCounted

# Modular engine simulation (Phase 2.1): torque curve, RPM inertia, rev limiter,
# engine braking and load-dependent fuel consumption.

const IDLE_RPM := 800.0
const REDLINE_RPM := 5200.0
const CUTOFF_RPM := 5600.0
const RPM_SLEW := 8500.0

static func update_rpm(current_rpm: float, shaft_rad_s: float, total_ratio: float, dt: float) -> float:
	var target := clampf(absf(shaft_rad_s) * total_ratio * 9.55, IDLE_RPM, CUTOFF_RPM)
	return move_toward(current_rpm, target, dt * RPM_SLEW)

static func compute_output_torque(
	spec,
	rpm: float,
	total_ratio: float,
	gas: float,
	engine_gain: float,
	shift_cut: bool,
	health_factor: float = 1.0
) -> float:
	var limiter := 1.0 - smoothstep(REDLINE_RPM, CUTOFF_RPM, rpm)
	var base := float(spec.torque_at(minf(rpm, REDLINE_RPM)))
	var cut := 0.3 if shift_cut else 1.0
	return base * limiter * total_ratio * gas * engine_gain * 0.84 * cut * clampf(health_factor, 0.35, 1.0)

static func engine_braking_torque(total_ratio: float) -> float:
	return minf(140.0, total_ratio * 6.0)

static func consume_fuel(fuel: float, power: float, shaft_rad_s: float, dt: float, simulation_mode: bool = false, cargo_ratio: float = 0.0) -> float:
	var load_mult := (1.25 + cargo_ratio * 0.45) if simulation_mode else 1.0
	var burn := dt * (0.00025 + power * absf(shaft_rad_s) * 1.2e-07) * load_mult
	return maxf(0.0, fuel - burn)
