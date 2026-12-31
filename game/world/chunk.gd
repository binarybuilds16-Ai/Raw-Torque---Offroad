extends StaticBody3D
var region
var foliage := []
func surface_at(pos: Vector3):
	return region.kind(pos.x, 150 - pos.z)

func generate(owner_region, corner: Vector2, resolution: int, proxy := false):
	region = owner_region
	set_meta("level", 0.32)
	var tool: = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in resolution + 1:
		for x in resolution + 1:
			var east: = corner.x + 80.0 * x / resolution
			var south: = corner.y + 80.0 * z / resolution
			var h: float = region.height(east, 150 - south)

			if resolution == 40 and (east == -80 or east == 160):
				var lo: = floorf(south / 5) * 5
				h = lerpf(region.height(east, 150 - lo), region.height(east, 145 - lo), (south - lo) / 5)
			tool.set_uv(Vector2(east - region.road(150 - south), east - region.road(150 - south, true)))
			tool.add_vertex(Vector3(east, h, south))
			if x and z:
				var i: = z * (resolution + 1) + x
				for j in [i - resolution - 2, i - resolution - 1, i, i - resolution - 2, i, i - 1]:
					tool.add_index(j)
	# Short skirts close coarse/detailed LOD transitions on the horizon.
	if proxy:
		var n: int = resolution+1
		var skirt_count := 0
		for edge in [[0,1],[0,n],[resolution,n],[resolution*n,1]]:
			for i in resolution:
				var a: int = edge[0]+i*edge[1]
				var b: int = a+edge[1]
				var first: int = n*n + skirt_count
				skirt_count += 2
				for k in [a,b]:
					var px: float = corner.x + (k%n)*10.
					var pz: float = corner.y + int(k/n)*10.
					tool.set_uv(Vector2(40,40))
					tool.add_vertex(Vector3(px,region.height(px,150-pz)-18.,pz))
				for k in [a,b,first,first,b,first+1,first,b,a,first+1,b,first]: tool.add_index(k)
	tool.generate_normals()
	var terrain: = MeshInstance3D.new()
	terrain.mesh = tool.commit()
	terrain.material_override = region.material
	add_child(terrain)
	if proxy:
		terrain.cast_shadow = 0
		return
	var collision: = CollisionShape3D.new()
	collision.shape = terrain.mesh.create_trimesh_shape()
	add_child(collision)

func set_quality(tier: int):
	var preset := preload("res://graphics/quality_presets.gd").for_tier(tier+1)
	for pair in foliage:
		pair[0].visibility_range_end = preset.tree_lod
		pair[0].cast_shadow = 1 if tier >= 3 else 0
		pair[1].visibility_range_begin = preset.tree_lod
		pair[1].visibility_range_end = preset.tree_far
