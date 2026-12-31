extends RefCounted

const ITEMS: = {
	"kestrel": ["Kestrel", "Sand buggy", 600, 2], 
	"ocean": ["Pacific", "Blue metallic paint", 180, 1], 
	"berry": ["Mulberry", "Purple metallic paint", 240, 2]
}
const BADGES: = {
	"first": ["First tracks", "Finish a contract", 100], 
	"scout": ["Scout", "Discover 5 stops", 150], 
	"salt": ["Dust runner", "Finish Salt basin", 125], 
	"peak": ["Alpinist", "Reach Summit", 175], 
	"veteran": ["Veteran", "Clear all 7 contracts", 350]
}

const MAX_LEVEL := 60

static func level(p: Dictionary) -> int:
	return mini(MAX_LEVEL, 1 + int(p.xp / 150))

static func rating(ticks: int, par_ticks: int) -> String:
	if par_ticks <= 0 or ticks <= 0: return "Bronze"
	if ticks <= int(par_ticks * 0.85): return "Gold"
	if ticks <= int(par_ticks * 1.15): return "Silver"
	return "Bronze"

static func career_focus(lvl: int) -> String:
	if lvl <= 10: return "Basic driving & forest exploration"
	if lvl <= 20: return "Rivers & mud"
	if lvl <= 30: return "Hill climbing & cargo"
	if lvl <= 40: return "Desert navigation"
	if lvl <= 50: return "Rock crawling & recovery"
	return "Snow & extreme expeditions"

static func earned(p: Dictionary, id: String) -> bool:
	match id:
		"first": return not p.done.is_empty()
		"scout": return p.found.size() >= 5
		"salt": return "dunes" in p.done
		"peak": return "Summit" in p.found
		"veteran": return preload("res://core/jobs.gd").ROUTES.keys().all(func(route): return route in p.done)
	return false

static func paint_ok(p: Dictionary, index: int) -> bool:
	return index in range(5) or (index == 5 and "ocean" in p.owned) or (index == 6 and "berry" in p.owned)

static func trade(career, id: String) -> String:
	var p: Dictionary = career.save.data.duplicate(true)
	var message: = ""
	if id in ITEMS:
		var item: Array = ITEMS[id]
		if id in p.owned: return "Already owned"
		if level(p) < item[3]: return "Reach level %d first" % item[3]
		if p.credits < item[2]: return "Earn %d more coins" % (item[2] - p.credits)
		p.credits -= item[2]
		p.owned.append(id)
		message = item[0] + " unlocked in Garage"
	elif id in BADGES:
		if id in p.claimed: return "Already claimed"
		if not earned(p, id): return BADGES[id][1]
		p.credits += BADGES[id][2]
		p.claimed.append(id)
		message = "+%d coins" % BADGES[id][2]
	elif id == "level":
		var bonus: int = (level(p) - p.paid_level) * 75
		if bonus <= 0: return "Earn 150 XP per level"
		p.credits += bonus
		p.paid_level = level(p)
		message = "+%d level coins" % bonus
	else: return "Unknown reward"
	return message if career.commit(p) else "Save failed"

static func test_pack(career) -> String:
	var p: Dictionary = career.save.data.duplicate(true)
	if p.test_pack: return "Test pack already collected here"
	p.test_pack = true
	p.credits += 250
	return "250 test coins added" if career.commit(p) else "Save failed. Retry to restore"
