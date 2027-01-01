extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var app = preload("res://main.tscn").instantiate()
	app.career.save.prefix = "user://layout-test"
	root.add_child(app)
	var hud = app.hud
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	for size in [Vector2(1280,720),Vector2(1600,720),Vector2(1280,960)]:
		hud.size = size
		for screen in ["home","garage","settings","pause","missions","classic","controls","parts","fleet","map","career","store","guide","results",""]:
			app.show_screen(screen)
			await process_frame
			await process_frame
			assert(hud.zones.size()>0,screen)
			assert(not hud.zones.has("account"))
			var bounds := Rect2(Vector2.ZERO,size)
			for id in hud.zones:
				var rect: Rect2 = hud.zones[id]
				assert(bounds.encloses(rect),screen+" "+id)
				for other in hud.zones:
					if other != id:
						assert(not rect.intersects(hud.zones[other]),screen+" "+id+" / "+other)
			if screen=="garage":
				var previous: int = app.gallery.bay.lighting
				hud.press(0,hud.zones.studio.get_center())
				hud.release(0)
				assert(previous!=app.gallery.bay.lighting)
			if screen=="":
				hud.press(1,hud.zones.gas.get_center())
				hud.press(2,hud.zones.left.get_center())
				hud._physics_process(.1)
				assert(app.car.turn<0 and app.car.throttle>0)
				hud.release_all()
		print("Layout passed ",size)
	app.show_screen("garage")
	app.action("rig_3")
	assert(app.menu=="store" and app.car.model==0)
	var profile = app.career.save.data.duplicate(true)
	profile.owned.append("kestrel")
	profile.credits = 5000
	assert(app.career.commit(profile))
	for i in 8:
		app.action("rig_"+str(i))
		assert(app.car.model==i and app.gallery.model==i)
		assert(app.gallery.lens.position.length() < 10.6)
		var wheels := 6 if i==5 else 4
		assert(app.body.hubs.size()==wheels and app.gallery.showcase.hubs.size()==wheels)
		app.action("drive")
		for frame in 4: await physics_frame
		assert(app.car.position.is_finite())
		app.action("garage")
	app.action("rig_5")
	app.action("parts")
	app.action("fit:engine:turbo_kit")
	assert(app.car.engine_gain>1.2 and app.career.save.data.credits==4320)
	app.action("fit:engine:")
	assert(app.car.engine_gain==1.)
	app.action("fit:engine:turbo_kit")
	assert(app.career.save.data.credits==4320)
	app.action("back_parts")
	app.action("rig_0")
	assert(app.car.engine_gain==1.)
	app.action("rig_5")
	assert(app.car.engine_gain>1.2)
	var restored = preload("res://core/profile.gd").new()
	restored.prefix = app.career.save.prefix
	restored.restore()
	assert(restored.data.vehicle==5 and restored.data.parts["5"].fitted.engine=="turbo_kit")
	for mode in 7:
		app.action("graphics")
		assert(app.career.save.data.graphics==(mode+1)%7)
		if mode<6: assert(app.tier==mode)
	app.action("control_left_handed")
	app.action("control_button_scale")
	app.action("drive")
	await process_frame
	await process_frame
	assert(hud.zones.gas.position.x<hud.zones.left.position.x)
	app.action("camera")
	assert(app.camera.hood)
	app.action("camera")
	assert(app.camera.cockpit)
	app.action("camera")
	assert(app.camera.inspection)
	app.action("camera")
	assert(not app.camera.inspection and not app.camera.cockpit)
	for job in app.Catalog.VERTICAL_SLICE_10:
		app.action("job_"+job.id)
		assert(app.career.target()==job.gates[0])
		assert(app.body.cargo.visible==(job.category=="cargo_delivery"))
	await process_frame
	await process_frame
	hud.press(0, hud.zones.map.get_center())
	hud.release(0)
	await process_frame
	await process_frame
	assert(app.menu == "map" and paused)
	var before: Dictionary = app.career.save.data.duplicate(true)
	for id in app.world.locations:
		assert(hud.zones.has("pin_" + id))
		hud.press(0, hud.zones["pin_" + id].get_center())
		hud.release(0)
		assert(app.waypoint == id)
		var at := preload("res://ui/trail_map.gd").marker(hud.zones.atlas, app.world.locations[id])
		assert(hud.zones.atlas.has_point(at))
		hud.press(0, at)
		hud.release(0)
		assert(app.waypoint == "")
	hud.press(0, hud.zones.pin_Summit.get_center())
	hud.release(0)
	hud.press(0, hud.zones.back.get_center())
	hud.release(0)
	assert(app.menu == "" and not paused and app.waypoint == "Summit")
	assert(app.career.save.data == before)
	print("LAYOUT PASSED")
	quit()
