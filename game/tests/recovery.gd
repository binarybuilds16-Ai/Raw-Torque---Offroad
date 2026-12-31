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
	old.erase("reduced_motion")
	var payload := JSON.stringify(old)
	var path := "user://migration-test"
	save.prefix = path
	var file := FileAccess.open(path+".0",FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema":4,"generation":2,"payload":payload,"sha256":("4\n2\n"+payload).sha256_text()}))
	file.close()
	save.restore()
	assert(save.generation==2 and not save.data.blur)
	old.blur = true
	payload = JSON.stringify(old)
	file = FileAccess.open(path+".1",FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema":5,"generation":1,"payload":payload,"sha256":("5\n1\n"+payload).sha256_text()}))
	file.close()
	var migrated: Dictionary = save.read(path+".1")
	assert(migrated.data.blur and not migrated.data.reduced_motion)
	app.action("blur")
	assert(save.data.blur and save.read(path+".1").data.blur)
	app.action("reduced_motion")
	assert(save.data.reduced_motion and not save.data.blur and app.camera.stable)
	app.show_screen("garage")
	assert(Engine.max_fps == 30)
	app.action("rotate")
	app.gallery.update_view(.016)
	assert(app.gallery.view_angle == app.gallery.angle)
	app.action("reduced_motion")
	for i in 3:
		app.action("studio")
		assert(app.gallery.bay.lighting == (i+1)%3)
	assert(not app.camera.stable)
	assert(app.body.dampers[0].mesh == app.gallery.showcase.dampers[1].mesh)
	for i in 4:
		assert(app.Fleet.SPECS[i].valid())
		app.career.save.data.vehicle = i
		app.apply_options()
		assert(app.body.paint_material and app.body.glazing and app.body.hubs.size()==4)
		print(app.Fleet.NAMES[i]," gears ",app.car.spec.gears)
	app.career.save.data.vehicle = 0
	app.apply_options()
	app.action("drive")
	assert(not paused and Engine.max_fps == app.target_fps)
	var control := preload("res://core/adaptive.gd").new()
	var tier_test := 4
	for i in 80: tier_test = control.sample(.04,tier_test,60)
	assert(tier_test == 3)
	for i in 720: tier_test = control.sample(1./60.,tier_test,60)
	assert(tier_test == 3)
	for i in 1500: tier_test = control.sample(1./60.,tier_test,60)
	assert(tier_test == 4)
	print("Frame budget test passed")
	app.career.save.data.weather = 2
	app.set_light(2)
	for tier in range(1,6):
		app.quality(tier)
		assert(app.film.visible == (tier>=3))
		assert(app.beams.visible == (tier>=3))
		assert(app.beams.cones.visible == (tier>=4))
	app.career.save.data.weather = 0
	app.set_light(0)
	assert(not app.beams.visible)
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
	app.car.damage = 35.
	app.car.fuel = 4.
	save.blocked = true
	app.action("service")
	assert(app.menu == "pause" and app.car.damage == 35. and app.car.fuel == 4.)
	save.blocked = false
	app.action("service")
	assert(app.menu.is_empty() and app.car.damage == 0. and app.car.fuel == 65.)
	var ring = app.world.ring
	var garage_cell: Vector2i = ring.planner.chunk_coord(app.world.spawn)
	var original: int = ring.resident[garage_cell].get_child_count()
	assert(ring.resident.size() == 49 and ring.horizon.size() == 130)
	for pad in ["Summit","Salt","Bridge","Garage"]:
		save.data.pad = pad
		app.recover()
		var cell: Vector2i = ring.planner.chunk_coord(app.world.locations[pad])
		assert(ring.resident.has(cell) and not ring.horizon[cell].visible)
		if pad=="Summit": assert(not ring.resident.has(garage_cell) and ring.horizon[garage_cell].visible)
		for frame in 45: await physics_frame
		assert(app.car.position.is_finite() and absf(app.car.position.y-app.world.locations[pad].y)<2.)
		assert(app.car.loads.max()>0 and ring.resident.size()<=ring.planner.MAX_CACHED_CHUNKS)
	assert(ring.resident[garage_cell].get_child_count()==original)
	assert(app.feedback.track.multimesh.visible_instance_count<=app.feedback.PRINT_LIMIT)
	print("Terrain ring verified across Summit, Salt, Bridge and Garage")
	app.career.pending = 80
	app.career.record_ok = true
	app.hud.fingers[2] = "gas"
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(app.menu == "pause" and app.hud.fingers.is_empty())
	assert(not app.career.record_ok and app.career.pending == 0)
	app.show_screen("home")
	app.navigate_back()
	assert(app.menu == "home")
	print("RECOVERY PASSED")
	quit()
