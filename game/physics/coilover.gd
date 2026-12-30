extends RefCounted

# Normalized length along Y. The hub and chassis mounts drive the scale.
static var shared: ArrayMesh

static func mesh() -> ArrayMesh:
	if shared: return shared
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var orange := Color("f79922")
	var metal := Color("b8ced8")
	var black := Color("1f252c")
	var cursor := 0
	# Chamfered spring seats, dust sleeve and polished piston.
	var rings := [
		[-.50,.04,black],[-.47,.052,black],[-.43,.052,black],[-.415,.024,metal],
		[-.365,.024,metal],[-.355,.082,black],[-.33,.086,black],[-.309,.076,metal],
		[-.305,.022,metal],[-.08,.022,metal],[-.075,.043,black],[.285,.043,black],
		[.29,.075,metal],[.315,.086,black],[.34,.08,black],[.345,.041,black],
		[.46,.041,black],[.50,.031,metal]]
	for i in rings.size():
		var ring: Array = rings[i]
		for j in 13:
			var a := TAU*j/12.
			var radial := Vector3(cos(a),0,sin(a))
			tool.set_color(ring[2])
			tool.set_normal(radial)
			tool.add_vertex(radial*ring[1]+Vector3.UP*ring[0])
			if i and j: quad(tool,cursor,13)
			cursor += 1
	for i in 85:
		var t := i/84.
		var a := TAU*6*t
		var radial := Vector3(cos(a),0,sin(a))
		var center := radial*.064+Vector3.UP*lerpf(-.30,.29,t)
		for j in 7:
			var b := TAU*j/6.
			var n := radial*cos(b)+Vector3.UP*sin(b)
			tool.set_color(orange)
			tool.set_normal(n)
			tool.add_vertex(center+n*.011)
			if i and j: quad(tool,cursor,7)
			cursor += 1
	shared = tool.commit()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.metallic = .51
	finish.roughness = .29
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	shared.surface_set_material(0,finish)
	return shared

static func quad(tool: SurfaceTool, end: int, stride: int):
	for index in [end-stride-1,end-1,end,end-stride-1,end,end-stride]:
		tool.add_index(index)
