extends RefCounted

# Procedural low-poly mobile-optimized 3D vehicle body meshes for fleet rigs 4..7:
#   4: Boreal SUV (long-wheelbase expedition SUV)
#   5: Atlas 6x6 (heavy flatbed 6x6 cargo hauler)
#   6: Warden Recovery (wrecker truck with A-frame recovery boom)
#   7: Tundra Crawler (wide-stance arctic expedition crawler)
#
# Surface material names match bodywork.gd overrides:
#   "Paint*", "Glass*", "Lens*", "Lamp*", "Trim"

static func _add_box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi

static func _make_mat(mat_name: String, color: Color, metallic: float = 0.2, roughness: float = 0.55) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = mat_name
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m

static func build(model_index: int) -> Node3D:
	var root := Node3D.new()
	root.name = "ProceduralShell_%d" % model_index
	var paint := _make_mat("PaintBody", Color("c86b2a"), 0.35, 0.32)
	var glass := _make_mat("GlassCab", Color("1d2b32"), 0.1, 0.12)
	var lens := _make_mat("LensFront", Color("fff3d4"), 0.0, 0.2)
	var lamp := _make_mat("LampRear", Color("aa1d15"), 0.0, 0.3)
	var trim := _make_mat("TrimSteel", Color("23292d"), 0.55, 0.6)
	var accent := _make_mat("TrimAccent", Color("e69224"), 0.25, 0.45)

	match model_index:
		4: # Boreal SUV — long-wheelbase expedition 4x4
			_add_box(root, Vector3(0, 0.48, 0.0), Vector3(1.86, 0.66, 4.30), paint)
			_add_box(root, Vector3(0, 1.06, 0.28), Vector3(1.70, 0.58, 2.55), paint)
			_add_box(root, Vector3(0, 1.04, -0.96), Vector3(1.56, 0.46, 0.14), glass, Vector3(18, 0, 0))
			_add_box(root, Vector3(0, 1.06, 0.32), Vector3(1.74, 0.42, 2.15), glass)
			_add_box(root, Vector3(0, 0.34, -2.20), Vector3(1.90, 0.24, 0.24), trim)
			_add_box(root, Vector3(0, 0.34, 2.20), Vector3(1.90, 0.24, 0.24), trim)
			_add_box(root, Vector3(0, 1.38, 0.42), Vector3(1.48, 0.08, 2.05), trim)
			for x in [-0.66, 0.66]:
				_add_box(root, Vector3(x, 0.58, -2.16), Vector3(0.32, 0.18, 0.08), lens)
				_add_box(root, Vector3(x, 0.60, 2.16), Vector3(0.26, 0.22, 0.08), lamp)
		5: # Atlas 6x6 — heavy flatbed cargo hauler
			atlas_trim(root)
			_add_box(root, Vector3(0, 0.56, 0.1), Vector3(2.14, 0.48, 6.10), trim)
			_add_box(root, Vector3(0, 1.24, -1.78), Vector3(2.08, 1.18, 1.85), paint)
			_add_box(root, Vector3(0, 1.32, -2.70), Vector3(1.86, 0.52, 0.12), glass, Vector3(10, 0, 0))
			_add_box(root, Vector3(0, 1.32, -1.65), Vector3(2.12, 0.48, 1.30), glass)
			_add_box(root, Vector3(0, 0.90, 1.05), Vector3(2.18, 0.28, 3.85), paint)
			for x in [-1.04, 1.04]:
				_add_box(root, Vector3(x, 1.18, 1.05), Vector3(0.10, 0.34, 3.80), trim)
			_add_box(root, Vector3(0, 0.54, -2.95), Vector3(2.22, 0.34, 0.32), trim)
			for x in [-0.78, 0.78]:
				_add_box(root, Vector3(x, 0.88, -2.72), Vector3(0.36, 0.20, 0.08), lens)
				_add_box(root, Vector3(x, 0.88, 3.06), Vector3(0.34, 0.20, 0.08), lamp)
		6: # Warden Recovery — wrecker truck with A-frame boom
			_add_box(root, Vector3(0, 0.52, 0.0), Vector3(1.98, 0.56, 4.82), paint)
			_add_box(root, Vector3(0, 1.14, -0.95), Vector3(1.88, 0.72, 1.75), paint)
			_add_box(root, Vector3(0, 1.18, -1.80), Vector3(1.70, 0.46, 0.12), glass, Vector3(14, 0, 0))
			_add_box(root, Vector3(0, 1.16, -0.95), Vector3(1.92, 0.42, 1.35), glass)
			_add_box(root, Vector3(0, 1.56, -0.82), Vector3(1.36, 0.12, 0.24), accent)
			# Rear wrecker bed & angled A-frame boom
			_add_box(root, Vector3(0, 0.82, 1.15), Vector3(1.96, 0.30, 2.30), trim)
			for x in [-0.55, 0.55]:
				_add_box(root, Vector3(x, 1.38, 1.25), Vector3(0.14, 0.14, 2.10), accent, Vector3(28, 0, 0))
			_add_box(root, Vector3(0, 1.84, 2.10), Vector3(1.24, 0.14, 0.16), trim)
			for x in [-0.74, 0.74]:
				_add_box(root, Vector3(x, 0.62, -2.42), Vector3(0.32, 0.18, 0.08), lens)
				_add_box(root, Vector3(x, 0.62, 2.42), Vector3(0.30, 0.18, 0.08), lamp)
		_: # 7: Tundra Crawler — wide arctic expedition rig
			_add_box(root, Vector3(0, 0.54, 0.0), Vector3(2.04, 0.68, 4.18), paint)
			_add_box(root, Vector3(0, 1.18, 0.15), Vector3(1.82, 0.66, 2.40), paint)
			_add_box(root, Vector3(0, 1.18, -1.04), Vector3(1.66, 0.48, 0.14), glass, Vector3(12, 0, 0))
			_add_box(root, Vector3(0, 1.18, 0.18), Vector3(1.86, 0.42, 1.98), glass)
			# Exterior roll cage & wide fender flares
			for x in [-0.94, 0.94]:
				_add_box(root, Vector3(x, 1.54, 0.15), Vector3(0.08, 0.08, 2.50), trim)
				_add_box(root, Vector3(x, 0.64, -1.35), Vector3(0.24, 0.22, 1.05), trim)
				_add_box(root, Vector3(x, 0.64, 1.35), Vector3(0.24, 0.22, 1.05), trim)
			_add_box(root, Vector3(0, 1.56, 0.55), Vector3(1.68, 0.10, 1.85), accent)
			for x in [-0.74, 0.74]:
				_add_box(root, Vector3(x, 0.66, -2.10), Vector3(0.34, 0.18, 0.08), lens)
				_add_box(root, Vector3(x, 0.66, 2.10), Vector3(0.28, 0.22, 0.08), lamp)
	return root

# Batch small mechanical details together to avoid a node per slat or stake.
static func atlas_trim(root: Node3D):
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var part := preload("res://world/lodge.gd").board
	var black := Color("13191b")
	var steel := Color("626966")
	var amber := Color("f59b22")
	part.call(t,Vector3(0,.904,-2.731),Vector3(1.14,.37,.06),black)
	for i in 5:
		part.call(t,Vector3(0,.76+i*.07,-2.771),Vector3(1.06,.024,.028),steel)
	part.call(t,Vector3(0,1.33,-2.785),Vector3(.045,.52,.04),black)
	part.call(t,Vector3(0,1.79,-2.77),Vector3(2.16,.085,.32),black)
	for i in 5:
		part.call(t,Vector3((i-2)*.39,1.857,-2.73),Vector3(.14,.065,.085),amber)
	for side in [-1.,1.]:
		part.call(t,Vector3(side*1.14,1.55,-2.35),Vector3(.38,.042,.05),steel)
		part.call(t,Vector3(side*1.3,1.38,-2.35),Vector3(.14,.4,.12),black)
		part.call(t,Vector3(side*1.07,1.33,-1.72),Vector3(.042,.49,.08),black)
		part.call(t,Vector3(side*1.05,1.,-1.24),Vector3(.046,.048,.25),black)
		part.call(t,Vector3(side*1.07,.64,-2.17),Vector3(.43,.1,1.32),black)
		part.call(t,Vector3(side*1.07,.33,-1.1),Vector3(.41,.09,.57),steel)
		part.call(t,Vector3(side*.94,.19,-.54),Vector3(.41,.49,.83),steel)
		for z in [-.8,-.29]:
			part.call(t,Vector3(side*.94,.19,z),Vector3(.43,.51,.052),black)
		for z in [.48,2.175]:
			part.call(t,Vector3(side*1.09,.64,z),Vector3(.41,.09,1.26),black)
			part.call(t,Vector3(side*1.09,.31,z+.63),Vector3(.39,.68,.06),black)
		for i in 7:
			part.call(t,Vector3(side*1.104,1.23,-.81+i*.62),Vector3(.065,.61,.07),steel)
			part.call(t,Vector3(side*1.144,1.065,-.81+i*.62),Vector3(.022,.066,.09),amber)
		part.call(t,Vector3(side*1.09,1.52,1.05),Vector3(.09,.07,3.86),black)
		part.call(t,Vector3(side*.72,.46,-3.125),Vector3(.145,.19,.064),amber)
	var instance := MeshInstance3D.new()
	instance.mesh = t.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.metallic = .35
	mat.roughness = .56
	instance.material_override = mat
	instance.visibility_range_end = 48.
	root.add_child(instance)
