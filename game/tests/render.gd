extends SceneTree
func _initialize():
	run.call_deferred()

func snap(label: String):
	for i in 3: await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://../build/new/"+label+".png"))
	print(label, " draw calls ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))

func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../build/new"))
	var app = preload("res://main.tscn").instantiate()
	root.add_child(app)
	await snap("home")
	app.action("garage")
	await snap("garage")
	app.action("drive")
	app.career.save.data.graphics = 5
	app.career.save.data.weather = 1
	app.career.save.data.light = 1
	app.apply_options()
	app.car.reset(Transform3D(Basis.IDENTITY,Vector3(app.world.road(86),.93,64)))
	app.camera.snap()
	app.camera.pitch = .29
	await snap("rain")
	assert(app.river.active)
	app.show_screen("settings")
	await snap("settings")
	quit()
