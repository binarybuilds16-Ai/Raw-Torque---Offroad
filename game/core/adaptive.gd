extends RefCounted

# Real presentation intervals, independent of the simulated physics timestep.
var seconds := 0.
var frames := 0
var late := 0
var streak := 0
var cooldown := 0.
var previous := 0

func reset():
	seconds = 0.
	frames = 0
	late = 0
	streak = 0
	previous = 0

func tick(tier: int, target: int) -> int:
	var now := Time.get_ticks_usec()
	if previous == 0:
		previous = now
		return tier
	var interval := (now-previous)*.000001
	previous = now
	return sample(interval,tier,target)

func sample(dt: float, tier: int, target: int) -> int:
	if dt <= 0. or dt > .75:
		reset()
		return tier
	cooldown = maxf(0.,cooldown-dt)
	seconds += dt
	frames += 1
	if dt*target > 1.45: late += 1
	if seconds < 3.: return tier
	var ratio := frames/(seconds*target)
	var missed := float(late)/frames
	seconds = 0.
	frames = 0
	late = 0
	if ratio < .84 or missed > .24:
		cooldown = 24.
		streak = 0
		return maxi(1,tier-1)
	if ratio > .97 and missed < .035 and cooldown <= 0.:
		streak += 1
		if streak >= 4:
			streak = 0
			return mini(5,tier+1)
	else:
		streak = 0
	return tier
