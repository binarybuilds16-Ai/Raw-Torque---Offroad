extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var world = preload("res://world/mossgate.gd").new()
	root.add_child(world)
	var ring = world.ring
	var max_chunks := 0
	for sign_dir in [1,-1]:
		for step in 201:
			var d: float = -202.+4.6*(step if sign_dir==1 else 200-step)
			var point = world.at(world.road(d,sign_dir<0),d,1.)
			ring.update(world,point,Vector3(0,0,-sign_dir*17))
			var c = ring.planner.chunk_coord(point)
			for x in range(-1,2):
				for z in range(-1,2):
					var cell = c+Vector2i(x,z)
					if ring.LIMITS.has_point(cell):
						assert(ring.resident.has(cell) and not ring.horizon[cell].visible)
			assert(ring.resident.size() <= ring.planner.MAX_CACHED_CHUNKS)
			max_chunks = maxi(max_chunks,ring.resident.size())
			if step%10==0: await process_frame
	print("STREAM SWEEP PASSED, 402 samples, peak detailed cells ",max_chunks)
	quit()
