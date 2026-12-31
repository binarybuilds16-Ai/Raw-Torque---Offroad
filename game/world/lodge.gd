extends RefCounted
const S = preload("res://world/shapes.gd")

static func dress(parent: Node, p: Vector3):
	var tool: = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood: = Color("865033")
	var iron: = Color("21292c")
	var stone := Color("665e57")
	board(tool,Vector3(-2.53,5.04,-1.83),Vector3(.72,2.61,.78),stone)
	board(tool,Vector3(-2.53,6.36,-1.83),Vector3(.92,.17,.98),iron)
	for i in 7:
		board(tool,Vector3(-2.53,4.64+i*.24,-1.83),Vector3(.74,.028,.80),iron)
	for side in [-1.,1.]:
		board(tool,Vector3(side*3.68,3.04,3.48),Vector3(.09,.12,.23),Color("ffc36d"))
		board(tool,Vector3(side*3.68,3.15,3.48),Vector3(.34,.095,.36),iron)
	var beam: = Color("48362a")
	for i in 18:
		var y: = i * 0.246 - 0.41
		var c: = wood.lerp(Color("57311f"), 0.45 + 0.34 * sin(i * 5.54))
		board(tool, Vector3(0, y, 3.016), Vector3(8, 0.232, 0.047), c)
		for s in [-1, 1]:
			board(tool, Vector3(s * 4.013, y, 0), Vector3(0.054, 0.232, 6), c)
	for i in 8:
		var h: = 3.99 + 0.2 * i
		board(tool, Vector3(0, h, 3), Vector3(maxf(0.1, 7.45 - 1.06 * i), 0.21, 0.13), wood)
	for s in [-1, 1]:
		for z in [-3, -1, 1, 3]:
			board(tool, Vector3(4.055 * s, 1.79, z), Vector3(0.17, 4.1, 0.155), beam)
		for x in [1.978, 3.942]:
			board(tool, Vector3(s * x, 1.65, 3.115), Vector3(0.17, 4.42, 0.18), beam)
		for t in [-1, 1]:
			board(tool, Vector3(s * 3, 1.8 + t * 0.69, 3.14), Vector3(1.47, 0.1, 0.14), iron)
			board(tool, Vector3(s * 3 + t * 0.645, 1.8, 3.14), Vector3(0.105, 1.43, 0.14), iron)
			board(tool, Vector3(s * 4.11, 2.1, t * 1.03), Vector3(0.08, 1.22, 1.44), iron)
			board(tool, Vector3(s * 4.17, 2.1, t * 1.03), Vector3(0.071, 0.99, 1.26), Color("536b74"))
			board(tool, Vector3(s * 4.216, 2.1, t * 1.03), Vector3(0.05, 0.065, 1.25), iron)
			board(tool, Vector3(s * 4.216, 2.1, t * 1.03), Vector3(0.05, 1, 0.066), iron)
		board(tool, Vector3(s * 3, 1.8, 3.16), Vector3(0.067, 1.43, 0.12), iron)
		board(tool, Vector3(s * 3, 1.8, 3.16), Vector3(1.34, 0.066, 0.12), iron)
		for i in 15:
			board(tool, Vector3(s * 2.1, 4.68, i * 0.48 - 3.38), Vector3(4.7, 0.047, 0.052), iron, - s * 0.35)
	board(tool, Vector3(0, 3.47, 3.14), Vector3(7.9, 0.64, 0.2), iron)
	board(tool, Vector3(0, 3.09, 3.48), Vector3(8.52, 0.105, 1.06), iron)
	board(tool, Vector3(0, 3.855, 3.106), Vector3(8.49, 0.12, 0.26), beam)
	var obj: = MeshInstance3D.new()
	obj.mesh = tool.commit()
	obj.position = p
	var mat: = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	obj.material_override = mat
	parent.add_child(obj)

static func board(tool: SurfaceTool, pos: Vector3, size: Vector3, color: Color, angle: = 0.0):
	var basis: = Basis(Vector3.BACK, angle)
	var cube: = BoxMesh.new()
	cube.size = size
	var arrays: = cube.get_mesh_arrays()
	for i in arrays[Mesh.ARRAY_INDEX]:
		tool.set_color(color)
		tool.set_normal(basis * arrays[Mesh.ARRAY_NORMAL][i])
		tool.add_vertex(pos + basis * arrays[Mesh.ARRAY_VERTEX][i])
