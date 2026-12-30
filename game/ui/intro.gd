extends Control
const TITLE = preload("res://art/BarlowCondensed-ExtraBoldItalic.ttf")
const TEXT = preload("res://art/BarlowCondensed-SemiBold.ttf")
const AMBER: = Color("ffae33")
var still := false
var elapsed: = 0.0
var progress: = 0.0
var stage: = "LOADING VEHICLES"
var skip: = false

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _process(dt):
	elapsed += dt
	queue_redraw()

func line_text(y: float, text: String, px: int, color: Color):
	draw_string(TEXT, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, px, color)

func _draw():
	var center: = size * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), Color("101b20"))
	var t := 2.85 if still else elapsed
	var reveal: = smoothstep(0.1, 1.6, t)
	var sun: = center + Vector2(0, -64 + 85 * (1 - reveal))
	draw_circle(sun, 115, Color("ffba54"), true, -1, true)
	for i in 12:
		var offset: = float(i) * 7 + 10
		var extent: = sqrt(115 * 115 - offset * offset)
		draw_line(sun + Vector2( - extent, offset), sun + Vector2(extent, offset), Color("101b20"), 1 + i * 0.32)
	for layer in 4:
		var verts: = PackedVector2Array([Vector2(0, size.y)])
		var shift: = 95 * (1 - reveal) * (layer + 1) + t * (layer + 1) * 1.5
		for j in range(0, int(size.x) + 10, 8):
			var q: = j + shift + layer * 183
			var h: = sin(q * 0.013) * 32 + sin(q * 0.036) * 11 + sin(q * 0.102) * 4 + cos(q * 0.005) * 53
			verts.append(Vector2(j, center.y - 48 + layer * 64 + h))
		verts.append(size)
		draw_colored_polygon(verts, Color(["525045", "344143", "1d3034", "0c161b"][layer]))
	var punch: = smoothstep(0.16, 1.0, t)
	var width: = TITLE.get_string_size("RAW TORQUE", HORIZONTAL_ALIGNMENT_LEFT, -1, 136).x
	draw_set_transform(center + Vector2(0, 46), 0, Vector2.ONE * (1.15 - 0.15 * punch))
	draw_string_outline(TITLE, Vector2( - width * 0.5, 0), "RAW TORQUE", HORIZONTAL_ALIGNMENT_LEFT, -1, 136, 12, Color("101b20", punch))
	draw_string(TITLE, Vector2( - width * 0.5, 0), "RAW TORQUE", HORIZONTAL_ALIGNMENT_LEFT, -1, 136, Color("fff7e6", punch))
	draw_set_transform(Vector2.ZERO)
	var extend: = smoothstep(0.55, 1.4, t)
	for side in [-1, 1]:
		draw_line(center + Vector2(side * 117, 88), center + Vector2(side * (117 + 137 * extend), 88), AMBER, 3)
	line_text(center.y + 100, "O F F R O A D", 36, Color(AMBER, extend))
	line_text(center.y + 152, "Beyond Roads. Beyond Limits.", 23, Color("d5d9cf", smoothstep(0.9, 1.75, t)))
	line_text(62, "A   B I N A R Y   B U I L D S   G A M E", 19, Color("ede8d9"))
	draw_rect(Rect2(58, size.y - 42, size.x - 116, 4), Color("344143"))
	draw_rect(Rect2(58, size.y - 42, (size.x - 116) * progress, 4), AMBER)
	draw_string(TEXT, Vector2(58, size.y - 59), stage, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	draw_string(TEXT, Vector2(size.x - 310, size.y - 59), "%d%%" % int(progress * 100) if skip else "TAP TO SKIP", HORIZONTAL_ALIGNMENT_RIGHT, 252, 18, AMBER)
