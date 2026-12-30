extends RefCounted

# Sparse localized terrain deformation grid (Phase 4).
# Records wheel ruts on deformable surfaces (mud, deep_mud, sand, snow) within
# a strict memory budget suitable for Android devices.

const CELL_SIZE := 0.75
const MAX_CELLS := 8192
const MAX_DEPTH := 0.22
const DEFORM_SURFACES := {"mud": 0.014, "deep_mud": 0.022, "sand": 0.011, "snow": 0.012}

# Dictionary[Vector2i, float] mapping grid cell -> accumulated rut depth (m)
var cells: Dictionary = {}

func cell_for(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x / CELL_SIZE), floori(pos.z / CELL_SIZE))

func depth_at(pos: Vector3) -> float:
	return float(cells.get(cell_for(pos), 0.0))

func deform(pos: Vector3, surface_name: String, slip_abs: float, load_n: float, dt: float) -> float:
	if not DEFORM_SURFACES.has(surface_name): return 0.0
	var rate: float = DEFORM_SURFACES[surface_name]
	var pressure := clampf(load_n / 6000.0, 0.2, 2.0)
	var delta := rate * pressure * clampf(0.35 + slip_abs, 0.0, 1.5) * dt
	if delta <= 0.00001: return depth_at(pos)
	var key := cell_for(pos)
	if not cells.has(key) and cells.size() >= MAX_CELLS:
		# Memory cap reached: evict oldest inserted entry.
		var keys := cells.keys()
		if not keys.is_empty(): cells.erase(keys[0])
	var next := minf(MAX_DEPTH, float(cells.get(key, 0.0)) + delta)
	cells[key] = next
	return next

func clear() -> void:
	cells.clear()

func serialize_chunk(corner: Vector2, size: float = 80.0) -> Dictionary:
	var out := {}
	var x0 := floori(corner.x / CELL_SIZE)
	var z0 := floori(corner.y / CELL_SIZE)
	var x1 := ceili((corner.x + size) / CELL_SIZE)
	var z1 := ceili((corner.y + size) / CELL_SIZE)
	for key in cells:
		if key.x >= x0 and key.x <= x1 and key.y >= z0 and key.y <= z1:
			out["%d,%d" % [key.x, key.y]] = snappedf(float(cells[key]), 0.001)
	return out

func restore_chunk(data: Dictionary) -> void:
	for k in data:
		var parts := str(k).split(",")
		if parts.size() != 2: continue
		var key := Vector2i(int(parts[0]), int(parts[1]))
		if cells.size() < MAX_CELLS or cells.has(key):
			cells[key] = clampf(float(data[k]), 0.0, MAX_DEPTH)
