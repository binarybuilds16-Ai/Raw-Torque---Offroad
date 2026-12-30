extends RefCounted
const ROUTES: = {
	"trail": {"name": "Creek trail", "gates": ["Fork", "Ford", "Mud", "Ridge", "Lookout"], "credits": 300}, 
	"trial": {"name": "Bridge sprint", "gates": ["Fork", "Bridge", "Spur", "Ridge", "Lookout"], "credits": 300}, 
	"haul": {"name": "Pump delivery", "gates": ["Fork", "Ridge", "Lookout"], "credits": 300}, 
	"climb": {"name": "Summit climb", "gates": ["Mud", "Ridge", "Lookout"], "credits": 300}, 
	"north": {"name": "Quarry ascent", "gates": ["Lookout", "Timber", "Quarry", "Saddle"], "credits": 450}, 
	"frost": {"name": "Frost run", "gates": ["Lookout", "Timber", "Pines", "Saddle", "Summit"], "credits": 550}, 
	"dunes": {"name": "Salt basin", "gates": ["Dunes", "Bowl", "Salt"], "credits": 350}
}
const PADS: = ["Garage", "Fork", "Ford", "Mud", "Bridge", "Spur", "Ridge", "Lookout", "Timber", "Quarry", "Pines", "Saddle", "Summit", "Dunes", "Bowl", "Salt"]
static func valid() -> bool:
	for job in ROUTES.values():
		if job.credits <= 0 or job.gates.is_empty(): return false
		for gate in job.gates:
			if gate not in PADS: return false
	return true
