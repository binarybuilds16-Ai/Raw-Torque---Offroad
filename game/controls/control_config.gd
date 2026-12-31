extends RefCounted

# Customizable mobile control layout configuration (Phase 3).

const DEFAULT := {
	"button_scale": 1.0,
	"button_opacity": 0.88,
	"wheel_size": 204.0,
	"steering_sensitivity": 1.0,
	"camera_sensitivity": 1.0,
	"left_handed": false,
	"pedal_offset_y": 0.0,
	"pedal_offset_x": 0.0,
	"vibration_intensity": 0.7,
}

var data: Dictionary = DEFAULT.duplicate(true)

func apply(overrides: Dictionary) -> void:
	for k in DEFAULT:
		if overrides.has(k):
			data[k] = overrides[k]
	sanitize()

func sanitize() -> void:
	data.button_scale = clampf(float(data.button_scale), 0.7, 1.4)
	data.button_opacity = clampf(float(data.button_opacity), 0.35, 1.0)
	data.wheel_size = clampf(float(data.wheel_size), 140.0, 260.0)
	data.steering_sensitivity = clampf(float(data.steering_sensitivity), 0.4, 2.0)
	data.camera_sensitivity = clampf(float(data.camera_sensitivity), 0.4, 2.0)
	data.left_handed = bool(data.left_handed)
	data.pedal_offset_y = clampf(float(data.pedal_offset_y), -120.0, 40.0)
	data.pedal_offset_x = clampf(float(data.pedal_offset_x), -80.0, 80.0)
	data.vibration_intensity = clampf(float(data.vibration_intensity), 0.0, 1.0)

func to_dict() -> Dictionary:
	return data.duplicate(true)

func valid() -> bool:
	return (
		data.button_scale >= 0.7 and data.button_scale <= 1.4
		and data.button_opacity >= 0.35 and data.button_opacity <= 1.0
		and data.wheel_size >= 140.0 and data.wheel_size <= 260.0
		and data.steering_sensitivity >= 0.4 and data.steering_sensitivity <= 2.0
		and data.camera_sensitivity >= 0.4 and data.camera_sensitivity <= 2.0
		and data.vibration_intensity >= 0.0 and data.vibration_intensity <= 1.0
	)

const CHOICES := {
	"button_scale": [1.0, 1.15, 0.85],
	"button_opacity": [0.88, 1.0, 0.55],
	"wheel_size": [204.0, 240.0, 168.0],
	"left_handed": [false, true],
	"steering_sensitivity": [1.0, 1.25, 0.75],
	"camera_sensitivity": [1.0, 1.25, 0.75],
	"pedal_offset_x": [0.0, -40.0, -80.0],
	"pedal_offset_y": [0.0, -30.0, -60.0],
	"vibration_intensity": [0.7, 1.0, 0.4],
}

static func valid_save(values: Dictionary) -> bool:
	if values.size() != CHOICES.size(): return false
	for key in CHOICES:
		if values.get(key) not in CHOICES[key]: return false
	return true
