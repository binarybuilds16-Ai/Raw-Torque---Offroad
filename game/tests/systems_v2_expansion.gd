extends SceneTree

# Headless automated verification for Raw Torque : Offroad 2.0 Phases 11-13.

const Regions = preload("res://world/regions/region_registry.gd")
const TrafficSim = preload("res://ai/traffic_sim.gd")
const WorldState = preload("res://storage/world_state.gd")
const DynamicEnv = preload("res://world/dynamic_environment.gd")
const AudioDir = preload("res://audio/audio_director.gd")
const OptionalServices = preload("res://services/optional_services.gd")

func _initialize():
	test_regions()
	test_ai_and_persistence()
	test_weather_audio_and_services()
	print("SYSTEMS_V2_EXPANSION PASSED")
	quit()

func test_regions():
	assert(Regions.valid(), "Wild Frontier regions must have valid bidirectional links")
	assert(Regions.REGIONS.size() == 8)
	assert(Regions.total_target_km2() >= 9.0 and Regions.total_target_km2() <= 16.0)
	var starter := Regions.unlocked_for_level(1)
	assert("mossgate_forest" in starter and "frontier_village" in starter)
	var endgame := Regions.unlocked_for_level(60)
	assert(endgame.size() == 8 and "frostpeak" in endgame)

func test_ai_and_persistence():
	var ai := TrafficSim.new()
	ai.spawn("civilian_traffic", "mossgate_forest", Vector3(0, 0, 10), Vector3.FORWARD, 5.0)
	ai.spawn("logging_truck", "iron_ridge", Vector3(0, 0, 100), Vector3.FORWARD, 4.0)
	ai.spawn("cargo_contractor", "redstone_canyon", Vector3(0, 0, 220), Vector3.FORWARD, 6.0)
	ai.spawn("stranded_vehicle", "mud_basin", Vector3(0, 0, 500))
	var counts := ai.step(Vector3.ZERO, 1.0)
	assert(counts.nearby == 1 and counts.medium == 1 and counts.distant == 1 and counts.unloaded == 1)
	assert(ai.serialize().size() == 4)

	var ws := WorldState.new()
	ws.mark_explored(Vector2i(1, -2))
	ws.record_displaced("log_01", Vector3(12.3, 1.0, -4.5))
	ws.record_infra_damage("bridge_01", 25.0)
	assert(ws.add_reputation("mossgate_forest", 50) == 50)
	var data := ws.to_dict()
	var ws2 := WorldState.new()
	assert(ws2.from_dict(data))
	assert(ws2.explored_chunks.has("1,-2") and ws2.region_reputation["mossgate_forest"] == 50)
	assert(not ws2.from_dict({"world_schema": 99}))

func test_weather_audio_and_services():
	var env := DynamicEnv.new()
	assert(env.set_weather("storm"))
	assert(not env.set_weather("volcano"))
	env.time_hours = 6.2
	assert(env.day_phase() == "sunrise")
	env.step(10.0)
	assert(env.wetness > 0.0 and env.traction_multiplier() < 1.0)
	env.time_hours = 23.0
	assert(env.day_phase() == "night" and env.sun_elevation_deg() < 0.0)

	assert(AudioDir.channels_valid())
	assert(AudioDir.engine_pitch(5600.0) > AudioDir.engine_pitch(800.0))
	assert(AudioDir.surface_cue("water", 0.1, 0.3).channel == "water_splash")
	assert(AudioDir.surface_cue("deep_mud", 0.8, 0.0).channel == "mud_splash")

	assert(not OptionalServices.online_enabled(), "Online services must stay disabled by default")
	assert(OptionalServices.sync_status() == "offline_only")
	var conflict := OptionalServices.resolve_save_conflict({"generation": 2, "sha256": "abc"}, {"generation": 3, "sha256": "def"})
	assert(conflict.winner == "remote")
	var tie := OptionalServices.resolve_save_conflict({"generation": 4, "sha256": "abc"}, {"generation": 4, "sha256": ""})
	assert(tie.winner == "local")
	OptionalServices.clear_queue()
	assert(OptionalServices.queue_score("vs_01_first_tracks", 420, "Gold"))
	assert(OptionalServices.flush_queue_offline() == 1)
	assert(OptionalServices.entitlement_active("kestrel", ["kestrel"]))
	assert(not OptionalServices.entitlement_active("ocean", ["kestrel"]))

	var VM = preload("res://physics/vehicle_meshes.gd")
	for m in [4, 5, 6, 7]:
		var shell: Node3D = VM.build(m)
		var found_paint := false
		var found_glass := false
		for child in shell.get_children():
			if child is MeshInstance3D and child.mesh and child.mesh.surface_get_material(0):
				var nm: String = child.mesh.surface_get_material(0).resource_name
				if nm.begins_with("Paint"): found_paint = true
				if nm.begins_with("Glass"): found_glass = true
		assert(found_paint and found_glass, "Procedural mesh %d missing Paint/Glass surfaces" % m)
		shell.free()
