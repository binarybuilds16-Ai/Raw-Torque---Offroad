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
	# Load a checksummed schema 4 fixture and exercise the new toggle.
	var save = app.career.save
	var old = save.data.duplicate(true)
	old.erase("blur")
	var payload := JSON.stringify(old)
	var path := "user://migration-test"
	save.prefix = path
	var file := FileAccess.open(path+".0",FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema":4,"generation":2,"payload":payload,"sha256":("4\n2\n"+payload).sha256_text()}))
	file.close()
	save.restore()
	assert(save.generation==2 and not save.data.blur)
	app.action("blur")
	assert(save.data.blur and save.read(path+".1").data.blur)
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
	for tier in range(1,6):
		app.quality(tier)
		assert(app.film.visible == (tier>=3))
	app.camera.position = Vector3(0,3,64)
	app.camera.look_at(Vector3(0,.32,56))
	app.river.sync(app.camera,5)
	assert(app.river.active)
	app.quality(2)
	assert(not app.river.active)
	app.camera.snap()
	app.quality(3)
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
