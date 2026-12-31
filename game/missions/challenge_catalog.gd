extends RefCounted

# Raw Torque 2.0 Challenge Catalog (Phases 7 & 10).
# Contains the 10 vertical slice challenges and a validated 100-challenge catalog
# matching the exact distribution:
#   technical_trails: 20, rock_crawling: 15, cargo_delivery: 15,
#   hill_climbing: 10, recovery: 10, time_trials: 10,
#   water_crossings: 10, survival_expeditions: 10 (total = 100).

const Jobs = preload("res://core/jobs.gd")

const VERTICAL_SLICE_10 := [
	{"id": "vs_01_first_tracks", "name": "First Tracks", "category": "technical_trails", "difficulty": 1, "gates": ["Fork", "Ford"], "credits": 250, "xp": 80, "reputation": 25, "region": "mossgate", "allow_recovery": true},
	{"id": "vs_02_timber_run", "name": "Timber Run", "category": "technical_trails", "difficulty": 2, "gates": ["Fork", "Timber", "Lookout"], "credits": 300, "xp": 100, "reputation": 35, "region": "mossgate", "allow_recovery": true},
	{"id": "vs_03_broken_crossing", "name": "Broken Crossing", "category": "water_crossings", "difficulty": 2, "gates": ["Fork", "Bridge", "Spur"], "credits": 300, "xp": 100, "reputation": 35, "region": "mossgate", "allow_recovery": true},
	{"id": "vs_04_into_the_mire", "name": "Into the Mire", "category": "technical_trails", "difficulty": 3, "gates": ["Ford", "Mud", "Ridge"], "credits": 350, "xp": 120, "reputation": 45, "region": "mossgate", "allow_recovery": true},
	{"id": "vs_05_boulder_pass", "name": "Boulder Pass", "category": "rock_crawling", "difficulty": 4, "gates": ["Mud", "Ridge", "Quarry"], "credits": 420, "xp": 140, "reputation": 55, "region": "mossgate", "allow_recovery": true},
	{"id": "vs_06_river_escape", "name": "River Escape", "category": "water_crossings", "difficulty": 3, "gates": ["Fork", "Ford", "Bridge", "Lookout"], "credits": 380, "xp": 130, "reputation": 50, "region": "mossgate", "allow_recovery": true},
	{"id": "vs_07_summit_assault", "name": "Summit Assault", "category": "hill_climbing", "difficulty": 4, "gates": ["Ridge", "Lookout", "Saddle", "Summit"], "credits": 500, "xp": 170, "reputation": 70, "region": "mossgate", "allow_recovery": true},
	{"id": "vs_08_lost_expedition", "name": "Lost Expedition", "category": "recovery", "difficulty": 4, "gates": ["Lookout", "Timber", "Pines", "Saddle"], "credits": 480, "xp": 160, "reputation": 65, "region": "mossgate", "allow_recovery": false},
	{"id": "vs_09_logging_contract", "name": "Logging Contract", "category": "cargo_delivery", "difficulty": 3, "gates": ["Fork", "Ridge", "Lookout", "Timber"], "credits": 450, "xp": 150, "reputation": 60, "region": "mossgate", "allow_recovery": true},
	{"id": "vs_10_mossgate_endurance", "name": "Mossgate Endurance", "category": "survival_expeditions", "difficulty": 5, "gates": ["Fork", "Ford", "Mud", "Ridge", "Lookout", "Timber", "Quarry", "Saddle", "Summit"], "credits": 750, "xp": 260, "reputation": 110, "region": "mossgate", "allow_recovery": false},
]

const DISTRIBUTION := {
	"technical_trails": 20,
	"rock_crawling": 15,
	"cargo_delivery": 15,
	"hill_climbing": 10,
	"recovery": 10,
	"time_trials": 10,
	"water_crossings": 10,
	"survival_expeditions": 10,
}

const ROUTE_TEMPLATES := {
	"technical_trails": [["Fork", "Mud", "Ridge"], ["Fork", "Bridge", "Spur", "Ridge"], ["Lookout", "Timber", "Pines"], ["Dunes", "Bowl", "Salt"]],
	"rock_crawling": [["Mud", "Ridge", "Quarry"], ["Quarry", "Saddle", "Summit"], ["Spur", "Ridge", "Quarry"]],
	"cargo_delivery": [["Fork", "Ridge", "Lookout"], ["Garage", "Fork", "Timber"], ["Lookout", "Timber", "Quarry"]],
	"hill_climbing": [["Mud", "Ridge", "Lookout"], ["Lookout", "Saddle", "Summit"], ["Timber", "Pines", "Saddle", "Summit"]],
	"recovery": [["Fork", "Ford", "Mud"], ["Lookout", "Timber", "Pines"], ["Dunes", "Bowl", "Salt"]],
	"time_trials": [["Fork", "Bridge", "Spur", "Ridge", "Lookout"], ["Dunes", "Bowl", "Salt"], ["Garage", "Fork", "Lookout"]],
	"water_crossings": [["Fork", "Ford", "Mud"], ["Fork", "Bridge", "Ford", "Lookout"], ["Garage", "Ford", "Bridge"]],
	"survival_expeditions": [["Fork", "Ford", "Mud", "Ridge", "Lookout", "Saddle", "Summit"], ["Dunes", "Bowl", "Salt", "Garage", "Lookout"]],
}

const CATEGORY_LABELS := {
	"technical_trails": "Trail Run",
	"rock_crawling": "Rock Crawl",
	"cargo_delivery": "Cargo Haul",
	"hill_climbing": "Hill Climb",
	"recovery": "Recovery Op",
	"time_trials": "Time Trial",
	"water_crossings": "Ford Crossing",
	"survival_expeditions": "Expedition",
}

const REGIONS := ["mossgate", "highland_pass", "salt_basin", "timber_ridge", "quarry_basin", "arctic_peaks"]

static func build_catalog() -> Array[Dictionary]:
	var catalog: Array[Dictionary] = []
	for cat in DISTRIBUTION:
		var count: int = DISTRIBUTION[cat]
		var templates: Array = ROUTE_TEMPLATES[cat]
		var label: String = CATEGORY_LABELS[cat]
		for i in count:
			var difficulty := 1 + int(floor(float(i) / maxf(1.0, float(count)) * 5.0))
			var gates: Array = templates[i % templates.size()].duplicate()
			var region: String = REGIONS[i % REGIONS.size()]
			catalog.append({
				"id": "%s_%02d" % [cat, i + 1],
				"name": "%s #%02d" % [label, i + 1],
				"category": cat,
				"difficulty": clampi(difficulty, 1, 5),
				"region": region,
				"gates": gates,
				"credits": 220 + difficulty * 95 + (i % 3) * 35,
				"xp": 75 + difficulty * 35,
				"reputation": 20 + difficulty * 18,
				"allow_recovery": cat not in ["survival_expeditions", "recovery"],
				"min_level": clampi(1 + (difficulty - 1) * 10, 1, 60),
			})
	return catalog

static func generate_procedural(seed_val: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cats := DISTRIBUTION.keys()
	var cat: String = cats[rng.randi_range(0, cats.size() - 1)]
	var templates: Array = ROUTE_TEMPLATES[cat]
	var difficulty := rng.randi_range(1, 5)
	return {
		"id": "proc_%d" % abs(seed_val),
		"name": "Dynamic %s" % CATEGORY_LABELS[cat],
		"category": cat,
		"difficulty": difficulty,
		"region": REGIONS[rng.randi_range(0, REGIONS.size() - 1)],
		"gates": templates[rng.randi_range(0, templates.size() - 1)].duplicate(),
		"credits": 200 + difficulty * 110,
		"xp": 60 + difficulty * 40,
		"reputation": 15 + difficulty * 20,
		"allow_recovery": true,
		"procedural": true,
	}

static func valid() -> bool:
	var catalog := build_catalog()
	if catalog.size() != 100: return false
	var seen := {}
	for entry in VERTICAL_SLICE_10:
		for g in entry.gates:
			if g not in Jobs.PADS: return false
	for entry in catalog:
		if seen.has(entry.id): return false
		seen[entry.id] = true
		if entry.credits <= 0 or entry.xp <= 0 or entry.gates.is_empty(): return false
		for g in entry.gates:
			if g not in Jobs.PADS: return false
	return true

static func route(id: String) -> Dictionary:
	if Jobs.ROUTES.has(id): return Jobs.ROUTES[id]
	for entry in VERTICAL_SLICE_10:
		if entry.id == id: return entry
	return {}

static func cargo(id: String) -> bool:
	return id == "haul" or route(id).get("category", "") == "cargo_delivery"

static func unload(id: String, gate: String) -> bool:
	return cargo(id) and gate == route(id).gates.back()
