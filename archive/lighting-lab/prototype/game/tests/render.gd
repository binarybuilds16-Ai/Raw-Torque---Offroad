extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var lab := preload("res://lab.tscn").instantiate()
	root.add_child(lab)
	for i in 4:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.resize(800,450)
	img.save_png("/tmp/lab.png")
	quit()
