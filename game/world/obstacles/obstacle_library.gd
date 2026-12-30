extends RefCounted

# Reusable off-road obstacle library (Phase 4).
# Every entry defines dimensions, surface, collision type, and validated difficulty rating (1..5).

const LIBRARY := {
	"rock_garden": {"label": "Rock Garden", "surface": "rock", "difficulty": 4, "length_m": 18.0, "width_m": 6.5, "height_m": 0.65, "collision": "box_cluster"},
	"fallen_logs": {"label": "Fallen Logs", "surface": "dirt", "difficulty": 2, "length_m": 10.0, "width_m": 5.5, "height_m": 0.42, "collision": "cylinder_array"},
	"deep_ruts": {"label": "Deep Ruts", "surface": "deep_mud", "difficulty": 4, "length_m": 24.0, "width_m": 4.8, "height_m": -0.35, "collision": "height_cut"},
	"boulder_field": {"label": "Boulder Field", "surface": "rock", "difficulty": 5, "length_m": 26.0, "width_m": 9.0, "height_m": 1.15, "collision": "box_cluster"},
	"steep_incline": {"label": "Steep Incline", "surface": "gravel", "difficulty": 3, "length_m": 22.0, "width_m": 5.5, "height_m": 6.5, "collision": "ramp"},
	"side_slope": {"label": "Side Slope", "surface": "dirt", "difficulty": 3, "length_m": 16.0, "width_m": 6.0, "height_m": 1.8, "collision": "cambered_plane"},
	"potholes": {"label": "Pothole Strip", "surface": "mud", "difficulty": 2, "length_m": 20.0, "width_m": 5.2, "height_m": -0.22, "collision": "height_cut"},
	"narrow_bridge": {"label": "Narrow Timber Bridge", "surface": "dirt", "difficulty": 3, "length_m": 26.0, "width_m": 3.4, "height_m": 0.25, "collision": "deck"},
	"rocky_riverbed": {"label": "Rocky Riverbed", "surface": "water", "difficulty": 4, "length_m": 20.0, "width_m": 12.0, "height_m": -0.45, "collision": "box_cluster"},
	"articulation_ramps": {"label": "Articulation Ramps", "surface": "rock", "difficulty": 3, "length_m": 14.0, "width_m": 5.0, "height_m": 0.58, "collision": "alternating_ramp"},
	"damaged_road": {"label": "Damaged Asphalt", "surface": "asphalt", "difficulty": 2, "length_m": 28.0, "width_m": 6.0, "height_m": -0.18, "collision": "height_cut"},
	"ice_patch": {"label": "Black Ice Sheet", "surface": "ice", "difficulty": 4, "length_m": 18.0, "width_m": 6.5, "height_m": 0.02, "collision": "flat_patch"},
	"sand_dunes": {"label": "Soft Sand Dunes", "surface": "sand", "difficulty": 3, "length_m": 32.0, "width_m": 14.0, "height_m": 3.4, "collision": "dune_wave"},
	"quarry_obstacles": {"label": "Quarry Steps", "surface": "rock", "difficulty": 5, "length_m": 24.0, "width_m": 7.5, "height_m": 0.85, "collision": "stepped_slab"},
}

static func valid() -> bool:
	var surfaces = preload("res://world/surfaces.gd").DATA
	for id in LIBRARY:
		var o: Dictionary = LIBRARY[id]
		if not o.has("surface") or o.surface not in surfaces: return false
		var d: int = int(o.get("difficulty", 0))
		if d < 1 or d > 5: return false
		if float(o.get("length_m", 0.0)) <= 0.0 or float(o.get("width_m", 0.0)) <= 0.0: return false
	return true

static func by_difficulty(min_diff: int, max_diff: int) -> Array[String]:
	var out: Array[String] = []
	for id in LIBRARY:
		var d: int = int(LIBRARY[id].difficulty)
		if d >= min_diff and d <= max_diff:
			out.append(id)
	return out
