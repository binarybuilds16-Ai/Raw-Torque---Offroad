extends Control

const TITLE = preload("res://art/BarlowCondensed-ExtraBoldItalic.ttf")
const TEXT = preload("res://art/BarlowCondensed-SemiBold.ttf")
const AMBER := Color("ffaa00")
const IVORY := Color("f5f2e9")
var landscape: Texture2D = load("res://art/mossgate_dawn.png")
var still := false
var elapsed := 0.
var progress := 0.:
	set(value):
		progress = clampf(value, 0., 1.)
		queue_redraw()
var stage := "LOADING VEHICLES":
	set(value):
		stage = value
		queue_redraw()
var skip := false:
	set(value):
		skip = value
		queue_redraw()

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _process(dt):
	if still or skip or elapsed >= 6.:
		set_process(false)
		return
	elapsed += dt
	queue_redraw()

func caption(pos: Vector2, msg: String, px: int, color: Color, title := false):
	draw_string(TITLE if title else TEXT, pos, msg, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)

func _draw():
	var t := 1. if still or skip else smoothstep(0., 6., elapsed)
	var image_size := landscape.get_size()
	var scaled := image_size * maxf(size.x / image_size.x, size.y / image_size.y) * (1.045 - .045*t)
	draw_texture_rect(landscape, Rect2((size-scaled)*Vector2(.72,.52), scaled), false)
	var corners := PackedVector2Array([Vector2.ZERO, Vector2(size.x,0), size, Vector2(0,size.y)])
	var shade := Color("081319bd")
	var clear := Color("08131900")
	draw_primitive(corners, PackedColorArray([shade,clear,clear,shade]), PackedVector2Array())
	corners[0].y = size.y*.64
	corners[1].y = size.y*.64
	draw_primitive(corners, PackedColorArray([clear,clear,Color("051018ed"),Color("051018ed")]), PackedVector2Array())
	var x := maxf(64., size.x * .06)
	var y := size.y * .485
	var reveal := 1. if still or skip else smoothstep(0., .55, elapsed)
	for i in 3:
		var a := Vector2(x + i * 13, 70)
		draw_line(a, a + Vector2(10, -26), Color(AMBER, .65 + .35*reveal), 8, true)
	caption(Vector2(x+55,68), "BINARY BUILDS", 25, IVORY, true)
	caption(Vector2(x, y-109), "M O S S G A T E    /    R I D G E", 19, AMBER)
	caption(Vector2(x-5, y), "RAW TORQUE", 119, IVORY, true)
	caption(Vector2(x, y+57), "O F F R O A D", 48, AMBER, true)
	draw_rect(Rect2(x+244, y+39, 65+202*reveal, 4), AMBER)
	caption(Vector2(x, y+105), "Beyond Roads. Beyond Limits.", 25, IVORY)
	var bottom := size.y - 52.
	var span := size.x - 2*x
	draw_rect(Rect2(x, bottom, span, 5), Color("53626a"))
	draw_rect(Rect2(x, bottom, span * progress, 5), AMBER)
	caption(Vector2(x, bottom-19), stage, 21, IVORY, true)
	var tip := "Stop before shifting into low range." if progress < .5 else "Tap the minimap to pin a destination."
	draw_string(TEXT, Vector2(x,bottom-19), tip, HORIZONTAL_ALIGNMENT_CENTER, span, 19, IVORY)
	var prefix := "" if skip or still or progress >= 1. or stage.begins_with("LOAD FAILED") else "SKIP INTRO     /     "
	draw_string(TEXT, Vector2(x,bottom-19), prefix + "%d%%" % int(progress*100), HORIZONTAL_ALIGNMENT_RIGHT, span, 21, AMBER)
