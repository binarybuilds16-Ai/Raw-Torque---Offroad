extends SceneTree

# Repeatable headless benchmark harness for Raw Torque : Offroad 2.0 (Phase 1).
# Run from repo root:
#   godot --headless --path game --fixed-fps 60 --script ../benchmarks/bench_runner.gd

func _initialize():
	run.call_deferred()

func percentile(values: Array, p: float) -> float:
	if values.is_empty(): return 0.0
	var idx := clampi(int(floor((values.size() - 1) * p)), 0, values.size() - 1)
	return float(values[idx])

func run():
	var load_start := Time.get_ticks_usec()
	var boot = preload("res://boot.tscn").instantiate()
	root.add_child(boot)
	boot.skip = true
	for i in 1800:
		await process_frame
		if not boot.active or boot.failed: break
	assert(not boot.active and not boot.failed, "Boot failed during benchmark")
	var load_ms := (Time.get_ticks_usec() - load_start) / 1000.0
	var app = boot.game
	app.action("drive")

	var scenarios := [
		{"name": "stationary", "frames": 60, "gas": 0.0, "weather": 0, "low": false},
		{"name": "forest_drive", "frames": 90, "gas": 0.85, "weather": 0, "low": false},
		{"name": "low_crawl", "frames": 90, "gas": 0.65, "weather": 0, "low": true},
		{"name": "rain_headlights", "frames": 60, "gas": 0.5, "weather": 1, "low": false},
	]

	var results := []
	for s in scenarios:
		app.career.save.data.weather = s.weather
		app.set_light(2 if s.weather == 1 else 0)
		app.car.low = s.low
		app.hud.fingers.clear()
		if s.gas > 0.0: app.hud.fingers[1] = "gas"
		var solver_times: Array = []
		var frame_times: Array = []
		var last_t := Time.get_ticks_usec()
		for f in s.frames:
			await physics_frame
			var now := Time.get_ticks_usec()
			frame_times.append((now - last_t) / 1000.0)
			last_t = now
			solver_times.append(float(app.car.solver_us))
		solver_times.sort()
		frame_times.sort()
		var avg_solver := 0.0
		for v in solver_times: avg_solver += v
		avg_solver /= maxf(1.0, solver_times.size())
		var avg_frame := 0.0
		for v in frame_times: avg_frame += v
		avg_frame /= maxf(1.0, frame_times.size())
		results.append({
			"scenario": s.name,
			"frames": s.frames,
			"avg_solver_us": snappedf(avg_solver, 0.1),
			"p95_solver_us": snappedf(percentile(solver_times, 0.95), 0.1),
			"p99_solver_us": snappedf(percentile(solver_times, 0.99), 0.1),
			"avg_frame_ms": snappedf(avg_frame, 0.01),
			"p99_frame_ms": snappedf(percentile(frame_times, 0.99), 0.01),
		})

	app.hud.fingers.clear()
	app.career.save.data.weather = 0
	app.set_light(0)

	var report := {
		"engine": Engine.get_version_info().string,
		"mode": "headless_desktop",
		"load_ms": snappedf(load_ms, 0.1),
		"static_mem_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0), 0.01),
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"physics_3d_bodies": int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)),
		"scenarios": results,
		"android_device_verified": false
	}
	print("BENCHMARK_JSON=" + JSON.stringify(report))
	print("BENCHMARK PASSED")
	quit()
