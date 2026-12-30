extends RefCounted

# Modular transmission, transfer case and differential lock solver (Phase 2.1).
# Generalized to any wheel_count (4x4, 6x6, etc.).

const REVERSE_RATIO := 3.9
const SHIFT_COOLDOWN := 0.55

static func total_ratio(spec, gear: int, reverse: bool, low_range: bool) -> float:
	var g_ratio: float = REVERSE_RATIO if reverse else spec.gears[clampi(gear - 1, 0, spec.gears.size() - 1)]
	return g_ratio * spec.final_drive * (spec.low_range if low_range else 1.0)

static func driven_wheels(wheel_count: int, drivetrain: String, awd_engaged: bool) -> Array[bool]:
	var mask: Array[bool] = []
	mask.resize(wheel_count)
	var front_end := 2 if wheel_count >= 4 else 1
	for i in wheel_count:
		match drivetrain:
			"FWD":
				mask[i] = i < front_end
			"RWD":
				mask[i] = i >= front_end
			"AWD":
				mask[i] = true
			_: # Selectable 4WD / 6WD
				mask[i] = awd_engaged or i >= front_end
	return mask

static func average_shaft_speed(spin: Array, driven: Array[bool]) -> float:
	var total := 0.0
	var count := 0
	for i in mini(spin.size(), driven.size()):
		if driven[i]:
			total += float(spin[i])
			count += 1
	return total / float(maxi(1, count))

static func auto_shift(spec, current_gear: int, rpm: float, speed: float, low_range: bool) -> int:
	var next_gear := current_gear
	var threshold := speed > (current_gear * 2.5 if low_range else current_gear * 6.0)
	if rpm > 4400.0 and threshold and current_gear < spec.gears.size():
		next_gear += 1
	elif rpm < 1550.0 and current_gear > 1:
		next_gear -= 1
	return next_gear

static func manual_shift(spec, current_gear: int, delta: int) -> int:
	return clampi(current_gear + delta, 1, spec.gears.size())

static func apply_diff_locks(
	spin: Array,
	front_lock: bool,
	rear_lock: bool,
	center_lock: bool,
	wheel_count: int
) -> void:
	if wheel_count < 2: return
	# Front axle pair (0, 1)
	if front_lock and wheel_count >= 2:
		var c := clampf((spin[0] - spin[1]) * 0.5, -18.0, 18.0)
		spin[0] -= c
		spin[1] += c
	# Rear axle pairs (2, 3), and (4, 5) for 6x6 rigs
	if rear_lock:
		var idx := 2
		while idx + 1 < wheel_count:
			var c := clampf((spin[idx] - spin[idx + 1]) * 0.5, -18.0, 18.0)
			spin[idx] -= c
			spin[idx + 1] += c
			idx += 2
	# Center differential coupling between front and rear axles
	if center_lock and wheel_count >= 4:
		var front_avg: float = (float(spin[0]) + float(spin[1])) * 0.5
		var rear_sum := 0.0
		var rear_count := 0
		for i in range(2, wheel_count):
			rear_sum += float(spin[i])
			rear_count += 1
		var rear_avg := rear_sum / float(maxi(1, rear_count))
		var diff := clampf((front_avg - rear_avg) * 0.35, -12.0, 12.0)
		spin[0] -= diff
		spin[1] -= diff
		for i in range(2, wheel_count):
			spin[i] += diff
