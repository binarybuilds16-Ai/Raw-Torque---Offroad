extends Node3D

const Kit = preload("res://art/kit.gd")
var rig := preload("res://world/lighting.gd").new()
var car := Kit.new()
var camera := Camera3D.new()
var speed := 0.
var phase := 0.
var playing := false
var angle := 0.72
var swipe := -1
var lamps: Array[SpotLight3D] = []

func _ready() -> void:
	add_child(rig)
	var street := Kit.new()
	add_child(street)
	street.street()
	add_child(car)
	car.truck()
	var pavement := MeshInstance3D.new()
	pavement.mesh = PlaneMesh.new()
	pavement.mesh.size = Vector2(120,260)
	pavement.position.z = -80
	pavement.layers = 2
	pavement.material_override = rig.road
	add_child(pavement)
	var haze := ShaderMaterial.new()
	haze.shader = preload("res://world/beam.gdshader")
	var cone := CylinderMesh.new()
	cone.top_radius = .18
	cone.bottom_radius = 2.5
	cone.height = 5.2
	cone.cap_top = false
	cone.cap_bottom = false
	cone.material = haze
	for i in 4:
		var spot := SpotLight3D.new()
		spot.light_color = Color("ffba72")
		spot.light_energy = 6
		spot.spot_range = 10
		spot.spot_angle = 43
		spot.rotation.x = -PI/2
		lamps.append(spot)
		add_child(spot)
		var beam := MeshInstance3D.new()
		beam.mesh = cone
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spot.add_child(beam)
		beam.position.z = -2.6
		beam.rotation.x = PI/2
	for s in [-1.,1.]:
		var head := SpotLight3D.new()
		head.position = Vector3(.73*s,1.,-2.27)
		head.rotation.x = -.16
		head.spot_range = 22
		head.spot_angle = 25
		head.light_energy = 5
		car.add_child(head)
	add_child(camera)
	camera.fov = 49
	camera.far = 145
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var title := Label.new()
	title.text = "RAW TORQUE    /    LIGHTING LAB"
	title.position = Vector2(36,24)
	title.add_theme_font_size_override("font_size",23)
	title.add_theme_color_override("font_shadow_color",Color.BLACK)
	layer.add_child(title)
	var bar := HBoxContainer.new()
	layer.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.offset_top = -94
	bar.offset_bottom = -24
	bar.add_theme_constant_override("separation",12)
	for pair in [["Cruise","Stop"],["Clear","Rain"],["Eco","High"],["Blur off","Blur on"],["Front","Rear"]]:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(156,68)
		btn.add_theme_font_size_override("font_size",24)
		for state in ["normal","hover","pressed","hover_pressed"]:
			var style := StyleBoxFlat.new()
			style.bg_color = Color("131c24ee")
			style.border_width_bottom = 4
			style.border_color = Color("ff8f39") if "pressed" in state else Color("67737a")
			style.set_corner_radius_all(6)
			btn.add_theme_stylebox_override(state,style)
		btn.toggle_mode = true
		btn.button_pressed = pair[0] in ["Clear","Eco"]
		btn.text = pair[int(btn.button_pressed)]
		bar.add_child(btn)
		btn.toggled.connect(func(enabled: bool):
			btn.text = pair[int(enabled)]
			match pair[0]:
				"Cruise": playing = enabled
				"Clear": rig.storm = enabled
				"Eco": rig.high = enabled
				"Blur off": rig.motion = enabled
				"Front": angle = .72 if not enabled else 2.7
			rig.configure())
	_process(0.)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and swipe == -1:
			swipe = event.index
		elif not event.pressed and swipe == event.index:
			swipe = -1
	elif event is InputEventScreenDrag and event.index == swipe:
		angle -= event.relative.x*.007
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT and swipe == -1:
		angle -= event.relative.x*.007

func _process(delta: float) -> void:
	speed = move_toward(speed,21. if playing else 0.,delta*9)
	phase = fposmod(phase+speed*delta,144.)
	car.position.z = -phase
	for i in 4:
		lamps[i].position = Vector3(3.94 if i%2 else -3.94,5.2,8.-16.*(floor((phase+8.)/16.)+floori(i/2.)))
		lamps[i].visible = rig.high
	camera.position = car.position+Vector3(sin(angle)*6.7,1.63,-cos(angle)*6.7)
	camera.look_at(car.position+Vector3.UP*1.09)
	rig.sync(camera,speed)
