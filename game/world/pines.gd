extends RefCounted

static func tree_mesh(distant: = false, frosted: = false) -> ArrayMesh:
	var tool: = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 715
	for i in 7:
		var a: = i * TAU / 7
		tool.set_color(Color("52392b"))
		tool.add_vertex(Vector3(cos(a), 0, sin(a)) * 0.23)
		tool.add_vertex(Vector3(cos(a + TAU / 7), 0, sin(a + TAU / 7)) * 0.23)
		tool.add_vertex(Vector3.UP * 10.5)

	var count: = 19 if distant else 68
	for i in count:
		var t: = float(i) / count
		var a: = i * 2.39996 + rng.randf_range(-0.29, 0.29)
		var dir: = Vector3(cos(a), 0, sin(a))
		var side: = dir.cross(Vector3.UP)
		var root: = Vector3.UP * (2.73 + 7.68 * t)
		var length: = pow(1.05 - t, 0.72) * rng.randf_range(1.68, 2.56)
		var tip: = root + dir * length - Vector3.UP * length * rng.randf_range(0.34, 0.73)
		var crown: = root + Vector3.UP * (0.8 - 0.28 * t) + dir * length * 0.32
		var color: = Color("122d23").lerp(Color("46643a"), rng.randf_range(0.04, 0.46) + 0.42 * t)
		for s in [-1, 1]:
			var wing: Vector3 = root.lerp(tip, 0.71) + side * (s * length * (0.79 if distant else 0.43)) - Vector3.UP * 0.23
			tool.set_color(color * 0.51)
			tool.add_vertex(root - Vector3.UP * 0.57)
			tool.set_color(color)
			tool.add_vertex(wing)
			tool.add_vertex(crown)
			var top: = color.lerp(Color("c2d3e3"), 0.75) if frosted else color
			tool.set_color(top * 1.17)
			tool.add_vertex(crown)
			tool.add_vertex(wing)
			tool.set_color(top * 1.27)
			tool.add_vertex(tip)
			if distant: continue
			tool.set_color(color * 0.83)
			tool.add_vertex(root.lerp(tip, 0.49))
			tool.add_vertex(tip + side * s * length * 0.22 - Vector3.UP * 0.28)
			tool.add_vertex(crown.lerp(tip, 0.68))
	tool.generate_normals()
	var tree: = tool.commit()
	var mat: = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	tree.surface_set_material(0, mat)
	return tree

static func batch(parent, mesh: Mesh, poses: Array, distance: float):
	if poses.is_empty(): return
	var item: = MultiMeshInstance3D.new()
	item.multimesh = MultiMesh.new()
	item.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	item.multimesh.mesh = mesh
	item.multimesh.instance_count = poses.size()
	for i in poses.size(): item.multimesh.set_instance_transform(i, poses[i])
	item.visibility_range_end = distance
	parent.add_child(item)
	return item

static func meadow_mesh() -> ArrayMesh:
	var tool: = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var direction: = Vector3(cos(i * 2.4), 0, sin(i * 2.4))
		var base: = direction * (0.15 + 0.04 * i)
		var width: = direction.cross(Vector3.UP) * 0.055
		tool.set_color(Color("414523"))
		tool.add_vertex(base - width)
		tool.add_vertex(base + width)
		tool.set_color(Color("c8be65") if i % 3 == 0 else Color("7f873f"))
		tool.add_vertex(base + direction * 0.16 + Vector3.UP * (0.35 + 0.14 * cos(i * 13)))
	tool.generate_normals()
	var grass: = tool.commit()
	var mat: = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	grass.surface_set_material(0, mat)
	return grass
