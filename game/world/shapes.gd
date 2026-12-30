extends RefCounted

static func mesh(parent: Node3D, geometry: PrimitiveMesh, pos: Vector3, tint: Color) -> MeshInstance3D:
	var item: = MeshInstance3D.new()
	item.mesh = geometry
	var material: = StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	if tint.a < 1: material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	item.material_override = material
	item.position = pos
	parent.add_child(item)
	return item

static func box(parent, pos: Vector3, size: Vector3, tint: Color):
	var b: = BoxMesh.new()
	b.size = size
	return mesh(parent, b, pos, tint)

static func block(parent, pos: Vector3, size: Vector3, tint: Color, kind: = "rock") -> StaticBody3D:
	var b: = StaticBody3D.new()
	parent.add_child(b)
	b.position = pos
	b.set_meta("surface", kind)
	var shape: = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	b.add_child(shape)
	box(b, Vector3.ZERO, size, tint)
	return b
