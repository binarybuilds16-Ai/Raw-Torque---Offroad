extends Node3D
signal generated
var loader
const S = preload("res://world/shapes.gd")
const Pines = preload("res://world/pines.gd")
const Profiles = preload("res://world/surfaces.gd")
const Chunk = preload("res://world/chunk.gd")
var spawn: = Vector3(0, 0.8, 150)
var anchors: = []
var trees: = []
var verges: = []
var material: = ShaderMaterial.new()
var random: = RandomNumberGenerator.new()
var locations: = {}
var tree_mesh: = Pines.tree_mesh()
var distant_mesh: = Pines.tree_mesh(true)
var alpine: = Pines.tree_mesh(false, true)
var alpine_far: = Pines.tree_mesh(true, true)
var distant_trees: = []
var waves

static func road(d: float, bypass: = false) -> float:
	if d < 0: return smoothstep(10, 52, - d) * 15 * sin(d * 0.046)
	var x: = 12 * sin(d * 0.032) + 5 * sin(d * 0.069)
	x *= smoothstep(8, 50, d)
	if bypass and d > 32 and d < 226: x += 62 * sin(PI * (d - 32) / 194)
	x = lerpf(x, 24 * sin((d - 270) * 0.032) + 8 * sin((d - 270) * 0.052), smoothstep(270, 325, d))
	if bypass and d > 345 and d < 625: x += 68 * sin(PI * (d - 345) / 280)
	return x

static func margin(x: float, d: float) -> float:
	return minf(absf(x - road(d)), absf(x - road(d, true)))

static func height(x: float, d: float) -> float:
	var grade: = 5 * smoothstep(12, 49, d) - 5 * smoothstep(51, 84, d)
	grade += 15 * smoothstep(108, 196, d) + 20 * smoothstep(192, 271, d)
	grade += 27 * smoothstep(280, 433, d) - 9 * smoothstep(437, 503, d) + 24 * smoothstep(512, 690, d)
	var off: = margin(x, d)
	var approach: = smoothstep(4, 38, off) * smoothstep(8, 32, absf(d) + absf(x) * 0.35)
	var hills: = 7 + 4 * sin(x * 0.045 + d * 0.096) + 3 * cos(x * 0.13 - d * 0.07) + 2 * sin(x * 0.24)
	hills += smoothstep(60, 260, off) * (38 + 27 * cos(d * 0.04 + x * 0.05))
	hills *= smoothstep(6, 32, absf(d - 94))
	var trail: = smoothstep(24, 37, d) * (0.065 * sin(d * 1.65 + x) + 0.04 * cos(x * 2.7 - d))
	if d > 127 and d < 151 and off < 3: trail -= 0.11 * exp( - pow((off - 1) * 2, 2))
	var bank: = 0.66 * smoothstep(5, 13, absf(d - 94)) * (1 - smoothstep(14, 23, absf(d - 94)))
	if d < -18:
		var dunes: = smoothstep(18, 55, - d)
		hills = lerpf(hills, 6 + 5 * sin(x * 0.105 + d * 0.044) + 2 * cos(x * 0.054 - d * 0.17), dunes)
		grade += dunes * (3.2 + 2.6 * sin(d * 0.057) + 0.32 * cos(d * 0.23))
	return grade + approach * hills + trail + bank

static func kind(x: float, d: float) -> String:
	if absf(d - 94) < 8: return "water"
	if d < -20: return "gravel" if d < -153 else "sand"
	if d > 694 and d < 708 and margin(x, d) < 3.0: return "ice"
	if d >= 610: return "snow"
	if d > 448 and d < 482: return "mud" if x > 30 else "rock"
	if margin(x, d) > 4: return "gravel"
	if d > 127 and d < 151: return "deep_mud" if absf(x - road(d)) < 2.4 else "mud"
	if d > 166 and d < 202: return "rock"
	return "dirt"

func at(x: float, d: float, dy: = 0.0) -> Vector3:
	return Vector3(x, height(x, d) + dy, 150 - d)

func _ready():
	random.seed = 713
	material.shader = preload("res://world/trail.gdshader")
	material.set_shader_parameter("earth", preload("res://art/forest_ground_04.jpg"))
	material.set_shader_parameter("meadow", preload("res://art/grass_path_2.jpg"))
	material.set_shader_parameter("stone", preload("res://art/rocky_terrain.jpg"))
	material.set_shader_parameter("vehicle", spawn)
	var cells: = 0
	for z in range(-5, 5) + range(-8, -5):
		for x in range(-5, 5):
			var chunk: = Chunk.new()
			add_child(chunk)
			chunk.generate(self, Vector2(80 * x, 80 * z), 40 if x >= -1 and x <= 1 else 16)
			scatter(chunk, x * 80, z * 80)
			cells += 1
			if loader and cells % 2 == 0:
				loader.progress = 0.34 + 0.5 * cells / 130.0
				await get_tree().process_frame
	var posts := {}
	for point in [["Garage", 0], ["Fork", 32], ["Ford", 106], ["Mud", 154], ["Ridge", 231], ["Lookout", 267], ["Bridge", 94], ["Spur", 166], ["Timber", 344], ["Quarry", 464], ["Pines", 508], ["Saddle", 608], ["Summit", 734], ["Dunes", -54], ["Bowl", -134], ["Salt", -209]]:
		var d: float = point[1]
		var alt: bool = point[0] in ["Bridge", "Spur", "Pines"]
		var pos: = at(road(d, alt), d)
		if point[0] == "Bridge": pos.y = 0.86
		locations[point[0]] = pos
		for side in [-1, 1]:
			var stake: Vector3 = pos + Vector3(side * 3.65, 0, 0)
			anchors.append(stake + Vector3.UP)
			post_piece(posts, stake + Vector3.UP * 0.55, Vector3(0.112, 1.6, 0.112), Color("392e22"))
			post_piece(posts, stake + Vector3.UP * 1.2, Vector3(0.126, 0.21, 0.126), Color("e98d14"))
			post_piece(posts, stake + Vector3.UP * 1.02, Vector3(0.126, 0.055, 0.126), Color("fff8df"))
	for j in 10:
		var d: = 171 + j * 2
		var x: = road(d) + 1.55 * sin(j * 2.2)
		S.block(self, at(x, d, 0.03), Vector3(1.3, 0.25, 1.55), Color("827666")).rotation.x = 0.16
	var rock_mesh: = preload("res://world/highlands.gd").boulder()
	var rock_cells := {}
	random.seed = 9754
	for i in 530:
		var d: = random.randf_range(-30, 760)
		var x: = road(d) + random.randf_range(-47, 89)
		if margin(x, d) < 5.6 or absf(d - 94) < 10 or d < 18: continue
		var size: = random.randf_range(0.35, 2.25)
		var rock = S.block(self, at(x, d), Vector3(1.8, 1.2, 1.3) * size, Color("756e5c"))
		rock.rotation = Vector3(random.randf(), random.randf() * 4, random.randf())
		var visual: MeshInstance3D = rock.get_child(1)
		# Leave the original collision bodies in place and batch just the visuals.
		var cell := Vector2i(floori(x/64.),floori(d/64.))
		if not rock_cells.has(cell): rock_cells[cell] = []
		var pose: Transform3D = rock.transform
		pose.basis = pose.basis.scaled_local(Vector3(.94,.65,.72)*size)
		rock_cells[cell].append(pose)
		visual.free()
	for poses in rock_cells.values():
		Pines.batch(self,rock_mesh,poses,310.)
	preload("res://world/highlands.gd").ridge(self)
	buildings()
	crossing()
	plant_verges()
	for d in range(-24, -220, -10):
		for side in [-1, 1]:
			var post: = at(road(d) + side * 4.7, d)
			post_piece(posts, post + Vector3.UP * 0.65, Vector3(0.09, 1.85, 0.09), Color("422815"))
			post_piece(posts, post + Vector3.UP * 1.47, Vector3(0.42, 0.228, 0.065), Color("f98d25"))
			anchors.append(post + Vector3.UP)
	for d in range(626, 741, 12):
		for side in [-1, 1]:
			var foot: = at(road(d) + side * 4.6, d)
			post_piece(posts, foot + Vector3.UP * 0.6, Vector3(0.08, 1.9, 0.08), Color("da421d"))
			post_piece(posts, foot + Vector3.UP * 1.35, Vector3(0.085, 0.2, 0.085), Color("fff3ce"))
			anchors.append(foot + Vector3.UP)
	for cell in posts:
		var tool: SurfaceTool = posts[cell]
		var group := MeshInstance3D.new()
		group.mesh = tool.commit()
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = .82
		group.material_override = mat
		group.visibility_range_end = 260.
		add_child(group)
	loader = null
	generated.emit()

func post_piece(posts: Dictionary, pos: Vector3, size: Vector3, tint: Color):
	var cell := floori(pos.z/64.)
	if not posts.has(cell):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		posts[cell] = tool
	preload("res://world/lodge.gd").board(posts[cell],pos,size,tint)


func scatter(chunk, x0, z0):
	var poses: = []
	for i in 73:
		var x: = random.randf_range(x0, x0 + 80)
		var d: = 150 - random.randf_range(z0, z0 + 80)
		if margin(x, d) < 6 or absf(d - 94) < 9 or (absf(x) < 20 and absf(d) < 19): continue
		if d < -25: continue
		var scale_factor: = random.randf_range(0.55, 1.62)
		var basis3: = Basis(Vector3.UP, random.randf() * 6).scaled(Vector3.ONE * scale_factor)
		poses.append(Transform3D(basis3, at(x, d, -0.42)))
		if margin(x, d) < 16 and d > 0 and d < 760:
			var trunk: = CollisionShape3D.new()
			trunk.shape = CylinderShape3D.new()
			trunk.shape.radius = 0.2 * scale_factor
			trunk.shape.height = 5
			trunk.position = at(x, d, 2)
			chunk.add_child(trunk)
	var group = Pines.batch(chunk, alpine if z0 <= -560 else tree_mesh, poses, 235)
	if group:
		trees.append(group)
		var distant = Pines.batch(chunk, alpine_far if z0 <= -560 else distant_mesh, poses, 235)
		distant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		distant_trees.append(distant)

func buildings():
	for data in [[-10, 5], [14, 8], [road(267) - 10, 267], [road(734) - 12, 737]]:
		var p: = at(data[0], data[1])
		S.block(self, p + Vector3.UP * 1.6, Vector3(8, 4.6, 6), Color("88452d"))
		for side in [-1, 1]:
			S.box(self, p + Vector3(side * 2.1, 4.55, 0), Vector3(4.7, 0.22, 7), Color("243338")).rotation.z = - side * 0.35
			S.box(self, p + Vector3(side * 3, 1.8, 3.04), Vector3(1.2, 1.3, 0.1), Color("caa975"))
		S.box(self, p + Vector3(0, 1.48, 3.06), Vector3(3.73, 3, 0.13), Color("343d3b"))
		for i in 8: S.box(self, p + Vector3(0, 0.3 * i + 0.25, 3.14), Vector3(3.7, 0.04, 0.05), Color("687071"))
		preload("res://world/lodge.gd").dress(self, p)
		var sign: = Label3D.new()
		sign.text = "BINARY   /   GARAGE" if data[0] == -10 else "M O S S G A T E"
		sign.position = p + Vector3(0, 3.47, 3.27)
		sign.pixel_size = 0.014
		add_child(sign)

func crossing():
	var center: Vector3 = locations.Bridge
	var bridge: = S.block(self, center - Vector3.UP * 0.1, Vector3(7, 0.2, 26), Color("715237"), "dirt")
	bridge.rotation.y = - atan((road(107, true) - road(81, true)) / 26)
	var boards := []
	var plank := BoxMesh.new()
	plank.size = Vector3(7,.05,.56)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("aa8051")
	wood.roughness = .82
	plank.material = wood
	for i in 43:
		boards.append(Transform3D(Basis.IDENTITY,Vector3(0,.11,i*.6-12.6)))
	Pines.batch(bridge,plank,boards,310.)
	for x in [-3.45, 3.45]:
		S.block(bridge, Vector3(x, 0.49, 0), Vector3(0.13, 0.85, 26), Color("5d402c"))
	waves = S.box(self, Vector3(0, 0.32, 56), Vector3(800, 0.025, 17), Color("599f9baf"))
	var water: = ShaderMaterial.new()
	water.shader = preload("res://world/ford.gdshader")
	water.set_shader_parameter("panorama", preload("res://art/sky.hdr"))
	water.set_shader_parameter("ripples", preload("res://art/forest_ground_04.jpg"))
	waves.material_override = water
	waves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func plant_verges():
	var rng: = RandomNumberGenerator.new()
	rng.seed = 185
	var mesh: = Pines.meadow_mesh()
	for area in 31:
		var poses: = []
		for i in 135:
			var d: = 20 * area + rng.randf_range(-18, 2)
			if absf(d - 94) < 10: continue
			var x: = road(d, i % 2 == 0) + rng.randf_range(4.1, 10.8) * (-1 if i % 3 == 0 else 1)
			if margin(x, d) < 4: continue
			var b: = Basis(Vector3.UP, rng.randf() * 6).scaled(Vector3.ONE * rng.randf_range(0.75, 1.8))
			poses.append(Transform3D(b, at(x, d, -0.09)))
		var group = Pines.batch(self, mesh, poses, 54)
		if group:
			group.cast_shadow = 0
			verges.append(group)
