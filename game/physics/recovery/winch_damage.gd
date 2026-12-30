extends RefCounted

# Modular winch, mechanical component damage and difficulty preset helper (Phase 2.2).

const WINCH_MAX_FORCE := 11500.0
const WINCH_MIN_DIST := 3.0
const WINCH_MAX_DIST := 30.0

static func find_anchor(origin: Vector3, anchors: Array, max_distance: float = WINCH_MAX_DIST) -> Vector3:
	var best_dist := max_distance
	var best := Vector3.INF
	for p in anchors:
		var gap := origin.distance_to(p)
		if gap > WINCH_MIN_DIST and gap < best_dist:
			best_dist = gap
			best = p
	return best

static func winch_force(origin: Vector3, anchor: Vector3, velocity: Vector3, rating_mult: float = 1.0) -> Vector3:
	if not anchor.is_finite(): return Vector3.ZERO
	var line := anchor - origin
	var dist := line.length()
	if dist < WINCH_MIN_DIST or dist > WINCH_MAX_DIST: return Vector3.ZERO
	var dir := line / dist
	var max_f := WINCH_MAX_FORCE * maxf(0.5, rating_mult)
	return dir * clampf(max_f - 2400.0 * velocity.dot(dir), 0.0, max_f)

static func apply_impact_damage(components: Dictionary, delta_speed: float, simulation_mode: bool) -> Dictionary:
	var mult := 1.35 if simulation_mode else 0.7
	var amt := maxf(0.0, delta_speed) * mult
	components.hull = minf(100.0, float(components.get("hull", 0.0)) + amt)
	components.suspension = minf(100.0, float(components.get("suspension", 0.0)) + amt * 0.65)
	components.transmission = minf(100.0, float(components.get("transmission", 0.0)) + amt * 0.35)
	components.engine = minf(100.0, float(components.get("engine", 0.0)) + amt * 0.25)
	return components

static func default_components() -> Dictionary:
	return {"hull": 0.0, "engine": 0.0, "transmission": 0.0, "suspension": 0.0}

static func health_factor(components: Dictionary, part: String) -> float:
	var dmg := float(components.get(part, 0.0))
	return clampf(1.0 - dmg * 0.006, 0.35, 1.0)

static func difficulty_config(simulation_mode: bool) -> Dictionary:
	if simulation_mode:
		return {
			"name": "Simulation",
			"manual_shift_allowed": true,
			"steering_assist": false,
			"mechanical_damage": true,
			"restricted_recovery": true,
			"load_fuel_burn": true,
		}
	return {
		"name": "Casual",
		"manual_shift_allowed": false,
		"steering_assist": true,
		"mechanical_damage": false,
		"restricted_recovery": false,
		"load_fuel_burn": false,
	}
