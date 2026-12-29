extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var lab := preload("res://lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_process(false)
	var buttons := lab.find_children("*","Button",true,false)
	assert(buttons.size() == 5)
	for btn in buttons:
		btn.button_pressed = not btn.button_pressed
	lab._process(1.)
	assert(lab.speed > 0 and lab.car.position.z < 0)
	assert(not lab.rig.storm and not lab.rig.high and lab.rig.motion)
	assert(lab.rig.mirror.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	assert(lab.rig.grade.get_shader_parameter("blur") > 0.)
	for btn in buttons:
		btn.button_pressed = not btn.button_pressed
	lab._process(2.)
	assert(lab.speed == 0 and lab.rig.rain.emitting)
	assert(lab.rig.mirror.render_target_update_mode == SubViewport.UPDATE_ALWAYS)
	assert(is_equal_approx(lab.camera.position.y,-lab.rig.reflected.position.y))
	print("CHECK PASSED")
	quit()
