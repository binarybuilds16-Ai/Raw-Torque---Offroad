extends RefCounted

# Comprehensive garage customization catalog with meaningful trade-offs (Phase 9).

const CATEGORIES := {
	"appearance": ["Paint", "Decals", "Liveries"],
	"wheels": [
		{"id": "rim_steel", "name": "Steel Beadlock", "cost": 180, "grip": 1.0, "mass_kg": 18.0, "fuel_mult": 1.01},
		{"id": "tyre_at", "name": "All-Terrain 33\"", "cost": 260, "grip": 1.10, "mass_kg": 24.0, "fuel_mult": 1.03},
		{"id": "tyre_mt", "name": "Mud-Terrain 35\"", "cost": 420, "grip": 1.22, "mass_kg": 38.0, "fuel_mult": 1.08},
	],
	"suspension": [
		{"id": "lift_2", "name": "2\" Trail Lift", "cost": 320, "rest_bonus": 0.05, "spring_mult": 1.08, "stability_penalty": 0.04},
		{"id": "lift_4", "name": "4\" Rock Lift", "cost": 540, "rest_bonus": 0.10, "spring_mult": 1.16, "stability_penalty": 0.09},
		{"id": "damper_hd", "name": "HD Coilovers", "cost": 480, "damper_mult": 1.25, "mass_kg": 14.0},
	],
	"engine": [
		{"id": "ecu_torque", "name": "Low-End Torque Tune", "cost": 380, "torque_mult": 1.14, "fuel_mult": 1.06},
		{"id": "turbo_kit", "name": "Trail Turbo Kit", "cost": 680, "torque_mult": 1.26, "fuel_mult": 1.14},
	],
	"transmission": [
		{"id": "crawler_box", "name": "Crawler Transfer Case", "cost": 450, "low_range_mult": 1.22, "top_speed_mult": 0.94},
		{"id": "highway_gears", "name": "Tall Final Drive", "cost": 390, "low_range_mult": 0.92, "top_speed_mult": 1.12},
	],
	"drivetrain": [
		{"id": "locker_front", "name": "Front E-Locker", "cost": 420, "unlocks": "front_lock"},
		{"id": "locker_center", "name": "Center Diff Lock", "cost": 360, "unlocks": "center_lock"},
	],
	"recovery": [
		{"id": "winch_hd", "name": "12,000 lb Winch", "cost": 340, "winch_mult": 1.45, "mass_kg": 34.0},
		{"id": "tow_package", "name": "Heavy Tow Hitch", "cost": 290, "mass_kg": 26.0, "cargo_stability": 1.15},
	],
	"protection": [
		{"id": "skid_plate", "name": "Steel Skid Plates", "cost": 240, "damage_mult": 0.72, "mass_kg": 42.0},
		{"id": "steel_bumper", "name": "Armoured Bumper", "cost": 310, "damage_mult": 0.65, "mass_kg": 48.0},
	],
	"expedition": [
		{"id": "snorkel", "name": "Raised Snorkel", "cost": 220, "water_depth_bonus": 0.35},
		{"id": "aux_tank", "name": "Auxiliary Fuel Tank", "cost": 360, "fuel_bonus": 35.0, "mass_kg": 32.0},
		{"id": "roof_rack", "name": "Expedition Rack", "cost": 180, "cargo_bonus": 1.0, "mass_kg": 18.0},
	],
	"lighting": [
		{"id": "light_bar", "name": "LED Roof Bar", "cost": 210, "beam_range_bonus": 18.0},
		{"id": "fog_pods", "name": "Amber Fog Pods", "cost": 160, "fog_penetration": 1.3},
	],
}

static func category_count() -> int:
	return CATEGORIES.size()

static func apply_upgrades(base_mass: float, base_grip: float, base_torque: float, owned_ids: Array) -> Dictionary:
	var out := {"mass_kg": base_mass, "grip": base_grip, "torque_gain": base_torque, "fuel_mult": 1.0, "damage_mult": 1.0}
	for cat in CATEGORIES:
		var list = CATEGORIES[cat]
		for entry in list:
			if typeof(entry) != TYPE_DICTIONARY: continue
			if entry.id not in owned_ids: continue
			out.mass_kg += float(entry.get("mass_kg", 0.0))
			out.grip *= float(entry.get("grip", 1.0))
			out.torque_gain *= float(entry.get("torque_mult", 1.0))
			out.fuel_mult *= float(entry.get("fuel_mult", 1.0))
			out.damage_mult *= float(entry.get("damage_mult", 1.0))
	return out
