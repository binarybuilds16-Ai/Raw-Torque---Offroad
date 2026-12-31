extends RefCounted
const Catalog = preload("res://missions/challenge_catalog.gd")
const Jobs = preload("res://core/jobs.gd")
var save = preload("res://core/profile.gd").new()
var ticks: = 0
var record_ok: = false
var result: = ""
var pending: = 0
var error: = false

func commit(p: Dictionary) -> bool:
	error = not save.commit(p)
	return not error

func start(id: String) -> bool:
	if id != "" and Catalog.route(id).is_empty(): return false
	var p: Dictionary = save.data.duplicate(true)
	p.job = id
	p.index = 0
	p.pad = "Garage"
	if not commit(p): return false
	ticks = 0
	record_ok = id == "trial"
	pending = 0
	return true

func target() -> String:
	var p = save.data
	return "" if p.job == "" else Catalog.route(p.job).gates[p.index]

func visit(id: String, stopped: bool) -> bool:
	if id not in Jobs.PADS: return false
	var p = save.data.duplicate(true)
	var discovered: bool = id != "Garage" and id not in p.found
	var advance: bool = id == target()
	if advance and Catalog.unload(p.job, id):
		pending = pending + 1 if stopped else 0
		advance = pending >= 120
	if not discovered and not advance: return false
	if discovered:
		p.found.append(id)
		p.credits += 50
		p.xp += 20
	var outcome: = ""
	if advance:
		p.pad = id
		p.index += 1
		var job: Dictionary = Catalog.route(p.job)
		if p.index == job.gates.size():
			var repeat: bool = p.job in p.done
			var pay: int = 150 if repeat else job.credits
			var xp: int = 40 if repeat else job.get("xp",100)
			if not repeat: p.reputation += job.get("reputation",0)
			if not repeat: p.done.append(p.job)
			p.credits += pay
			p.xp += xp
			outcome = "%s     +%d COINS    +%d XP" % [job.name, pay, xp]
			if p.job == "trial":
				if record_ok and (p.best == 0 or ticks < p.best): p.best = ticks
				outcome += "     %.1f s" % [ticks / 60.0] if record_ok else "     Practice"
			p.job = ""
			p.index = 0
	if not commit(p): return false
	result = outcome
	return true
