extends RefCounted
const Economy = preload("res://core/economy.gd")
const Jobs = preload("res://core/jobs.gd")
const EXTRA: = {"weather": 0, "fps": 0, "scale": 0, "follow": 1, "shadows": true, "speedometer": false, "lights": 0}
const SCHEMA := 7
const Catalog = preload("res://missions/challenge_catalog.gd")
const Controls = preload("res://controls/control_config.gd")
const Parts = preload("res://garage/customization.gd")
const DEFAULT: = {"parts": {}, "controls": Controls.DEFAULT, "reputation": 0, "reduced_motion": false, "blur": false, "owned": [], "claimed": [], "paid_level": 1, "test_pack": false, "weather": 0, "fps": 0, "scale": 0, "follow": 1, "shadows": true, "speedometer": false, "lights": 0, "vehicle": 0, "builds": {}, "light": 0, "credits": 0, "xp": 0, "done": [], "found": [], "best": 0, "job": "", "index": 0, "pad": "Garage", "paint": 0, "tyres": false, "tune": false, "rack": true, "graphics": 0, "steering": 0, "sensitivity": 1, "layout": 0, "audio": true, "vibrate": false}
var data: = DEFAULT.duplicate(true)
var prefix: = "user://mica"
var generation: = 0
var blocked: = false
var warning: = ""

func valid(p) -> bool:
	if typeof(p) != TYPE_DICTIONARY or p.size() != DEFAULT.size(): return false
	for k in DEFAULT:
		if not p.has(k): return false
		if typeof(DEFAULT[k]) == TYPE_INT:
			if typeof(p[k]) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(p[k]) or p[k] != floor(p[k]) or p[k] < 0 or p[k] > 1000000000: return false
			p[k] = int(p[k])
		elif typeof(p[k]) != typeof(DEFAULT[k]): return false
	for pair in [["fps", 2], ["scale", 3], ["lights", 2], ["weather", 2], ["follow", 2], ["vehicle", 7], ["light", 2], ["graphics", 6], ["steering", 2], ["sensitivity", 2], ["layout", 2], ["paint", 6]]:
		if p[pair[0]] > pair[1]: return false
	if p.reduced_motion and p.blur: return false
	if p.paid_level < 1 or p.paid_level > Economy.level(p): return false
	for field in ["owned", "claimed"]:
		var visited: = {}
		for id in p[field]:
			if typeof(id) != TYPE_STRING or id in visited: return false
			if field == "owned" and id not in Economy.ITEMS: return false
			if field == "claimed" and (id not in Economy.BADGES or not Economy.earned(p, id)): return false
			visited[id] = true
	if (p.vehicle == 3 or p.builds.has("3")) and "kestrel" not in p.owned: return false
	if not Economy.paint_ok(p, p.paint): return false
	if not Controls.valid_save(p.controls): return false
	if p.parts.has("3") and "kestrel" not in p.owned: return false
	for id in p.parts.keys() + p.builds.keys():
		if id not in ["0","1","2","3","4","5","6","7"]: return false
	for kit in p.parts.values():
		if not Parts.valid_kit(kit): return false
	for id in p.builds:
		var kit = p.builds[id]
		if typeof(kit) != TYPE_DICTIONARY or kit.size() != 4: return false
		for k in ["tyres", "rack", "tune"]:
			if typeof(kit.get(k)) != TYPE_BOOL: return false
		if typeof(kit.get("paint")) not in [TYPE_FLOAT, TYPE_INT] or kit.paint != floor(kit.paint) or kit.paint < 0 or kit.paint > 6: return false
		kit.paint = int(kit.paint)
		if not Economy.paint_ok(p, kit.paint): return false
	if p.pad not in Jobs.PADS or (p.job != "" and Catalog.route(p.job).is_empty()): return false
	if p.index >= (1 if p.job == "" else Catalog.route(p.job).gates.size()): return false
	for field in ["done", "found"]:
		var seen: = {}
		for id in p[field]:
			if typeof(id) != TYPE_STRING or id in seen: return false
			if (id not in Jobs.PADS if field == "found" else Catalog.route(id).is_empty()): return false
			seen[id] = true
	return true

func encode(p: Dictionary, n: int) -> String:
	var body: = JSON.stringify(p)
	return JSON.stringify({"schema": SCHEMA, "generation": n, "payload": body, "sha256": ("%d\n%d\n%s" % [SCHEMA, n, body]).sha256_text()})

func read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var file: = FileAccess.open(path, FileAccess.READ)
	if not file or file.get_length() > 65536: return {}
	var parser: = JSON.new()
	if parser.parse(file.get_as_text()) != OK: return {}
	var env = parser.data
	if typeof(env) != TYPE_DICTIONARY: return {}
	for key in ["schema", "generation"]:
		var value = env.get(key)
		if typeof(value) not in [TYPE_FLOAT, TYPE_INT] or value != floor(value) or value < 0 or value > 2147483647: return {}
	if env.schema > SCHEMA:
		blocked = true
		return {}
	if typeof(env.get("payload")) != TYPE_STRING or typeof(env.get("sha256")) != TYPE_STRING: return {}
	if ("%d\n%d\n%s" % [env.schema, env.generation, env.payload]).sha256_text() != env.sha256: return {}
	if parser.parse(env.payload) != OK: return {}
	var p = parser.data
	if env.schema < 6 and typeof(p) == TYPE_DICTIONARY: p.merge({"reduced_motion": false})
	if env.schema < 5 and typeof(p) == TYPE_DICTIONARY: p.merge({"blur": false})
	if env.schema < 4 and typeof(p) == TYPE_DICTIONARY: p.merge({"owned": [], "claimed": [], "paid_level": 1, "test_pack": false})
	if env.schema < 3 and typeof(p) == TYPE_DICTIONARY: p.merge(EXTRA)
	if env.schema == 1 and typeof(p) == TYPE_DICTIONARY:
		p.merge({"vehicle": 0, "builds": {}, "light": 0})
	if env.schema == 0 and typeof(p) == TYPE_DICTIONARY:
		p.merge(DEFAULT.duplicate(true))
	if env.schema < 7 and typeof(p) == TYPE_DICTIONARY:
		p.merge({"parts": {}, "controls": Controls.DEFAULT.duplicate(), "reputation": 0})
		# Potato was inserted before Ultra Low. Auto remains zero.
		if typeof(p.get("graphics")) in [TYPE_INT,TYPE_FLOAT] and p.graphics > 0:
			p.graphics += 1
	if not valid(p): return {}
	return {"generation": int(env.generation), "data": p}

func restore():
	var found: = false
	var damaged: = false
	for suffix in [".0", ".1"]:
		var record: = read(prefix + suffix)
		if record.is_empty():
			if FileAccess.file_exists(prefix + suffix): damaged = true
		elif not found or record.generation > generation:
			found = true
			data = record.data
			generation = record.generation
	if damaged: warning = "Damaged save • restored backup"
	if blocked or (damaged and not found):
		blocked = true
		warning = "Save unavailable • read-only session"

func commit(candidate: Dictionary) -> bool:
	if blocked or generation >= 2147483647 or not valid(candidate): return false
	var dest: = prefix + "." + str((generation + 1) % 2)
	var tmp: = dest + ".tmp"
	var f: = FileAccess.open(tmp, FileAccess.WRITE)
	if not f: return false
	f.store_string(encode(candidate, generation + 1))
	f.flush()
	f.close()
	if read(tmp).get("generation") != generation + 1: return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(dest)) != OK: return false
	generation += 1
	data = candidate.duplicate(true)
	warning = ""
	return true
