extends StaticBody3D
var region
func surface_at(pos: Vector3):
	return region.kind(pos.x, 150 - pos.z)

func generate(owner_region, corner: Vector2, resolution: int):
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
	tool.generate_normals()
	var terrain: = MeshInstance3D.new()
	terrain.mesh = tool.commit()
	terrain.material_override = region.material
	add_child(terrain)
	var collision: = CollisionShape3D.new()
	collision.shape = terrain.mesh.create_trimesh_shape()
	add_child(collision)
