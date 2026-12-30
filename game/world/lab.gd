extends Node3D
const S = preload("res://world/shapes.gd")
var spawn: = Vector3(0, 0.8, 8)
var anchors: = [Vector3(9, 1, -15), Vector3(-9, 1, -15)]
func _ready():
	S.block(self, Vector3(0, -0.51, 0), Vector3(160, 1, 200), Color("545c61"), "asphalt")
	for x in [-3, 3]:
		S.box(self, Vector3(x, 0, 0), Vector3(0.1, 0.01, 180), Color("dbb65b"))
	for x in [-14, 0, 14]:
		var slope: float = 0.22 + x * 0.012
		S.block(self, Vector3(x, 10 * sin(slope) - 0.23, -40), Vector3(8, 0.45, 20), Color("857d6d")).rotation.x = slope
	for i in 12:
		S.block(self, Vector3(-10 + i % 2, 0, -2 * i), Vector3(1.25, 0.28, 1.4), Color("978875")).rotation.x = 0.15
		S.block(self, Vector3(15, 0, -2 * i), Vector3(5, 0.24, 1.8), Color("9c916e")).rotation.z = 0.085 * cos(i)
	for i in 6:
		S.block(self, Vector3(-20 + i, 0, -10 - i), Vector3(1, 0.52, 1), Color("626157")).rotation.x = 0.23
	S.block(self, Vector3(26, 0, 0), Vector3(10, 0.08, 26), Color("65432a"), "mud")
	S.block(self, Vector3(-26, 0, 0), Vector3(10, 0.08, 26), Color("477373"), "water")
	S.box(self, Vector3(-26, 0.32, 0), Vector3(10, 0.03, 26), Color("69bdb685"))
	S.block(self, Vector3(38, 0.8, 0), Vector3(5, 0.3, 15), Color("bc7136")).rotation.z = 0.7
	for p in anchors: S.block(self, p, Vector3(0.3, 2, 0.3), Color.ORANGE)
	for pair in [[0, "GRADE"], [-10, "FLEX"], [15, "RUTS"], [-26, "FORD"], [26, "MUD"], [38, "ROLL"]]:
		var sign: = Label3D.new()
		sign.position = Vector3(pair[0], 2, -25)
		sign.text = pair[1]
		sign.pixel_size = 0.014
		add_child(sign)
