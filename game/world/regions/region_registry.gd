extends RefCounted

# Phase 11 — The Wild Frontier regional world expansion.
# Defines all 8 interconnected regions with validated bidirectional connectivity,
# primary gameplay focus, landmarks, recovery hubs, and unlock progression.

const REGIONS := {
	"mossgate_forest": {
		"name": "Mossgate Forest",
		"environment": "Temperate woodland",
		"gameplay": "Beginner exploration",
		"connections": ["iron_ridge", "frontier_village", "riverbend_valley"],
		"difficulty": 1,
		"min_level": 1,
		"dominant_surface": "dirt",
		"landmarks": ["Main Garage", "Timber Bridge", "Summit Lookout", "Logging Camp"],
		"recovery_points": ["Main Garage", "Fuel Station", "Forest Junction"],
		"default_weather": "clear",
		"target_km2": 1.0,
	},
	"iron_ridge": {
		"name": "Iron Ridge",
		"environment": "Mountains",
		"gameplay": "Technical climbing",
		"connections": ["frostpeak", "stonefall_quarry", "mossgate_forest"],
		"difficulty": 3,
		"min_level": 11,
		"dominant_surface": "rock",
		"landmarks": ["Eagle Pass", "Ridge Relay", "Switchback Ledge"],
		"recovery_points": ["Base Camp", "Relay Outpost"],
		"default_weather": "fog",
		"target_km2": 1.8,
	},
	"stonefall_quarry": {
		"name": "Stonefall Quarry",
		"environment": "Rocky industrial terrain",
		"gameplay": "Articulation and crawling",
		"connections": ["iron_ridge", "frontier_village"],
		"difficulty": 4,
		"min_level": 21,
		"dominant_surface": "rock",
		"landmarks": ["Crusher Pit", "Granite Terraces", "Haul Ramp"],
		"recovery_points": ["Quarry Gate", "Service Yard"],
		"default_weather": "clear",
		"target_km2": 1.5,
	},
	"riverbend_valley": {
		"name": "Riverbend Valley",
		"environment": "Rivers and wetlands",
		"gameplay": "Water crossings",
		"connections": ["mossgate_forest", "mud_basin"],
		"difficulty": 2,
		"min_level": 11,
		"dominant_surface": "water",
		"landmarks": ["Twin Fords", "Old Mill", "Gravel Bar"],
		"recovery_points": ["Riverbank Depot", "Mill Yard"],
		"default_weather": "rain",
		"target_km2": 1.6,
	},
	"mud_basin": {
		"name": "Mud Basin",
		"environment": "Swamps",
		"gameplay": "Recovery and deep mud",
		"connections": ["riverbend_valley", "redstone_canyon"],
		"difficulty": 4,
		"min_level": 21,
		"dominant_surface": "deep_mud",
		"landmarks": ["Sunken Causeway", "Cypress Sink", "Peat Flats"],
		"recovery_points": ["Dry Mound Station", "Winch Post Hub"],
		"default_weather": "rain",
		"target_km2": 1.4,
	},
	"redstone_canyon": {
		"name": "Redstone Canyon",
		"environment": "Desert",
		"gameplay": "Dunes and navigation",
		"connections": ["frontier_village", "mud_basin"],
		"difficulty": 3,
		"min_level": 31,
		"dominant_surface": "sand",
		"landmarks": ["Salt Basin", "Red Arch", "Dune Bowl"],
		"recovery_points": ["Canyon Outpost", "Oasis Stop"],
		"default_weather": "clear",
		"target_km2": 2.2,
	},
	"frostpeak": {
		"name": "Frostpeak",
		"environment": "Snow and ice",
		"gameplay": "Extreme expeditions",
		"connections": ["iron_ridge"],
		"difficulty": 5,
		"min_level": 51,
		"dominant_surface": "snow",
		"landmarks": ["Glacier Ridge", "Ice Shelf", "Weather Summit"],
		"recovery_points": ["Alpine Shelter", "Snowcat Depot"],
		"default_weather": "snow",
		"target_km2": 2.0,
	},
	"frontier_village": {
		"name": "Frontier Village",
		"environment": "Rural settlements",
		"gameplay": "Career, trading and NPCs",
		"connections": ["stonefall_quarry", "mossgate_forest", "redstone_canyon"],
		"difficulty": 1,
		"min_level": 1,
		"dominant_surface": "asphalt",
		"landmarks": ["Village Square", "Cargo Hub", "Parts Market", "Service Bay"],
		"recovery_points": ["Service Bay", "Cargo Hub"],
		"default_weather": "clear",
		"target_km2": 0.8,
	},
}

static func total_target_km2() -> float:
	var sum := 0.0
	for id in REGIONS:
		sum += float(REGIONS[id].target_km2)
	return sum

static func valid() -> bool:
	if REGIONS.size() != 8: return false
	for id in REGIONS:
		var r: Dictionary = REGIONS[id]
		if r.connections.is_empty(): return false
		if r.landmarks.is_empty() or r.recovery_points.is_empty(): return false
		for neighbor in r.connections:
			if not REGIONS.has(neighbor): return false
			# Connectivity must be bidirectional.
			if id not in REGIONS[neighbor].connections: return false
	return true

static func unlocked_for_level(level: int) -> Array[String]:
	var out: Array[String] = []
	for id in REGIONS:
		if level >= int(REGIONS[id].min_level):
			out.append(id)
	return out
