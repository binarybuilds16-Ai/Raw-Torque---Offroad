extends RefCounted

# Phase 12 — Distance-tiered living world AI simulation.
# Dynamically adjusts simulation fidelity based on player distance:
#   nearby (< 60 m):     detailed movement and interaction
#   medium (60..160 m):  simplified movement
#   distant (160..320 m): lightweight state updates
#   unloaded (>= 320 m): stored state only

const NEARBY_DIST := 60.0
const MEDIUM_DIST := 160.0
const DISTANT_DIST := 320.0

const AGENT_TYPES := [
	"civilian_traffic",
	"logging_truck",
	"utility_vehicle",
	"village_resident",
	"cargo_contractor",
	"stranded_vehicle",
	"recovery_target",
]

var agents: Array[Dictionary] = []

static func tier_for_distance(dist: float) -> String:
	if dist < NEARBY_DIST: return "nearby"
	if dist < MEDIUM_DIST: return "medium"
	if dist < DISTANT_DIST: return "distant"
	return "unloaded"

func spawn(agent_type: String, region: String, pos: Vector3, heading: Vector3 = Vector3.FORWARD, speed: float = 4.0) -> int:
	assert(agent_type in AGENT_TYPES, "Unknown AI agent type: " + agent_type)
	var id := agents.size()
	agents.append({
		"id": id,
		"type": agent_type,
		"region": region,
		"pos": pos,
		"dir": heading.normalized() if heading.length() > 0.01 else Vector3.FORWARD,
		"speed": 0.0 if agent_type in ["stranded_vehicle", "recovery_target"] else speed,
		"tier": "unloaded",
		"progress": 0.0,
		"active": true,
	})
	return id

func step(player_pos: Vector3, dt: float) -> Dictionary:
	var counts := {"nearby": 0, "medium": 0, "distant": 0, "unloaded": 0}
	for a in agents:
		if not a.active: continue
		var dist := player_pos.distance_to(a.pos)
		var tier := tier_for_distance(dist)
		a.tier = tier
		counts[tier] += 1
		if a.speed <= 0.0: continue
		match tier:
			"nearby":
				a.pos += a.dir * a.speed * dt
				a.progress += a.speed * dt
			"medium":
				a.pos += a.dir * a.speed * dt * 0.95
				a.progress += a.speed * dt * 0.95
			"distant":
				a.progress += a.speed * dt
			"unloaded":
				pass
	return counts

func serialize() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for a in agents:
		out.append({
			"id": a.id,
			"type": a.type,
			"region": a.region,
			"x": snappedf(a.pos.x, 0.1),
			"y": snappedf(a.pos.y, 0.1),
			"z": snappedf(a.pos.z, 0.1),
			"progress": snappedf(a.progress, 0.1),
			"active": a.active,
		})
	return out
