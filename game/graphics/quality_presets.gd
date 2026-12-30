extends RefCounted

# Centralized 7-mode graphics preset definitions (Phase 6).
# Mode 0 = Auto (adaptive frame-time governor selects from manual tiers 1..6).
# Physics, collision, and mission requirements MUST stay identical across all modes.

const NAMES := ["Auto", "Potato", "Ultra Low", "Low", "Medium", "High", "Ultra"]

const PRESETS := [
	{"name": "Potato",    "scale": 0.50, "target_fps": 30, "shadows": false, "shadow_dist": 0,  "far": 260, "verge_ratio": 0.00, "tree_lod": 46,  "tree_far": 115, "detail": false, "film": false, "reflections": false},
	{"name": "Ultra Low", "scale": 0.60, "target_fps": 30, "shadows": false, "shadow_dist": 28, "far": 340, "verge_ratio": 0.00, "tree_lod": 66,  "tree_far": 155, "detail": false, "film": false, "reflections": false},
	{"name": "Low",       "scale": 0.75, "target_fps": 30, "shadows": true,  "shadow_dist": 41, "far": 520, "verge_ratio": 0.35, "tree_lod": 78,  "tree_far": 195, "detail": false, "film": false, "reflections": false},
	{"name": "Medium",    "scale": 0.90, "target_fps": 60, "shadows": true,  "shadow_dist": 54, "far": 640, "verge_ratio": 0.62, "tree_lod": 90,  "tree_far": 235, "detail": true,  "film": true,  "reflections": false},
	{"name": "High",      "scale": 1.00, "target_fps": 60, "shadows": true,  "shadow_dist": 67, "far": 700, "verge_ratio": 0.85, "tree_lod": 102, "tree_far": 275, "detail": true,  "film": true,  "reflections": true},
	{"name": "Ultra",     "scale": 1.00, "target_fps": 60, "shadows": true,  "shadow_dist": 85, "far": 820, "verge_ratio": 1.00, "tree_lod": 120, "tree_far": 320, "detail": true,  "film": true,  "reflections": true},
]

static func for_tier(tier: int) -> Dictionary:
	return PRESETS[clampi(tier - 1, 0, PRESETS.size() - 1)]

static func valid() -> bool:
	return NAMES.size() == 7 and PRESETS.size() == 6
