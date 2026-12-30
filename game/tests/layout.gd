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
		for screen in ["home","garage","settings","pause","missions","map","career","store","guide","results",""]:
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
	print("LAYOUT PASSED")
	quit()
