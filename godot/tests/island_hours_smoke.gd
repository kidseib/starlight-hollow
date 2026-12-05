extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var explorer
var base := "user://island-hours-%d" % Time.get_ticks_usec()
var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(5)
	game._enter()
	await _frames(4)
	# Zap bursts are visual-only; turn them off so the test measures the hour
	# rules without leaving particle nodes alive at shutdown.
	explorer.reduced_motion = true
	_check(game.catalog.hours.size() == 7, "Seven authored hours are loaded")
	_check(HourRules.ORDER.size() == 7 and HourRules.is_valid("night"), "The hour ring validates its own keys")
	_check(not HourRules.is_valid("teatime"), "Unknown hours are rejected")
	_check(HourRules.next("night") == "dawn", "The hour ring wraps from night to dawn")
	_check(game.island.hour != null, "Meadow has its hourglass")
	_check(game.progress.hour_for("meadow") == "dawn", "Meadow starts at its authored dawn")

	var meadow_hour: IslandHour = game.island.hour
	_check(meadow_hour.target != null and meadow_hour.target.collision_layer == ZapTarget.PASSABLE_LAYER, "The hourglass is zappable without blocking a walk")
	_check(meadow_hour.stand != null, "The hourglass has a physical stand")
	var moods := {}
	for key: String in HourRules.ORDER:
		meadow_hour.apply_hour(key, false)
		var env: Environment = game.get_node("Air").environment
		var sky := env.sky.sky_material as ProceduralSkyMaterial
		var mood := "%s|%.3f|%s|%.2f|%s" % [
			sky.sky_top_color.to_html(false),
			env.fog_density,
			str(meadow_hour.stars.visible),
			game.get_node("Sun").light_energy,
			str(meadow_hour.lamp_light.visible),
		]
		_check(not moods.has(mood), "Hour %s has a distinct sky, fog, sun and lamp mood" % key)
		moods[mood] = true
	_check(moods.size() == 7, "All seven hours produce distinct moods")
	meadow_hour.apply_hour(game.progress.hour_for("meadow"), false)

	var zones := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
	for zone: String in zones:
		if game.island.id != zone:
			game._travel(zone)
			await _frames(8)
		_check(game.island.id == zone, "Travelled to " + zone)
		_check(game.island.hour != null, zone + " has an hourglass")
		var hour: IslandHour = game.island.hour
		_check(hour.hour_key == game.progress.hour_for(zone), zone + " starts at its saved or authored hour")
		var before := hour.hour_key
		var line: Array = game.catalog.hours[before].get("line", [])
		_check(line.size() >= 2 and game.catalog.clip(str(line[0])) != null, zone + " hour line has a shipped recording")
		hour.target.zap()
		await _frames(2)
		_check(hour.hour_key == HourRules.next(before), zone + " hourglass advances the hour")
		_check(game.progress.hours.get(zone, "") == hour.hour_key, zone + " hour choice is saved")
		var saved: Array = game.catalog.hours[hour.hour_key].get("line", [])
		_check(saved.size() >= 2 and game.catalog.clip(str(saved[0])) != null, zone + " new hour line has a shipped recording")

	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.hour_for("cove") == game.progress.hour_for("cove"), "A reload restores the chosen hour")
	_check(not game.progress.set_hour("meadow", "invented-hour"), "An invented hour is rejected")
	_check(game.catalog.hour_hint.size() >= 2 and game.catalog.clip(str(game.catalog.hour_hint[0])) != null, "The hourglass hint has a shipped recording")

	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	game.queue_free()
	await process_frame
	print("Island hours smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS: ", label)
	else:
		errors += 1
		printerr("FAIL: ", label)
