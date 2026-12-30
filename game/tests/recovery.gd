extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var boot = preload("res://boot.tscn").instantiate()
	root.add_child(boot)
	boot.skip = true
	for i in 1800:
		await process_frame
		if not boot.active or boot.failed: break
	assert(not boot.active and not boot.failed)
	var app = boot.game
	assert(app.menu == "home" and app.world.locations.size() >= 16)
	assert(app.career.save.valid(app.career.save.data))
	print("Home ready with ",app.world.locations.size()," locations")
	app.show_screen("garage")
	for i in 4:
		assert(app.Fleet.SPECS[i].valid())
		app.career.save.data.vehicle = i
		app.apply_options()
		assert(app.body.paint_material and app.body.glazing and app.body.hubs.size()==4)
		print(app.Fleet.NAMES[i]," gears ",app.car.spec.gears)
	app.career.save.data.vehicle = 0
	app.apply_options()
	app.action("drive")
	assert(not paused)
	for frame in 100: await physics_frame
	var start: Vector3 = app.car.position
	app.hud.fingers[1] = "gas"
	for frame in 150: await physics_frame
	print("Travel ", start.distance_to(app.car.position)," m, speed ",app.car.linear_velocity.length())
	assert(app.car.position.is_finite() and start.distance_to(app.car.position)>1)
	app.action("reset")
	app.show_screen("pause")
	assert(paused)
	print("RECOVERY PASSED")
	quit()
