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

# One part per slot. Use the catalog as the only source of prices and modifiers.
const SLOTS := ["wheels", "suspension", "engine", "transmission", "protection", "recovery", "lighting"]
const OPTIONS := [["tyre_at","tyre_mt"], ["lift_2","damper_hd"], ["ecu_torque","turbo_kit"],
	["crawler_box","highway_gears"], ["skid_plate","steel_bumper"], ["winch_hd"], ["light_bar"]]

static func part(slot: String, id: String) -> Dictionary:
	if slot not in SLOTS or id not in OPTIONS[SLOTS.find(slot)]: return {}
	for item in CATEGORIES[slot]:
		if item.id == id: return item
	return {}

static func equip(career, slot: String, id: String) -> String:
	var p: Dictionary = career.save.data.duplicate(true)
	var key := str(p.vehicle)
	if slot not in SLOTS: return "Unknown part"
	var item := part(slot, id)
	if id != "" and item.is_empty(): return "Unknown part"
	var kit: Dictionary = p.parts.get(key, {"owned": [], "fitted": {}})
	if id == "":
		kit.fitted.erase(slot)
	else:
		if id not in kit.owned:
			if p.credits < item.cost: return "Need %d more coins" % (item.cost - p.credits)
			p.credits -= item.cost
			kit.owned.append(id)
		kit.fitted[slot] = id
	p.parts[key] = kit
	if not career.commit(p): return "Save failed"
	career.record_ok = false
	return "Stock restored" if id == "" else item.name + " fitted"

static func valid_kit(kit) -> bool:
	if typeof(kit) != TYPE_DICTIONARY or kit.size() != 2: return false
	if typeof(kit.get("owned")) != TYPE_ARRAY or typeof(kit.get("fitted")) != TYPE_DICTIONARY: return false
	var seen := {}
	for id in kit.owned:
		if typeof(id) != TYPE_STRING or seen.has(id): return false
		if not OPTIONS.any(func(options): return id in options): return false
		seen[id] = true
	for slot in kit.fitted:
		var id = kit.fitted[slot]
		if not seen.has(id) or part(slot,id).is_empty(): return false
	return true

static func apply_vehicle(car, p: Dictionary, cargo: bool) -> void:
	var fitted: Dictionary = p.parts.get(str(p.vehicle), {}).get("fitted", {})
	var mods := apply_upgrades(car.spec.mass_kg, 1.16 if p.tyres and not fitted.has("wheels") else 1.0,
		1.16 if p.tune and not fitted.has("engine") else 1.0, fitted.values())
	car.mass = mods.mass_kg + (100 if cargo else 0) + (18 if p.rack or (cargo and p.vehicle == 0) else 0)
	car.engine_gain = mods.torque_gain
	car.tyre_grip = mods.grip
	car.fuel_mult = mods.fuel_mult
	car.impact_mult = mods.damage_mult
	for slot in fitted:
		var item := part(slot, fitted[slot])
		car.spec.rest += item.get("rest_bonus",0.)
		car.spec.spring *= item.get("spring_mult",1.)
		car.spec.damper *= item.get("damper_mult",1.)
		car.spec.winch_rating *= item.get("winch_mult",1.)
		car.spec.low_range *= item.get("low_range_mult",1.)
		car.spec.final_drive /= item.get("top_speed_mult",1.)
		car.center_of_mass.y += item.get("stability_penalty",0.)
