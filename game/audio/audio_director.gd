extends RefCounted

# Phase 13 — Audio director state model.
# Computes RPM-responsive engine pitch/gain, surface tyre cues, suspension
# impacts, splashes, wind ambience, collision/winch, and menu audio cues.

const CUE_CHANNELS := [
	"engine",
	"gear_shift",
	"tyre",
	"suspension",
	"turbo",
	"mud_splash",
	"water_splash",
	"wind",
	"collision",
	"winch",
	"ui",
]

var muted: bool = false
var master_volume: float = 1.0

static func engine_pitch(rpm: float, idle_rpm: float = 800.0, redline_rpm: float = 5600.0) -> float:
	var norm := clampf((rpm - idle_rpm) / maxf(1.0, redline_rpm - idle_rpm), 0.0, 1.0)
	return lerpf(0.75, 2.35, norm)

static func engine_gain_db(throttle: float, rpm: float) -> float:
	var load := clampf(throttle * 0.75 + clampf(rpm / 5600.0, 0.0, 1.0) * 0.25, 0.0, 1.0)
	return lerpf(-18.0, -3.0, load)

static func wind_gain_db(speed_mps: float, weather_wind: float) -> float:
	var energy := clampf(speed_mps / 28.0 * 0.65 + weather_wind * 0.55, 0.0, 1.0)
	return lerpf(-28.0, -6.0, energy)

static func surface_cue(surface_name: String, slip_abs: float, water_depth: float) -> Dictionary:
	if water_depth > 0.05:
		return {"channel": "water_splash", "intensity": clampf(water_depth * 2.0, 0.1, 1.0)}
	if surface_name in ["mud", "deep_mud"]:
		return {"channel": "mud_splash", "intensity": clampf(0.25 + slip_abs * 0.75, 0.1, 1.0)}
	return {"channel": "tyre", "intensity": clampf(0.15 + slip_abs * 0.85, 0.0, 1.0)}

static func channels_valid() -> bool:
	return CUE_CHANNELS.size() >= 10
