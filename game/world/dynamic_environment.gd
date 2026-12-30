extends RefCounted

# Phase 13 — Dynamic weather & day/night simulation.
# Drives sun elevation, lighting phase, precipitation, wind, surface wetness,
# and dynamic traction multipliers without coupling to rendering tiers.

const WEATHER_STATES := ["clear", "rain", "storm", "fog", "snow"]

var time_hours: float = 10.5   # 0..24 continuous clock
var time_scale: float = 1.0    # game minutes per real minute
var weather: String = "clear"
var wetness: float = 0.0       # 0..1
var wind_strength: float = 0.2 # 0..1
var fog_density: float = 0.0029

func set_weather(state: String) -> bool:
	if state not in WEATHER_STATES: return false
	weather = state
	match state:
		"clear":
			wind_strength = 0.15
			fog_density = 0.0029
		"rain":
			wind_strength = 0.45
			fog_density = 0.0085
		"storm":
			wind_strength = 0.90
			fog_density = 0.0145
		"fog":
			wind_strength = 0.10
			fog_density = 0.0240
		"snow":
			wind_strength = 0.55
			fog_density = 0.0120
	return true

func step(dt: float) -> void:
	time_hours = fposmod(time_hours + (dt * time_scale) / 60.0, 24.0)
	var target_wet := 1.0 if weather in ["rain", "storm"] else (0.35 if weather == "snow" else 0.0)
	wetness = move_toward(wetness, target_wet, dt * (0.08 if target_wet > wetness else 0.02))

func day_phase() -> String:
	if time_hours >= 5.5 and time_hours < 7.5: return "sunrise"
	if time_hours >= 7.5 and time_hours < 17.5: return "day"
	if time_hours >= 17.5 and time_hours < 19.5: return "sunset"
	return "night"

func sun_elevation_deg() -> float:
	# Peak ~62 deg at noon, below horizon at night.
	return sin((time_hours - 6.0) / 24.0 * TAU) * 62.0

func traction_multiplier() -> float:
	if weather == "storm": return lerpf(0.92, 0.76, wetness)
	if weather == "rain": return lerpf(0.96, 0.84, wetness)
	if weather == "snow": return 0.72
	return lerpf(1.0, 0.90, wetness)
