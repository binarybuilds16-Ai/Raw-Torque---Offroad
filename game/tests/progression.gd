extends SceneTree
const Career = preload("res://core/career.gd")
const Profile = preload("res://core/profile.gd")
const Economy = preload("res://core/economy.gd")

func _initialize():
	var career := Career.new()
	var save = career.save
	save.prefix = "user://progression-" + str(Time.get_ticks_usec())
	for id in career.Jobs.ROUTES:
		assert(career.start(id))
		career.ticks = 360
		for gate in career.Jobs.ROUTES[id].gates:
			assert(career.target() == gate)
			if id == "haul" and gate == "Lookout":
				for i in 119: career.visit(gate, true)
				career.visit(gate, false)
				for i in 119: career.visit(gate, true)
				assert(career.target() == gate)
			assert(career.visit(gate, true))
		assert(career.target() == "" and id in save.data.done)
	assert(save.data.best == 360)
	assert(career.start("trial"))
	career.ticks = 450
	for gate in career.Jobs.ROUTES.trial.gates: assert(career.visit(gate, true))
	assert(save.data.best == 360)
	for id in Economy.BADGES.keys() + ["level"]:
		var before: int = save.data.credits
		Economy.trade(career, id)
		assert(save.data.credits > before)
		var after: int = save.data.credits
		Economy.trade(career, id)
		assert(save.data.credits == after)
	for id in Economy.ITEMS:
		var balance: int = save.data.credits
		Economy.trade(career, id)
		Economy.trade(career, id)
		assert(id in save.data.owned and save.data.credits == balance - Economy.ITEMS[id][2])
	var invalid: Dictionary = save.data.duplicate(true)
	invalid.graphics = 6
	assert(not save.commit(invalid))
	assert(career.start("trail") and career.visit("Fork", true))
	var newest: String = save.prefix + "." + str(save.generation % 2)
	var file := FileAccess.open(newest, FileAccess.WRITE)
	file.store_string("{")
	file.close()
	var backup := Profile.new()
	backup.prefix = save.prefix
	backup.restore()
	assert(backup.generation == save.generation - 1 and backup.data.index == 0)
	assert(not backup.warning.is_empty() and not backup.blocked)
	assert(backup.commit(backup.data) and backup.warning.is_empty())
	file = FileAccess.open(newest, FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema": 7, "generation": backup.generation + 1}))
	file.close()
	var future := Profile.new()
	future.prefix = save.prefix
	future.restore()
	assert(future.blocked and not future.commit(future.data))
	print("PROGRESSION PASSED")
	quit()
