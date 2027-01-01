extends RefCounted
const FACE = preload("res://art/BarlowCondensed-ExtraBoldItalic.ttf")
const TEXT = preload("res://art/BarlowCondensed-SemiBold.ttf")
const GOLD = Color("ffaa00")
const WHITE = Color("f5f2e9")
const INK = Color("101c23")
const SOFT = Color("b2c3c6")
const Fleet = preload("res://physics/fleet.gd")
const Jobs = preload("res://core/jobs.gd")

static func text(ui, x, y, msg, px, color = WHITE, title = false):
	ui.draw_string(FACE if title else TEXT, Vector2(x, y), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)

static func shade(ui):
	var w: float = ui.size.x
	var h: float = ui.size.y
	for band in [[Vector2.ZERO, Vector2(w * 0.68, h), Color("0b151bf9"), Color("0b151b00"), false], [Vector2(0, h - 270), Vector2(w, h), Color("08151a00"), Color("08151afb"), true], [Vector2.ZERO, Vector2(w, 126), Color("0b151be5"), Color("0b151b00"), true]]:
		var a: Vector2 = band[0]
		var b: Vector2 = band[1]
		var c: Color = band[2]
		var d: Color = band[3]
		ui.draw_primitive(PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]), PackedColorArray([c, c if band[4] else d, d, d if band[4] else c]), PackedVector2Array())

static func tile(ui, id, rect: Rect2, caption: String, sub: String = "", hot: = false):
	ui.zones[id] = rect
	var pos: = rect.position
	var w: = rect.size.x
	var h: = rect.size.y
	var bg: = GOLD if hot else Color("20343bee")
	var fg: = INK if hot else WHITE
	ui.draw_colored_polygon(PackedVector2Array([pos, pos + Vector2(w, 0), pos + Vector2(w, h - 13), pos + Vector2(w - 13, h), pos + Vector2(0, h)]), bg)
	ui.draw_rect(Rect2(pos, Vector2(w, 2)), Color("ffd884") if hot else Color("74878a"))
	var compact := h < 70 and sub != ""
	if sub != "": text(ui, pos.x+18, pos.y+(20 if compact else 26), sub, 16, INK if hot else GOLD)
	var font_size := 24 if compact or sub == "" else 29
	var measured := FACE.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	if measured > w-50: font_size = maxi(14, floori(font_size*(w-50)/measured))
	text(ui,pos.x+18,pos.y+(h-11 if compact else (h-17 if sub!="" else h*.5+8)),caption,font_size,fg,true)
	var tip: = pos + Vector2(w - 19, 19 if sub != "" and w < 180 else h * 0.5)
	ui.draw_polyline(PackedVector2Array([tip + Vector2(-6, -7), tip, tip + Vector2(-6, 7)]), fg, 2.5, true)

static func symbol(ui, center: Vector2, index: int):
	ui.draw_set_transform(center)
	match index:
		0:
			ui.draw_polyline(PackedVector2Array([Vector2(-19,15),Vector2(-19,-7),Vector2(0,-17),Vector2(19,-7),Vector2(19,15)]),GOLD,3,true)
			for y in [-3,5,13]: ui.draw_line(Vector2(-12,y),Vector2(12,y),GOLD,3)
		1:
			ui.draw_line(Vector2(-12,-19),Vector2(-12,19),GOLD,3)
			for row in 3:
				for col in 4:
					if (col+row)%2==0: ui.draw_rect(Rect2(-11+col*7,-18+row*7,7,7),GOLD)
		2:
			ui.draw_polyline(PackedVector2Array([Vector2(-20,-12),Vector2(-7,-18),Vector2(7,-12),Vector2(20,-18),Vector2(20,12),Vector2(7,18),Vector2(-7,12),Vector2(-20,18),Vector2(-20,-12)]),GOLD,2.5,true)
			for side in [-1,1]: ui.draw_line(Vector2(7*side,-15+3*side),Vector2(7*side,15+3*side),GOLD,2)
		3:
			for y in [-6,5,16]:
				ui.draw_polyline(PackedVector2Array([Vector2(-17,y),Vector2(0,y-10),Vector2(17,y)]),GOLD,4,true)
	ui.draw_set_transform(Vector2.ZERO)

static func menu(app, ui):
	var p = app.career.save.data
	var x: float = ui.margin + 24
	var y: float = ui.size.y * 0.5 - 326
	var w: float = ui.size.x
	var h: float = ui.size.y
	var end: = w - x
	shade(ui)
	if app.menu == "home":
		for i in 3:
			ui.draw_line(Vector2(x + 5 + i * 13, 61), Vector2(x + 15 + i * 13, 35), GOLD, 8, true)
		text(ui, x + 55, 57, "BINARY BUILDS", 24, WHITE, true)
		var stats := "LV %d     /     %d XP     /     %d REP     /     %d COINS" % [app.Economy.level(p), p.xp, p.reputation, p.credits]
		ui.draw_string(TEXT,Vector2(x+200,56),stats,HORIZONTAL_ALIGNMENT_CENTER,end-x-655,20,GOLD)
		tile(ui, "store", Rect2(end - 411, 21, 136, 53), "REWARDS")
		tile(ui, "settings", Rect2(end - 149, 21, 149, 53), "SETTINGS")
		tile(ui, "guide", Rect2(end - 266, 21, 108, 53), "GUIDE")
		if app.account.enabled(): tile(ui, "account", Rect2(end - 151, 83, 151, 53), "ACCOUNT")
		text(ui, x, y + 179, "RAW TORQUE", 92, WHITE, true)
		text(ui, x + 4, y + 229, "O F F R O A D", 40, GOLD, true)
		ui.draw_rect(Rect2(x + 211, y + 215, 180, 4), GOLD)
		text(ui, x + 3, y + 271, "Beyond Roads. Beyond Limits.", 24)
		text(ui, x + 3, h - 263, "MOSSGATE RIDGE    /    " + p.pad.to_upper(), 19, GOLD)
		var active: bool = p.job != ""
		tile(ui, "pause", Rect2(x, h - 243, 348, 88), "CONTINUE" if active else "FREE ROAM", app.Catalog.route(p.job).name.to_upper() if active else "EXPLORE THE RIDGE", true)
		ui.draw_string(TEXT,Vector2(end - 320,h-146),"DRAG TO INSPECT",HORIZONTAL_ALIGNMENT_RIGHT,320,18,WHITE)
		var ids := ["garage", "missions", "map", "career"]
		var headings := ["GARAGE", "CHALLENGES", "TRAIL MAP", "CAREER"]
		var notes := [Fleet.NAMES[p.vehicle].to_upper() + ("  /  6×6" if app.car.wheel_count == 6 else ""), "%d CONTRACTS" % (Jobs.ROUTES.size()+app.Catalog.VERTICAL_SLICE_10.size()), "%d DISCOVERIES" % p.found.size(), "%d COMPLETE" % p.done.size()]
		var col := (end - x) / 4.
		ui.draw_rect(Rect2(x,h-120,end-x,92), Color("101c23ed"))
		ui.draw_rect(Rect2(x,h-120,end-x,2), Color("74878a"))
		for i in 4:
			var left := x + i * col
			ui.zones[ids[i]] = Rect2(left,h-120,col,92)
			if i: ui.draw_rect(Rect2(left,h-102,1,55),Color("49606a"))
			symbol(ui, Vector2(left+39,h-74), i)
			text(ui, left+78, h-79, notes[i], 17, SOFT)
			text(ui, left+78, h-48, headings[i], 28, WHITE, true)
	elif app.menu == "garage":
		text(ui, x, y + 35, "BINARY BUILDS   /   VEHICLE BAY", 19, GOLD)
		text(ui, x, y + 107, Fleet.NAMES[p.vehicle].to_upper(), 49 if p.vehicle >= 4 else 77, WHITE, true)
		text(ui, x, y + 143, Fleet.CLASSES[p.vehicle].to_upper() + "    /    0%d OF 0%d" % [p.vehicle + 1, Fleet.SPECS.size()], 23)
		tile(ui, "vehicle_prev", Rect2(x, y + 168, 154, 57), "PREV")
		tile(ui, "vehicle_next", Rect2(x + 165, y + 168, 163, 57), "NEXT", "", true)
		var spec = app.car.spec
		var peak: = 0
		for point in spec.torque: peak = maxi(peak, int(point.y))
		for i in 3:
			var values: = ["%d KG" % int(app.car.mass), "%d NM" % int(peak * app.car.engine_gain), "%.2f M" % spec.wheelbase]
			text(ui, x + i * 133, y + 267, ["MASS", "TORQUE", "WHEELBASE"][i], 16, SOFT)
			text(ui, x + i * 133, y + 300, values[i], 29, WHITE, true)
		var fitted: Dictionary = p.parts.get(str(p.vehicle),{}).get("fitted",{})
		var parts: = [["paint", "PAINT", app.Screens.PAINT[p.paint]], ["tyres", "TYRES", "Bog tread" if p.tyres else "All terrain"], ["tune", "ENGINE", "High torque" if p.tune else "Stock"], ["rack", "BASKET", "Fitted" if p.rack else "Removed"]]
		for i in parts.size():
			var part = parts[i]
			if (i == 1 and fitted.has("wheels")) or (i == 2 and fitted.has("engine")):
				part = ["parts",part[1],"Custom"]
			tile(ui, part[0] if part[0] != "parts" else "upgrade_"+str(i), Rect2(x + (i % 2) * 169, y + 324 + int(i / 2) * 88, 160, 79), part[2].to_upper(), part[1])
		tile(ui, "service", Rect2(x, y + 510, 330, 55), "SERVICE & END RUN")
		tile(ui, "back", Rect2(x, y + 594, 153, 55), "BACK")
		tile(ui, "drive", Rect2(end - 196, y + 577, 196, 72), "DRIVE", "AUTO-SAVED", true)
		tile(ui,"fleet",Rect2(x+168,y+594,160,55),"FLEET")
		tile(ui,"parts",Rect2(x+343,y+594,180,55),"UPGRADES")
		if app.body.mud > 0.001: tile(ui, "wash", Rect2(end - 567, y + 7, 164, 52), "WASH", "", true)
		tile(ui, "studio", Rect2(end - 391, y + 7, 188, 52), "LIGHT  /  "+["NEUTRAL","ICE","SUNSET"][app.gallery.bay.lighting])
		text(ui, end - 250, y + 85, "DRAG TO ORBIT    /    PINCH TO ZOOM", 17, WHITE)
		tile(ui, "rotate", Rect2(end - 191, y + 7, 191, 52), "ROTATE VIEW")
	else:
		text(ui, x, y + 38, "RAW TORQUE    /    DRIVER LOG", 19, GOLD)
		text(ui, x, y + 108, "CAREER", 71, WHITE, true)
		text(ui, x, y + 156, "%d XP      %d COINS      %d DISCOVERIES" % [p.xp, p.credits, p.found.size()], 24)
		tile(ui, "store", Rect2(x + 435, y + 585, 226, 60), "REWARDS")
		var row: = 0
		for id in Jobs.ROUTES:
			text(ui, x, y + 200 + row * 46, Jobs.ROUTES[id].name, 26)
			text(ui, x + 235, y + 200 + row * 46, "CLEARED" if id in p.done else "OPEN", 20, GOLD if id in p.done else SOFT)
			row += 1
		text(ui,x+460,y+205,"%d / 10 MOSSGATE    •    %d REP" % [p.done.filter(func(id): return id.begins_with("vs_")).size(), p.reputation],24,GOLD)
		text(ui, x, y + 521, "BEST BRIDGE SPRINT     " + ("%.1f s" % (p.best / 60.0) if p.best > 0 else "—"), 23)
		tile(ui, "back", Rect2(x, y + 585, 167, 60), "BACK")
		tile(ui, "missions", Rect2(x + 183, y + 585, 208, 60), "CHALLENGES", "", true)
	if app.career.error or app.career.save.warning != "":
		text(ui, x, h - 10, "Save failed" if app.career.error else app.career.save.warning, 17, GOLD)

static func settings(app, ui):
	var p = app.career.save.data
	var x: float = ui.margin + 24
	var y: float = (ui.size.y - 650) * 0.5
	var width: float = minf(932.0, ui.size.x - 2 * x)
	var step: = (width + 12.0) / 3.0
	shade(ui)
	ui.draw_rect(Rect2(x - 15, y - 12, width + 30, 673), Color("0b151bf3"))
	text(ui, x, y + 53, "SETTINGS", 58, WHITE, true)
	tile(ui, "reduced_motion", Rect2(x+width-501,y+3,258,66), "MOTION   /   "+("REDUCED" if p.reduced_motion else "FULL"))
	tile(ui, "blur", Rect2(x+width-231,y+3,231,66), "SPEED BLUR   /   " + ("ON" if p.blur else "OFF"))
	var entries: = [
		["graphics", "QUALITY", app.Screens.TIERS[p.graphics]], ["fps", "FRAME LIMIT", ["Auto", "30 FPS", "60 FPS"][p.fps]], ["scale", "3D RESOLUTION", ["Preset", "70%", "85%", "100%"][p.scale]], 
		["light", "TIME OF DAY", ["Day", "Sunset", "Night"][p.light]], ["weather", "WEATHER", ["Clear", "Rain", "Fog"][p.weather]], ["shadows", "SHADOWS", "Preset" if p.shadows else "Off"], 
		["steering", "STEERING", app.Screens.MODES[p.steering]], ["sensitivity", "SENSITIVITY", ["Light", "Normal", "High"][p.sensitivity]], ["layout", "PEDAL POSITION", ["Low", "Mid", "High"][p.layout]], 
		["follow", "CAMERA FOLLOW", ["Relaxed", "Balanced", "Tight"][p.follow]], ["lights", "HEADLIGHTS", ["Auto", "On", "Off"][p.lights]], ["speedometer", "SPEED UNITS", "MPH" if p.speedometer else "KM/H"], 
		["audio", "SOUND", "On" if p.audio else "Off"], ["vibrate", "VIBRATION", "On" if p.vibrate else "Off"]]
	for i in entries.size():
		var row = entries[i]
		tile(ui, row[0], Rect2(x + (i % 3) * step, y + 82 + int(i / 3) * 97, step - 12, 86), row[2].to_upper(), row[1])
	tile(ui, "back", Rect2(x + 2 * step, y + 470, step - 12, 86), "BACK", "RETURN", true)
	var status: = "%s    /    %d FPS LIMIT    /    %d%% RESOLUTION" % [app.Screens.TIERS[app.tier+1].to_upper(), app.target_fps, roundi(ui.get_viewport().scaling_3d_scale * 100)]
	tile(ui,"controls",Rect2(x+width-212,y+569,212,58),"TOUCH SETUP")
	text(ui, x, y + 600, status, 22, WHITE)
	var note: = "Speed blur requires Medium or higher. Reflections at the ford require High or Ultra."
	if app.career.error or app.career.save.warning != "": note = "Settings could not be saved." if app.career.error else app.career.save.warning
	text(ui, x, y + 634, note, 20, SOFT)

static func store(app, ui):
	var p = app.career.save.data
	var eco = app.Economy
	var x: float = ui.margin + 24
	var y: float = (ui.size.y - 652) * 0.5
	var w: float = ui.size.x - 2 * x
	var col: = (w - 32) * 0.5
	ui.draw_rect(Rect2(0, 0, ui.size.x, ui.size.y), Color("0c171cf6"))
	text(ui, x, y + 53, "TRAIL REWARDS", 56, WHITE, true)
	text(ui, x + col + 32, y + 49, "LEVEL %d     /     %d XP" % [eco.level(p), p.xp], 28)
	text(ui, x + w - 222, y + 49, "%d COINS" % p.credits, 31, GOLD, true)
	var progress: = 1.0 if eco.level(p) == eco.MAX_LEVEL else float(p.xp % 150) / 150.0
	ui.draw_rect(Rect2(x, y + 72, w, 5), INK)
	ui.draw_rect(Rect2(x, y + 72, w * progress, 5), GOLD)
	text(ui, x, y + 116, "GARAGE STORE", 21, GOLD)
	text(ui, x + col + 32, y + 116, "ACHIEVEMENTS    /    TAP TO CLAIM", 21, GOLD)
	var i: = 0
	for id in eco.ITEMS:
		var item = eco.ITEMS[id]
		var owned: bool = id in p.owned
		var price: String = "OWNED" if owned else "%d COINS" % item[2]
		var rect: = Rect2(x, y + 132 + i * 95, col, 84)
		tile(ui, "buy_" + id, rect, item[0].to_upper() + "    /    " + price, item[1].to_upper() + "    •    LV %d" % item[3], app.selection == id)
		if owned: ui.zones.erase("buy_" + id)
		i += 1
	var count: int = eco.level(p) - p.paid_level
	tile(ui, "claim_level", Rect2(x, y + 417, col, 84), "CLAIM %d COINS" % (75 * count) if count else "LEVEL BONUS", "75 COINS PER LEVEL    /    150 XP", count > 0)
	i = 0
	for id in eco.BADGES:
		var row = eco.BADGES[id]
		var ready: bool = eco.earned(p, id) and id not in p.claimed
		var state: String = "CLAIMED" if id in p.claimed else "+%d COINS" % row[2]
		tile(ui, "claim_" + id, Rect2(x + col + 32, y + 132 + i * 76, col, 69), row[0].to_upper() + "    /    " + state, row[1].to_upper(), ready)
		if id in p.claimed: ui.zones.erase("claim_" + id)
		i += 1
	text(ui, x, y + 552, app.store_note if app.store_note != "" else "Earn coins by discovering stops and finishing contracts.", 24)
	tile(ui, "back", Rect2(x, y + 582, 165, 63), "BACK")
	if app.account.enabled(): tile(ui, "account", Rect2(x + 185, y + 582, 288, 63), "TEST COINS  /  ACCOUNT")
	if app.selection != "":
		var offer = eco.ITEMS[app.selection]
		tile(ui, "confirm", Rect2(x + col + 32, y + 582, col, 63), "BUY " + offer[0].to_upper() + "   /   %d COINS" % offer[2], "", true)

static func expansion(app, ui):
	var p: Dictionary = app.career.save.data
	var x: float = ui.margin + 34
	var y: float = (ui.size.y-650)*.5
	var w: float = ui.size.x - 2*x
	var half := (w-18)*.5
	var titles := {"missions":"MOSSGATE CHALLENGES","fleet":"VEHICLE FLEET","controls":"TOUCH SETUP","parts":"WORKSHOP"}
	var back := "back"
	ui.draw_rect(Rect2(Vector2.ZERO,ui.size),Color("0c171cf6"))
	text(ui,x,y+19,"BINARY BUILDS    /    OFFROAD",17,GOLD)
	text(ui,x,y+73,titles[app.menu],52,WHITE,true)
	text(ui,x+w-303,y+63,"%d COINS   /   %d REP" % [p.credits,p.reputation],23,GOLD)
	var note := ""
	match app.menu:
		"missions":
			for i in app.Catalog.VERTICAL_SLICE_10.size():
				var job: Dictionary = app.Catalog.VERTICAL_SLICE_10[i]
				var sub := "LV %d    /    %s" % [job.difficulty,"CLEARED" if job.id in p.done else "+%d COINS" % job.credits]
				if not job.allow_recovery: sub += "    /    NO RESET"
				tile(ui,"job_"+job.id,Rect2(x+(i%2)*(half+18),y+95+int(i/2)*94,half,82),"%02d    %s" % [i+1,job.name.to_upper()],sub,p.job==job.id)
			tile(ui,"classic",Rect2(x+190,y+580,280,64),"CLASSIC CONTRACTS")
			tile(ui,"job_",Rect2(x+w-330,y+580,330,64),"ABANDON   /   FREE ROAM")
		"fleet":
			back = "back_parts"
			for i in Fleet.NAMES.size():
				var sub: String = Fleet.CLASSES[i].to_upper()
				if i==3 and "kestrel" not in p.owned: sub = "UNLOCK IN STORE   /   LV 2   •   600 COINS"
				tile(ui,"rig_"+str(i),Rect2(x+(i%2)*(half+18),y+98+int(i/2)*110,half,96),Fleet.NAMES[i].to_upper(),sub,i==p.vehicle)
			note = app.store_note if app.store_note != "" else "Switching vehicles returns you to the last checkpoint."
		"controls":
			back = "back_controls"
			var step := (w+12)/3.
			var i := 0
			for key in app.Controls.CHOICES:
				var value = p.controls[key]
				var units := str(roundi(value))+" PX" if key in ["wheel_size","pedal_offset_x","pedal_offset_y"] else ""
				if key=="left_handed": units = "ON" if value else "OFF"
				elif units=="": units = str(roundi(value*100))+"%"
				tile(ui,"control_"+key,Rect2(x+(i%3)*step,y+110+int(i/3)*146,step-12,130),units,key.replace("_"," ").to_upper())
				i += 1
			note = "Tap to cycle. Sensitivity adjusts the base setting. Vibration must be enabled in Settings."
		"parts":
			back = "back_parts"
			for i in app.Parts.SLOTS.size():
				var slot: String = app.Parts.SLOTS[i]
				var kit: Dictionary = p.parts.get(str(p.vehicle),{"owned":[],"fitted":{}})
				var step := (w-214)/3.
				var top: float = y+92+i*68
				text(ui,x,top+40,slot.to_upper(),21,SOFT)
				var options: Array = [""] + app.Parts.OPTIONS[i]
				for j in options.size():
					var id: String = options[j]
					var item: Dictionary = app.Parts.part(slot,id)
					var active: bool = kit.fitted.get(slot,"")==id
					var sub := "FITTED" if active else ("EQUIP" if id=="" or id in kit.owned else "BUY   /   %d COINS" % item.cost)
					tile(ui,"fit:"+slot+":"+id,Rect2(x+214+j*step,top,step-10,62),item.get("name","Stock").to_upper(),sub,active)
			note = app.store_note if app.store_note != "" else Fleet.NAMES[p.vehicle]+"   /   Tap BUY to purchase and fit on this vehicle. Stock restores base tuning."
	tile(ui,back,Rect2(x,y+580,170,64),"BACK")
	if note != "": text(ui,x+192,y+621,note,22,GOLD)
