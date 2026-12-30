extends RefCounted

# Predictive open-world spatial chunk streamer (Phase 8).
# Manages active, preloaded, and distant LOD rings around the vehicle with
# deterministic seeds, velocity lookahead, and memory-bounded eviction.

const CHUNK_SIZE := 80.0
const ACTIVE_RADIUS := 1       # 3x3 high-res collision chunks
const PRELOAD_RADIUS := 2      # 5x5 queued preload ring
const DISTANT_RADIUS := 3      # 7x7 low-detail scenery ring
const MAX_CACHED_CHUNKS := 64

const WORLD_STAGE_TARGETS := {
	"vertical_slice": {"min_km2": 0.5, "max_km2": 1.0},
	"alpha":          {"min_km2": 2.0, "max_km2": 4.0},
	"beta":           {"min_km2": 5.0, "max_km2": 9.0},
	"v2_0":           {"min_km2": 9.0, "max_km2": 16.0},
}

var world_seed: int = 713
var loaded: Dictionary = {} # Vector2i -> {"state": "active"|"preload"|"distant", "seed": int}
var load_queue: Array[Vector2i] = []

func chunk_coord(world_pos: Vector3) -> Vector2i:
	return Vector2i(floori(world_pos.x / CHUNK_SIZE), floori(world_pos.z / CHUNK_SIZE))

func chunk_seed(coord: Vector2i) -> int:
	return hash(Vector3i(coord.x, coord.y, world_seed))

func predict_center(world_pos: Vector3, velocity: Vector3, lookahead_s: float = 2.5) -> Vector2i:
	var predicted := world_pos + velocity * lookahead_s
	return chunk_coord(predicted)

func update(world_pos: Vector3, velocity: Vector3) -> Dictionary:
	var center := chunk_coord(world_pos)
	var predicted := predict_center(world_pos, velocity)
	var desired := {}
	var rings := [
		[DISTANT_RADIUS, "distant"],
		[PRELOAD_RADIUS, "preload"],
		[ACTIVE_RADIUS, "active"],
	]
	for ring in rings:
		var r: int = ring[0]
		var state: String = ring[1]
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				desired[center + Vector2i(dx, dz)] = state
	# Bias preload toward velocity lookahead target.
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var c := predicted + Vector2i(dx, dz)
			if not desired.has(c) or desired[c] == "distant":
				desired[c] = "preload"

	var to_load: Array[Vector2i] = []
	var to_unload: Array[Vector2i] = []
	for c in desired:
		if not loaded.has(c):
			loaded[c] = {"state": desired[c], "seed": chunk_seed(c)}
			to_load.append(c)
		else:
			loaded[c].state = desired[c]

	for c in loaded.keys():
		if not desired.has(c):
			to_unload.append(c)
			loaded.erase(c)

	# Hard memory cap safeguard.
	while loaded.size() > MAX_CACHED_CHUNKS:
		var oldest: Vector2i = loaded.keys()[0]
		if loaded[oldest].state != "active":
			to_unload.append(oldest)
			loaded.erase(oldest)
		else:
			break

	return {"center": center, "predicted": predicted, "loaded": to_load, "unloaded": to_unload, "count": loaded.size()}
