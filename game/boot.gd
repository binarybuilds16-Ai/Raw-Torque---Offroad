extends Node
const MAIN: = "res://main.tscn"
const Title = preload("res://ui/intro.gd")
var intro: = Title.new()
var skip: = false
var failed: = false
var active: = true
var game

func _ready():
	var profile := preload("res://core/profile.gd").new()
	profile.restore()
	intro.still = profile.data.reduced_motion
	var layer: = CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	layer.add_child(intro)
	await get_tree().process_frame

	var assets: = ["sky.hdr", "forest_ground_04.jpg", "grass_path_2.jpg", "rocky_terrain.jpg", "wheel.glb", "bog.glb", "mica.glb", "rack.glb", "alder.glb", "tern.glb", "kestrel.glb"]
	var cache: = []
	for asset in assets:
		var path: String = "res://art/" + asset
		if ResourceLoader.load_threaded_request(path) != OK:
			fail()
			return
		while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
		if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_LOADED:
			fail()
			return
		cache.append(ResourceLoader.load_threaded_get(path))
		intro.progress = 0.33 * cache.size() / assets.size()
	intro.stage = "CARVING TRAILS"
	var scene: PackedScene = load(MAIN)
	if not scene:
		fail()
		return
	game = scene.instantiate()
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	game.loading = intro
	get_tree().paused = true
	add_child(game)
	if game.loading != null: await game.built
	game.hud.set_process_input(false)
	intro.progress = 1
	intro.stage = "READY"
	while intro.elapsed < 2.85 and not skip and not intro.still:
		await get_tree().process_frame
	if not intro.still:
		var fade: = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		fade.tween_property(intro, "modulate:a", 0.0, 0.36)
		await fade.finished
	game.hud.set_process_input(true)
	active = false
	layer.queue_free()
	set_process_input(false)

func fail():
	failed = true
	intro.stage = "LOAD FAILED    /    TAP TO RETRY"

func _input(event):
	if not active: return
	if (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey) and event.pressed:
		if failed:
			get_tree().reload_current_scene()
		else:
			skip = true
			intro.skip = true
	get_viewport().set_input_as_handled()
