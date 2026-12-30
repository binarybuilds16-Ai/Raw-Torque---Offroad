extends Node3D

var batches := {}
var materials := {}

func surface(hex: String, metal := 0., rough := .62, glow := 0.) -> StandardMaterial3D:
	var key := [hex,metal,rough,glow]
	if not materials.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(hex)
		m.metallic = metal
		m.roughness = rough
		m.emission_enabled = glow > 0
		m.emission = Color(hex)
		m.emission_energy_multiplier = glow
		materials[key] = m
	return materials[key]

func part(mat: Material, pos: Vector3, size: Vector3, shape := "box", angles := Vector3.ZERO) -> void:
	var key := [mat,shape]
	if not batches.has(key):
		batches[key] = []
	batches[key].append(Transform3D(Basis.from_euler(angles).scaled_local(size),pos))

func bake() -> void:
	for key in batches:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		if key[1] == "box":
			mm.mesh = BoxMesh.new()
		else:
			var cylinder := CylinderMesh.new()
			cylinder.height = 1
			cylinder.radial_segments = 9 if key[1] == "pine" else 32
			if key[1] == "pine":
				cylinder.top_radius = 0
			mm.mesh = cylinder
		mm.mesh.material = key[0]
		mm.instance_count = batches[key].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,batches[key][i])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = mm
		add_child(instance)
	batches.clear()

func truck() -> void:
	var paint := surface("cd5421",.57,.25)
	var rubber := surface("16181c")
	var trim := surface("31363a",.54,.38)
	var steel := surface("aeb5bc",.87,.23)
	var glass := surface("182732",.39,.12)
	var led := surface("ffedc4",.08,.18,2.)
	var red := surface("ff2411",.12,.25,1.7)
	part(trim,Vector3(0,.51,0),Vector3(1.47,.32,4.24))
	part(paint,Vector3(0,.96,0),Vector3(1.92,.68,4.32))
	part(glass,Vector3(0,1.68,.54),Vector3(1.76,.78,2.96))
	part(paint,Vector3(0,2.08,.54),Vector3(1.87,.12,3.12))
	part(paint,Vector3(0,1.32,-1.57),Vector3(1.79,.105,1.24))
	part(rubber,Vector3(0,1,-2.173),Vector3(1.81,.54,.06))
	for i in 15:
		part(steel,Vector3((i-7)*.075,1,-2.21),Vector3(.032,.39,.04))
	for side in [-1.,1.]:
		part(trim,Vector3(0,.56,side*2.18),Vector3(2.07,.21,.26))
		part(steel,Vector3(0,.48,side*2.305),Vector3(.99,.14,.055))
		part(led,Vector3(.732*side,1.04,-2.22),Vector3(.28,.05,.28),"disc",Vector3(PI/2,0,0))
		part(red,Vector3(.79*side,1.03,2.178),Vector3(.23,.42,.05))
		part(trim,Vector3(.76*side,2.19,.53),Vector3(.055,.09,2.7))
		for z in [-.91,.12,1.15,2.]:
			part(paint,Vector3(.873*side,1.67,z),Vector3(.08,.79,.095))
		for z in [-.13,.91]:
			part(trim,Vector3(.975*side,1.21,z),Vector3(.064,.055,.206))
		part(trim,Vector3(side,1.54,-.84),Vector3(.32,.175,.146))
		part(trim,Vector3(side,.52,0),Vector3(.21,.08,1.82))
		for z in [-1.39,1.39]:
			part(trim,Vector3(.97*side,1.09,z),Vector3(.28,.14,1.16))
			var center := Vector3(side,.49,z)
			var axis := Vector3(0,0,PI/2)
			part(rubber,center,Vector3(.94,.38,.94),"disc",axis)
			part(steel,center+Vector3(.19*side,0,0),Vector3(.56,.03,.56),"disc",axis)
			part(trim,center+Vector3(.21*side,0,0),Vector3(.46,.04,.46),"disc",axis)
			for i in 24:
				var a := i*TAU/24
				var radial := Vector3(0,cos(a),sin(a))
				part(rubber,center+radial*.47,Vector3(.39,.044,.076),"box",Vector3(a,0,0))
				if i%3==0:
					part(steel,center+Vector3(.24*side,0,0)+radial*.138,Vector3(.03,.205,.052),"box",Vector3(a,0,0))
	part(rubber,Vector3(0,1.28,2.3),Vector3(.94,.34,.94),"disc",Vector3(PI/2,0,0))
	part(steel,Vector3(0,1.28,2.49),Vector3(.49,.06,.49),"disc",Vector3(PI/2,0,0))
	bake()

func street() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 240
	var steel := surface("535c61",.67,.38)
	var led := surface("ffd494",0.,.35,2.)
	for s in [-1.,1.]:
		for i in 14:
			var z := 24.-16*i
			part(steel,Vector3(5.1*s,2.7,z),Vector3(.13,5.4,.13))
			part(steel,Vector3(4.46*s,5.4,z),Vector3(1.5,.13,.16))
			part(led,Vector3(3.94*s,5.31,z),Vector3(.82,.08,.32))
			part(surface("85807a"),Vector3(4.58*s,.09,z),Vector3(.24,.18,15.95))
			if i%3==1:
				var x: float = 10*s
				part(surface("584840"),Vector3(x,1.75,z),Vector3(6,3.5,8))
				part(steel,Vector3(x,3.55,z),Vector3(6.5,.22,8.6))
				for w in [-2.,0.,2.]:
					part(led,Vector3(x-3*s,1.9,z+w),Vector3(.035,1.,1.49))
					part(steel,Vector3(x-3.04*s,1.9,z+w),Vector3(.08,1.1,.08))
		for i in 540:
			var pos := Vector3(rng.randf_range(7,48)*s,0,rng.randf_range(-195,32))
			if absf(pos.z-8.-48.*roundf((pos.z-8.)/48.))<5 and absf(pos.x)<15:
				continue
			var h := rng.randf_range(4,16)
			part(surface("473932"),pos+Vector3.UP*h*.23,Vector3(.3,h*.46,.3))
			for j in 3:
				var r := h*(.38-.066*j)
				part(surface(["183136","1f403d","30554b"][j]),pos+Vector3.UP*h*(.42+.18*j),Vector3(r,h*.48,r),"pine")
	bake()
