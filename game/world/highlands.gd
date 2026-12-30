extends RefCounted

static func ridge(parent: Node3D):
	var tool: = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var noise: = FastNoiseLite.new()
	noise.seed = 455
	noise.frequency = 0.011
	noise.fractal_octaves = 5
	noise.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	for row in 27:
		for j in 361:
			var angle: = deg_to_rad(j)
			var dir: = Vector3(sin(angle), 0, cos(angle))
			var span: = maxf(absf(dir.z), absf(dir.x))
			var p: = dir * (385.0 / span + row * 6)
			if p.z < 0: p.z *= 1.65
			var relief: = noise.get_noise_2d(p.x, p.z)
			var backbone: = 101 + 37 * cos(angle * 13) + 24 * sin(angle * 17)
			var drop: = absf(18 - row + sin(angle * 24) * 2.5) * 7.2
			p.y = (backbone + relief * 38 - drop) * smoothstep(0, 11, row) - 8
			var snow: = smoothstep(116, 143, p.y + relief * 52 + cos(angle * 147) * 13)
			p.y += 76 * smoothstep(370.0, 630.0, - p.z) * smoothstep(0, 10, row)
			tool.set_color(Color("535b63").lerp(Color("f4f6ff"), snow))
			tool.add_vertex(p)
			if j > 0 and row > 0:
				var idx: = row * 361 + j
				for k in [idx - 362, idx - 1, idx, idx - 362, idx, idx - 361]:
					tool.add_index(k)
	tool.generate_normals()
	var instance: = MeshInstance3D.new()
	instance.mesh = tool.commit()
	var material: = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)

static func boulder() -> ArrayMesh:
	var tool: = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y in 5:
		for j in 10:
			var a: = j * TAU / 9
			var radius: float = [0.0, 0.94, 1.11, 0.91, 0.0][y]
			var p: = Vector3(cos(a) * radius, 0.5 * (y - 2), sin(a) * radius)
			p *= 1.0 + sin(p.x * 7 + p.y * 3 + p.z) * 0.14
			tool.set_uv(Vector2(p.x, p.z) * 0.47 + Vector2.ONE * p.y * 0.18)
			tool.add_vertex(p)
			if j and y:
				var k: = y * 10 + j
				for i in [k - 11, k - 10, k, k - 11, k, k - 1]: tool.add_index(i)
	tool.generate_normals()
	var mesh: = tool.commit()
	var mat: = StandardMaterial3D.new()
	mat.albedo_texture = preload("res://art/rocky_terrain.jpg")
	mat.albedo_color = Color("a4a2a0")
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0, mat)
	return mesh
