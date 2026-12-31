extends RefCounted

const Planner = preload("res://world/streaming/chunk_streamer.gd")
const Chunk = preload("res://world/chunk.gd")
const LIMITS := Rect2i(-5,-8,10,13)
var planner := Planner.new()
var resident := {}
var horizon := {}
var pending: Array[Vector2i] = []
var center := Vector2i.MAX
var ahead := Vector2i.MAX
var quality := 3

# Only the coarse horizon stays resident across the whole map. It never collides.
func prepare(world):
	for z in range(-8,5):
		for x in range(-5,5):
			var cell := Vector2i(x,z)
			var proxy := Chunk.new()
			proxy.generate(world,Vector2(cell)*80.,8,true)
			world.add_child(proxy)
			horizon[cell] = proxy

func update(world, pos: Vector3, velocity: Vector3):
	var next := planner.chunk_coord(pos)
	var prediction := planner.predict_center(pos,velocity)
	if next != center or prediction != ahead:
		center = next
		ahead = prediction
		var plan := planner.update(pos,velocity)
		for cell in plan.unloaded:
			if resident.has(cell):
				var old: Node = resident[cell]
				world.remove_child(old)
				old.queue_free()
				resident.erase(cell)
				horizon[cell].visible = true
		pending.clear()
		for cell in planner.loaded:
			if not LIMITS.has_point(cell) or resident.has(cell): continue
			if planner.loaded[cell].state == "active":
				load_cell(world,cell)
			else:
				pending.append(cell)
		pending.sort_custom(func(a,b): return priority(a) > priority(b))
	if not pending.is_empty():
		load_cell(world,pending.pop_back())

func priority(cell: Vector2i) -> float:
	var distance := cell.distance_squared_to(ahead) + cell.distance_squared_to(center)
	return distance + (1000 if planner.loaded[cell].state == "distant" else 0)

func load_cell(world, cell: Vector2i):
	var chunk := Chunk.new()
	chunk.generate(world,Vector2(cell)*80.,40 if cell.x in [-1,0,1] else 16)
	world.scatter(chunk,cell)
	chunk.set_quality(quality)
	horizon[cell].visible = false
	world.add_child(chunk)
	resident[cell] = chunk

func set_quality(tier: int):
	quality = tier
	for chunk in resident.values(): chunk.set_quality(tier)
