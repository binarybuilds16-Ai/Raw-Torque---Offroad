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
@export var wheel_count: = 4
@export var drivetrain: = "4WD"
@export var suspension_type: = "independent"
@export var fuel_capacity: = 65.0
@export var winch_rating: = 1.0

func valid() -> bool:
	for pair in [[mass_kg, 800, 6500], [wheelbase, 2, 6], [track, 1, 2.8], [radius, 0.3, 0.68], 
		[spring, 20000, 85000], [damper, 2000, 12000], [rest, 0.3, 0.7], [final_drive, 2, 6.5], [low_range, 1, 4.5], [fuel_capacity, 30, 220]]:
		if not (pair[0] >= pair[1] and pair[0] <= pair[2]):
			return false
	if wheel_count not in [4, 6]: return false
	if drivetrain not in ["FWD", "RWD", "AWD", "4WD", "6WD"]: return false
	if suspension_type not in ["independent", "solid_axle"]: return false
	if gears.is_empty() or torque.size() < 2 or mass_kg * 9.8 / float(wheel_count) / spring >= 0.25:
		return false
	for g in gears:
		if not (g > 0 and g <= 7): return false
	var last: = 0.0
	for point in torque:
		if not point.is_finite() or point.x <= last or point.y < 0 or point.y > 750: return false
		last = point.x
	return true

func torque_at(speed: float) -> float:
	for i in range(1, torque.size()):
		if speed < torque[i].x:
			var a: = torque[i - 1]
			var b: = torque[i]
			return lerpf(a.y, b.y, clampf((speed - a.x) / (b.x - a.x), 0, 1))
	return 0.0
