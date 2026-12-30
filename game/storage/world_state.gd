extends RefCounted

# Phase 12 — Bounded, versioned persistent world state.
# Tracks explored chunks, displaced objects, damaged infrastructure,
# discovered landmarks, completed contracts, and sparse deformation snapshots.

const WORLD_SCHEMA := 1
const MAX_EXPLORED_CHUNKS := 512
const MAX_DISPLACED_OBJECTS := 256
const MAX_DAMAGED_INFRA := 128

var explored_chunks: Dictionary = {}   # "x,z" -> true
var displaced_objects: Dictionary = {} # id -> [x, y, z]
var damaged_infra: Dictionary = {}     # id -> damage (0..100)
var discovered_landmarks: Array[String] = []
var region_reputation: Dictionary = {} # region_id -> int
var chunk_ruts: Dictionary = {}        # "x,z" -> serialized rut dict

func mark_explored(coord: Vector2i) -> void:
	var key := "%d,%d" % [coord.x, coord.y]
	if explored_chunks.has(key): return
	if explored_chunks.size() >= MAX_EXPLORED_CHUNKS:
		var first = explored_chunks.keys()[0]
		explored_chunks.erase(first)
	explored_chunks[key] = true

func record_displaced(obj_id: String, pos: Vector3) -> void:
	if not displaced_objects.has(obj_id) and displaced_objects.size() >= MAX_DISPLACED_OBJECTS:
		displaced_objects.erase(displaced_objects.keys()[0])
	displaced_objects[obj_id] = [snappedf(pos.x, 0.01), snappedf(pos.y, 0.01), snappedf(pos.z, 0.01)]

func record_infra_damage(infra_id: String, dmg: float) -> void:
	if not damaged_infra.has(infra_id) and damaged_infra.size() >= MAX_DAMAGED_INFRA:
		damaged_infra.erase(damaged_infra.keys()[0])
	damaged_infra[infra_id] = clampf(dmg, 0.0, 100.0)

func add_reputation(region_id: String, amount: int) -> int:
	var next := maxi(0, int(region_reputation.get(region_id, 0)) + amount)
	region_reputation[region_id] = next
	return next

func to_dict() -> Dictionary:
	return {
		"world_schema": WORLD_SCHEMA,
		"explored_chunks": explored_chunks.duplicate(),
		"displaced_objects": displaced_objects.duplicate(true),
		"damaged_infra": damaged_infra.duplicate(),
		"discovered_landmarks": discovered_landmarks.duplicate(),
		"region_reputation": region_reputation.duplicate(),
		"chunk_ruts": chunk_ruts.duplicate(true),
	}

func from_dict(d: Dictionary) -> bool:
	if int(d.get("world_schema", 0)) > WORLD_SCHEMA: return false
	explored_chunks = d.get("explored_chunks", {}).duplicate()
	displaced_objects = d.get("displaced_objects", {}).duplicate(true)
	damaged_infra = d.get("damaged_infra", {}).duplicate()
	discovered_landmarks.clear()
	for l in d.get("discovered_landmarks", []):
		discovered_landmarks.append(str(l))
	region_reputation = d.get("region_reputation", {}).duplicate()
	chunk_ruts = d.get("chunk_ruts", {}).duplicate(true)
	return true
