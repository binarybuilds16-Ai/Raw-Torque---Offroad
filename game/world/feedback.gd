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
var previous: = Vector3.INF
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
	var patch: = BoxMesh.new()
	patch.size = Vector3(0.29, 0.014, 0.47)
	patch.material = StandardMaterial3D.new()
	patch.material.albedo_color = Color("533b29")
	track.multimesh.mesh = patch
	track.multimesh.instance_count = 160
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
	var surface: String = car.surface[2]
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
	var stamp: bool = car.position.distance_to(previous) > 0.43 and speed > 0.25
	if stamp: previous = car.position
	for i in [2, 3]:
		var spray = sprays[i - 2]
		spray.emitting = app.tier >= 2 and speed > 1.1 and car.loads[i] > 0 and surface not in ["rock", "asphalt", "ice"]
		spray.color = Color("a8e6de") if profile[4] == "spray" else Color(profile[6])
		spray.global_transform = Transform3D(car.global_basis, car.contact[i] + Vector3.UP * 0.12)
		if stamp and car.loads[i] > 0 and surface in ["mud", "deep_mud", "dirt", "sand", "snow"]:
			track.multimesh.set_instance_transform(tread_index, Transform3D(car.global_basis, car.contact[i] + Vector3.UP * 0.022))
			tread_index = (tread_index + 1) % 160
			track.multimesh.visible_instance_count = mini(160, track.multimesh.visible_instance_count + 1)

func _exit_tree():
	for voice in get_children():
		if voice is AudioStreamPlayer:
			voice.stop()
			voice.stream = null
