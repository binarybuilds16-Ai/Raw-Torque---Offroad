extends SceneTree

# Live gameplay integration verification for Raw Torque 2.0 (branch feat/rt2-vertical-slice).
# Verifies actual scene wiring: switching to Atlas 6x6 (model 5), 6 hubs + 6 shadow pads
# in Showroom, camera cycle_mode(), manual gear shift, diff locks, tyre pressure,
# simulation mode, and weather physics traction independent of graphics tier.

func _initialize():
	run.call_deferred()

func run():
	var app = preload("res://main.tscn").instantiate()
	app.career.save.prefix = "user://live-v2-test"
	root.add_child(app)
	await process_frame
	await process_frame

	# 1. Switch to Atlas 6x6 (model 5) and verify showroom + bodywork + physics
	var p = app.career.save.data.duplicate(true)
	app.Fleet.switch(p, 5)
	assert(app.career.commit(p), "Profile commit must accept vehicle index 5 (Atlas 6x6)")
	app.apply_options()
	assert(app.car.model == 5 and app.car.wheel_count == 6)
	assert(app.body.hubs.size() == 6, "Atlas 6x6 must build 6 visual wheel hubs")
	app.show_screen("garage")
	await process_frame
	assert(app.gallery.wheel_count == 6 and app.gallery.pads.size() >= 6)
	assert(app.gallery.pads[5].visible, "6th contact shadow pad must be visible for Atlas 6x6")
	app.gallery.update_view(0.016)
	app.action("drive")

	# 2. Verify live camera cycling Chase -> Hood -> Cockpit -> Inspection -> Chase
	assert(not app.camera.hood and not app.camera.cockpit and not app.camera.inspection)
	app.action("hood")
	assert(app.camera.hood)
	app.action("hood")
	assert(app.camera.cockpit)
	app.action("hood")
	assert(app.camera.inspection)
	app.action("hood")
	assert(not app.camera.hood and not app.camera.cockpit and not app.camera.inspection)

	# 3. Verify manual transmission, diff locks, tyre pressure, and sim mode
	app.action("manual_mode")
	assert(app.car.manual_mode)
	app.action("shift_up")
	assert(app.car.gear == 2)
	app.action("shift_down")
	assert(app.car.gear == 1)
	app.action("front_lock")
	app.action("center_lock")
	assert(app.car.front_lock and app.car.center_lock)
	app.action("tyre_pressure")
	assert(app.car.tyre_pressure_psi == 18.0)
	app.action("sim_mode")
	assert(app.car.simulation_mode)

	# 4. Verify weather physics grip drops on rain even at lowest graphics tier (1)
	app.quality(1)
	p = app.career.save.data.duplicate(true)
	p.weather = 0
	assert(app.career.commit(p))
	app.set_light(0)
	var dry_grip: float = app.car.weather_grip
	p = app.career.save.data.duplicate(true)
	p.weather = 1
	assert(app.career.commit(p))
	app.set_light(0)
	for _i in 30:
		app._process(0.5)
	assert(app.car.weather_grip < dry_grip, "Rain must lower weather_grip even on low graphics tier")

	# 5. Verify vehicle_next skips unowned kestrel (3) cleanly
	p = app.career.save.data.duplicate(true)
	p.vehicle = 2
	p.owned = []
	assert(app.career.commit(p))
	app.apply_options()
	app.action("vehicle_next")
	assert(app.career.save.data.vehicle == 4, "Unowned kestrel (3) must be skipped to Boreal SUV (4)")

	print("LIVE_V2 PASSED")
	quit()
