extends RefCounted
const Pines = preload("res://world/pines.gd")
const Lodge = preload("res://world/lodge.gd")

# Keep the bridge approaches fixed while bending the shallows around gravel bars.
static func bend(x: float) -> float:
	return (sin(x*.115)*2.7 + sin(x*.27)*.65)*smoothstep(5.,24.,absf(x-72.))

static func river() -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 401:
		var x := i*2.-400.
		for side in [-1.,1.]:
			tool.set_normal(Vector3.UP)
			tool.add_vertex(Vector3(x,0,bend(x)+side*10.))
		if i:
			var n := 2*i
			for k in [n-2,n,n-1,n-1,n,n+1]: tool.add_index(k)
	var water := MeshInstance3D.new()
	water.mesh = tool.commit()
	water.position = Vector3(0,.32,56)
	return water

static func bridge_details(bridge: Node3D):
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.,1.]:
		var x: float = 3.38*side
		for i in 14:
			var z := i*1.94-12.61
			Lodge.board(tool,Vector3(x,.28,z),Vector3(.22,1.96,.22),Color("594331"))
			Lodge.board(tool,Vector3(x,1.19,z),Vector3(.24,.13,.24),Color("ecaa42"))
			Lodge.board(tool,Vector3(x,.33,z),Vector3(.24,.14,.24),Color("343835"))
		for y in [.54,1.04]:
			Lodge.board(tool,Vector3(x,y,0),Vector3(.16,.14,26),Color("946945"))
		for z in [-9,-3,3,9]:
			Lodge.board(tool,Vector3(side*2.3,-.55,z),Vector3(.37,1.65,.38),Color("493628"))
			Lodge.board(tool,Vector3(side*2.7,-.16,z),Vector3(.18,1.45,.18),Color("644733"),-side*.72)
		Lodge.board(tool,Vector3(side*2.3,-.13,0),Vector3(.32,.4,26),Color("633f29"))
	var mesh := MeshInstance3D.new()
	mesh.mesh = tool.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mesh.material_override = mat
	bridge.add_child(mesh)

static func shoreline(world, stone: Mesh):
	var rng := RandomNumberGenerator.new()
	rng.seed = 195
	for i in range(-2,4):
		var poses := []
		for j in 58:
			var x := rng.randf_range(i*36.,(i+1)*36.)
			var d := 94.-bend(x)+rng.randf_range(6.7,10.2)*(-1 if j%2 else 1)
			if world.margin(x,d)<5.: continue
			var r := rng.randf_range(.13,.61)
			var b := Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3(r,r*.54,r*.84))
			poses.append(Transform3D(b,world.at(x,d,-.04)))
		Pines.batch(world,stone,poses,112.)
