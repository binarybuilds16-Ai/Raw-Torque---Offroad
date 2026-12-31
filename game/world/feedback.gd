extends Node3D
const S = preload("res://world/shapes.gd")
const Profiles = preload("res://world/surfaces.gd")
var app
var car
var cable
var engine
var tyre
var wind
var spool
var birds
var voices: = []
var hit
var tick
var cursor: = 0
var last_gear: = 1
var last_surface: = ""
var prints: Array[Vector3] = []
const PRINT_LIMIT := 320
var track
var tread_index: = 0
var sprays: = []
var cooldown: = 0.0
var rng: = RandomNumberGenerator.new()


func wave(kind: String, duration: float, loop: bool) -> AudioStreamWAV:
	var stream: = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 16000
	var bytes: = PackedByteArray()
	var count: = int(stream.mix_rate * duration)
	bytes.resize(count * 2)
	var noise: = 0.0
	for i in count:
		var t: = float(i) / stream.mix_rate
		noise = lerpf(noise, rng.randf_range(-1, 1), 0.16)
		var v: = 0.0
		match kind:
			"motor": v = sin(TAU * t * 48) * 0.31 + sin(TAU * t * 96) * 0.23 + sin(TAU * t * 144) * 0.09 + noise * 0.42
			"wind": v = noise * 0.38 * (0.7 + sin(TAU * t) * 0.27)
			"grit": v = noise * (0.6 + sin(TAU * t * 23) * 0.29)
			"spool": v = 0.2 * sin(TAU * t * 330) + 0.08 * sin(TAU * t * 660) + noise * 0.18
			"birds": v = 0.12 * sin(TAU * t * (1250 + 170 * t)) * exp( - pow((t - 0.22) * 16, 2))
			"hit": v = (sin(TAU * 82 * t) * 0.43 + noise) * exp( - t * 21)
			"tick": v = 0.29 * sin(TAU * 570 * t) * exp( - t * 40)
		bytes.encode_s16(2 * i, int(clampf(v, -1, 1) * 31000))
	stream.data = bytes
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count
	return stream

func player(kind: = "") -> AudioStreamPlayer:
	var voice: = AudioStreamPlayer.new()
	add_child(voice)
	if kind != "":
		voice.stream = wave(kind, 2.0 if kind == "birds" else 1.0, true)
		voice.volume_db = -60
		if AudioServer.get_driver_name() != "Dummy": voice.play()
	else:
		voice.process_mode = Node.PROCESS_MODE_ALWAYS
	return voice

func cue(pitch: float, volume: = -11.0, menu: = false):
	var voice = voices[cursor]
	cursor = (cursor + 1) % voices.size()
	voice.stream = tick if menu else hit
	voice.pitch_scale = pitch
	voice.volume_db = volume
	if AudioServer.get_driver_name() != "Dummy": voice.play()

func _ready():
	app = get_parent()
	car = app.car
	rng.seed = 18
	engine = player("motor")
	tyre = player("grit")
	wind = player("wind")
	birds = player("birds")
	spool = player("spool")
	hit = wave("hit", 0.32, false)
	tick = wave("tick", 0.13, false)
	for i in 5: voices.append(player())
	cable = S.box(self, Vector3.ZERO, Vector3.ONE, Color("e9ab44"))
	cable.visible = false
	track = MultiMeshInstance3D.new()
	track.multimesh = MultiMesh.new()
	track.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		for row in 3:
			var a := Vector3(.013*side,0,row*.124-.14)
			var b := a+Vector3(.138*side,0,.067)
			var rise := Vector3.BACK*.068
			for v in [a,b,a+rise,a+rise,b,b+rise]: tool.add_vertex(v)
	var patch := tool.commit()
	var rubber := StandardMaterial3D.new()
	rubber.cull_mode = BaseMaterial3D.CULL_DISABLED
	rubber.albedo_color = Color("362617ac")
	rubber.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	patch.surface_set_material(0,rubber)
	track.cast_shadow = 0
	track.multimesh.mesh = patch
	track.multimesh.instance_count = PRINT_LIMIT
	track.multimesh.visible_instance_count = 0
	add_child(track)
	for i in [2, 3]:
		var spray: = CPUParticles3D.new()
		spray.amount = 22
		spray.lifetime = 0.52
		spray.local_coords = false
		spray.direction = Vector3(0, 0.68, 1)
		spray.spread = 39
		spray.initial_velocity_min = 1.2
		spray.initial_velocity_max = 3.9
		spray.scale_amount_min = 0.035
		spray.scale_amount_max = 0.105
		spray.mesh = BoxMesh.new()
		spray.mesh.material = StandardMaterial3D.new()
		spray.mesh.material.vertex_color_use_as_albedo = true
		spray.emitting = false
		add_child(spray)
		sprays.append(spray)

func _process(dt):
	var speed: float = car.linear_velocity.length()
	engine.pitch_scale = lerpf(engine.pitch_scale, car.rpm / 1400, 1 - exp( - dt * 8))
	engine.volume_db = -18 + car.throttle * 7
	wind.volume_db = linear_to_db(minf(speed * 0.008, 0.25))
	birds.volume_db = -17 if not app.lab and speed < 2 else -65
	spool.volume_db = -18 if car.anchor.is_finite() else -70
	var surface: String = car.surface.back()
	var profile: Array = Profiles.DATA.get(surface, Profiles.DATA.dirt)
	tyre.pitch_scale = {"splash": 1.7, "squelch": 0.55, "crunch": 1.2, "hiss": 2.0, "grind": 0.78, "hum": 0.45}[profile[5]]
	tyre.volume_db = linear_to_db(minf(speed * 0.042, 0.4)) if surface != "" else -70
	cooldown -= dt
	if last_gear != car.gear:
		cue(0.78)
		last_gear = car.gear
	if car.loads.max() > 11500 and cooldown <= 0:
		cue(0.6)
		cooldown = 0.3
	if surface != last_surface and surface in ["mud", "deep_mud", "water"]: cue(1.4)
	last_surface = surface
	cable.visible = car.anchor.is_finite()
	if cable.visible:
		var start: Vector3 = car.to_global(Vector3(0, 0, -2.18))
		cable.position = (start + car.anchor) * 0.5
		cable.look_at(car.anchor)
		cable.scale = Vector3(0.035, 0.035, maxf(0.01, start.distance_to(car.anchor)))
	if prints.size() != car.wheel_count:
		prints.resize(car.wheel_count)
		prints.fill(Vector3.INF)
	for i in car.wheel_count:
		var kind: String = car.surface[i]
		var pos: Vector3 = car.contact[i]
		var rear: int = i - (car.wheel_count - 2)
		if rear >= 0:
			var spray = sprays[rear]
			spray.emitting = app.tier >= 2 and speed > 1.1 and car.loads[i] > 0 and kind not in ["rock","asphalt","ice"]
			if spray.emitting:
				var material: Array = Profiles.DATA.get(kind,Profiles.DATA.dirt)
				spray.color = Color("a8e6de") if material[4] == "spray" else Color(material[6])
				spray.global_transform = Transform3D(car.global_basis,pos+Vector3.UP*.12)
		if car.loads[i] <= 0 or kind not in ["mud","deep_mud","dirt","sand","snow"]:
			prints[i] = Vector3.INF
			continue
		var gap := prints[i].distance_to(pos)
		if gap < .36 or speed < .25: continue
		var up: Vector3 = car.normals[i]
		if gap < 2.:
			var direction := (pos-prints[i]).slide(up)
			if direction.length_squared() > .01:
				var z := direction.normalized()
				var basis := Basis(up.cross(z),up,z)
				var count := clampi(roundi(gap/.36),1,5)
				for k in count:
					var point := prints[i].lerp(pos,(k+.5)/count)+up*.018
					track.multimesh.set_instance_transform(tread_index,Transform3D(basis,point))
					tread_index = (tread_index+1)%PRINT_LIMIT
					track.multimesh.visible_instance_count = mini(PRINT_LIMIT,track.multimesh.visible_instance_count+1)
		prints[i] = pos

func _exit_tree():
	for voice in get_children():
		if voice is AudioStreamPlayer:
			voice.stop()
			voice.stream = null
