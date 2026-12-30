extends SceneTree

# Comprehensive headless test suite covering Raw Torque : Offroad 2.0 Phases 0-10.

const EngineMod = preload("res://physics/drivetrain/engine.gd")
const TransMod = preload("res://physics/drivetrain/transmission.gd")
const SuspMod = preload("res://physics/suspension/suspension.gd")
const TyreMod = preload("res://physics/tyres/tyre_model.gd")
const RecoveryMod = preload("res://physics/recovery/winch_damage.gd")
const Fleet = preload("res://physics/fleet.gd")
const ControlConfig = preload("res://controls/control_config.gd")
const Deformation = preload("res://terrain/deformation.gd")
const ObstacleLibrary = preload("res://world/obstacles/obstacle_library.gd")
const QualityPresets = preload("res://graphics/quality_presets.gd")
const ChunkStreamer = preload("res://world/streaming/chunk_streamer.gd")
const Customization = preload("res://garage/customization.gd")
const ChallengeCatalog = preload("res://missions/challenge_catalog.gd")
const Economy = preload("res://core/economy.gd")
const Surfaces = preload("res://world/surfaces.gd")

func _initialize():
	test_fleet_and_6x6()
	test_drivetrain_and_diffs()
	test_tyres_and_recovery()
	test_controls_and_graphics()
	test_deformation_and_obstacles()
	test_chunk_streamer()
	test_customization_and_challenges()
	print("SYSTEMS_V2 PASSED")
	quit()

func test_fleet_and_6x6():
	assert(Fleet.SPECS.size() == 8, "Expected 8 vehicles in Fleet")
	for i in Fleet.SPECS.size():
		assert(Fleet.SPECS[i].valid(), "Invalid spec for " + Fleet.NAMES[i])
	var atlas = Fleet.SPECS[5]
	assert(atlas.wheel_count == 6 and atlas.drivetrain == "6WD")
	var mounts := SuspMod.build_mounts(atlas)
	assert(mounts.size() == 6, "6x6 must generate 6 wheel mounts")
	var loads := [5000.0, 5000.0, 5000.0, 5000.0, 5000.0, 5000.0]
	var travel := [0.1, -0.05, 0.12, 0.02, 0.08, -0.02]
	SuspMod.apply_anti_roll(loads, travel, 6, true)
	assert(loads[2] > loads[3] and loads[4] > loads[5])

func test_drivetrain_and_diffs():
	var mica = Fleet.SPECS[0]
	var rpm := EngineMod.update_rpm(800.0, 20.0, 12.0, 0.5)
	assert(rpm > 800.0 and rpm <= EngineMod.CUTOFF_RPM)
	var tq := EngineMod.compute_output_torque(mica, 2400.0, 12.0, 1.0, 1.0, false, 1.0)
	assert(tq > 0.0)
	var f_casual := EngineMod.consume_fuel(65.0, tq, 20.0, 1.0, false, 0.5)
	var f_sim := EngineMod.consume_fuel(65.0, tq, 20.0, 1.0, true, 0.5)
	assert(f_sim < f_casual, "Simulation mode with cargo should consume more fuel")
	assert(TransMod.manual_shift(mica, 1, 1) == 2)
	assert(TransMod.manual_shift(mica, 1, -1) == 1)
	var fwd := TransMod.driven_wheels(4, "FWD", false)
	assert(fwd[0] and fwd[1] and not fwd[2] and not fwd[3])
	var spin := [10.0, 2.0, 14.0, 4.0, 12.0, 6.0]
	TransMod.apply_diff_locks(spin, true, true, true, 6)
	assert(absf(spin[0] - spin[1]) < 8.0 and absf(spin[2] - spin[3]) < 10.0)

func test_tyres_and_recovery():
	var sand_lo := TyreMod.pressure_grip_multiplier("sand", 14.0)
	var sand_hi := TyreMod.pressure_grip_multiplier("sand", 32.0)
	assert(sand_lo > sand_hi, "Lower tyre pressure must improve sand grip")
	var res := TyreMod.solve_wheel(
		4000.0, 2.0, 0.3, 6.0, 400.0, 0.0, 0.405,
		Surfaces.DATA["mud"], "mud", 1.0, 0.04, 0.05, 0.4,
		0.0, false, 1600.0, 0.0, 20.0, 1.0 / 60.0
	)
	assert(is_finite(res.spin) and is_finite(res.force) and res.water_drag > 0.0 and res.buoyancy > 0.0)
	var anchor := RecoveryMod.find_anchor(Vector3.ZERO, [Vector3(0, 0, 12), Vector3(0, 0, 50)])
	assert(anchor.is_finite() and anchor.z == 12.0)
	var wf := RecoveryMod.winch_force(Vector3.ZERO, anchor, Vector3.ZERO, 1.5)
	assert(wf.length() > RecoveryMod.WINCH_MAX_FORCE)
	var comps := RecoveryMod.default_components()
	RecoveryMod.apply_impact_damage(comps, 10.0, true)
	assert(comps.hull > 0.0 and comps.engine > 0.0 and comps.suspension > 0.0)

func test_controls_and_graphics():
	var cfg := ControlConfig.new()
	cfg.apply({"button_scale": 9.0, "left_handed": true, "button_opacity": 0.1})
	assert(cfg.valid() and cfg.data.button_scale == 1.4 and cfg.data.button_opacity == 0.35 and cfg.data.left_handed)
	assert(QualityPresets.valid())
	assert(QualityPresets.for_tier(1).name == "Potato" and QualityPresets.for_tier(6).name == "Ultra")

func test_deformation_and_obstacles():
	var def := Deformation.new()
	var pos := Vector3(10.0, 0.0, 12.0)
	var d1 := def.deform(pos, "deep_mud", 0.8, 6000.0, 1.0)
	assert(d1 > 0.0 and def.depth_at(pos) == d1)
	var rock_d := def.deform(Vector3(30, 0, 30), "rock", 0.9, 6000.0, 1.0)
	assert(rock_d == 0.0, "Rock should not deform")
	var saved := def.serialize_chunk(Vector2(0, 0), 80.0)
	assert(not saved.is_empty())
	def.clear()
	assert(def.depth_at(pos) == 0.0)
	def.restore_chunk(saved)
	assert(def.depth_at(pos) > 0.0)
	assert(ObstacleLibrary.valid(), "Obstacle library validation failed")
	assert(ObstacleLibrary.by_difficulty(4, 5).size() >= 4)

func test_chunk_streamer():
	var streamer := ChunkStreamer.new()
	var s1 := streamer.update(Vector3(0, 0, 0), Vector3(0, 0, -15))
	assert(s1.count > 0 and s1.predicted.y < s1.center.y)
	var s2 := streamer.update(Vector3(400, 0, -400), Vector3.ZERO)
	assert(s2.unloaded.size() > 0 and s2.count <= ChunkStreamer.MAX_CACHED_CHUNKS)

func test_customization_and_challenges():
	assert(Customization.category_count() == 10)
	var modded := Customization.apply_upgrades(1600.0, 1.0, 1.0, ["tyre_mt", "ecu_torque", "skid_plate"])
	assert(modded.mass_kg > 1600.0 and modded.grip > 1.2 and modded.torque_gain > 1.1 and modded.damage_mult < 1.0)
	assert(ChallengeCatalog.valid(), "Challenge catalog must contain 100 valid challenges")
	assert(ChallengeCatalog.VERTICAL_SLICE_10.size() == 10)
	var p1 := ChallengeCatalog.generate_procedural(42)
	var p2 := ChallengeCatalog.generate_procedural(42)
	assert(p1.id == p2.id and p1.credits == p2.credits, "Procedural challenges must be deterministic")
	assert(Economy.level({"xp": 15000}) == 60)
	assert(Economy.rating(80, 100) == "Gold")
	assert(Economy.rating(110, 100) == "Silver")
	assert(Economy.rating(150, 100) == "Bronze")
