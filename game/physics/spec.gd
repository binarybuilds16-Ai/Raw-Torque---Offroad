extends Resource

@export var mass_kg: = 1600.0
@export var wheelbase: = 2.5
@export var track: = 1.62
@export var radius: = 0.405
@export var spring: = 36000.0
@export var damper: = 6100.0
@export var rest: = 0.46
@export var gears: = PackedFloat32Array([4.1, 2.3, 1.4, 1.0, 0.8])
@export var final_drive: = 4.3
@export var low_range: = 2.6
@export var torque: = PackedVector2Array([Vector2(800, 110), Vector2(2400, 220), Vector2(4500, 180), Vector2(5500, 120)])

func valid() -> bool:
	for pair in [[mass_kg, 800, 3000], [wheelbase, 2, 4], [track, 1, 2.5], [radius, 0.3, 0.55], 
		[spring, 20000, 60000], [damper, 2000, 9000], [rest, 0.3, 0.6], [final_drive, 2, 6], [low_range, 1, 4]]:
		if not (pair[0] >= pair[1] and pair[0] <= pair[2]):
			return false
	if gears.is_empty() or torque.size() < 2 or mass_kg * 9.8 / 4 / spring >= 0.2:
		return false
	for g in gears:
		if not (g > 0 and g <= 6): return false
	var last: = 0.0
	for point in torque:
		if not point.is_finite() or point.x <= last or point.y < 0 or point.y > 500: return false
		last = point.x
	return true

func torque_at(speed: float) -> float:
	for i in range(1, torque.size()):
		if speed < torque[i].x:
			var a: = torque[i - 1]
			var b: = torque[i]
			return lerpf(a.y, b.y, clampf((speed - a.x) / (b.x - a.x), 0, 1))
	return 0.0
