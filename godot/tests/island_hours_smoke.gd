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
	_check(meadow_hour.target != null and meadow_hour.target.collision_layer == 2, "The hourglass is a standard layer-2 zap target")
	_check(explorer.collision_mask & meadow_hour.target.collision_layer == 0, "The walking body does not collide with the hourglass target")
	_check(explorer.aim.collision_mask & meadow_hour.target.collision_layer != 0, "The aim ray still sees the hourglass target")
	_check(meadow_hour.stand != null, "The hourglass has a physical stand")
	# Sweep the actual capsule through the glass; mask algebra alone would miss a
	# world collider that happens to share the target's footprint.
	var sweep_from := Transform3D(Basis(), meadow_hour.stand.global_position + Vector3(0, 0.08, 3.2))
	_check(not explorer.test_move(sweep_from, Vector3(0, 0, -3.2)), "The explorer capsule sweeps through the hourglass")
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

	# Alpha 11.2 first find: the Moon Kettle only appears at night. The guard is
	# the hour gate, the custom trophy and the proximity discovery together.
	var kettle_spec: Dictionary = {}
	for candidate: Dictionary in game.catalog.zones["meadow"].secrets:
		if candidate.id == "meadow-kettle":
			kettle_spec = candidate
	_check(kettle_spec.get("hour", "") == "night", "The Moon Kettle is authored as a night-only secret")
	var found_line: Array = kettle_spec.get("found", [])
	_check(found_line.size() >= 2 and str(found_line[0]) == "secret-meadow-kettle", "The Moon Kettle names its authored baked line")
	_check(found_line.size() >= 2 and game.catalog.clip(str(found_line[0])) != null, "The Moon Kettle line has a shipped recording")
	var kettle := game.island.secrets.get("meadow-kettle") as Node3D
	_check(kettle != null, "The Moon Kettle exists before it is found")
	meadow_hour.apply_hour("dawn", false)
	await _frames(2)
	_check(kettle != null and not kettle.visible, "The Moon Kettle is hidden during the day")
	meadow_hour.apply_hour("night", false)
	await _frames(2)
	_check(kettle != null and kettle.visible, "The Moon Kettle appears at night")
	if kettle != null:
		explorer.global_position = kettle.global_position
		await _frames(3)
	_check(game.progress.discoveries.has("meadow-kettle"), "Reaching the Moon Kettle records the discovery")
	_check(not game.island.secrets.has("meadow-kettle"), "The found Moon Kettle leaves the world")
	var kettle_reload := AdventureSave.new(game.catalog, game.save_base)
	_check(kettle_reload.discoveries.has("meadow-kettle"), "A reload keeps the Moon Kettle discovery")
	_check(not is_instance_valid(kettle) or not kettle.is_visible_in_tree(), "The found Moon Kettle leaves the camera")
	var bad_hours := []
	for zone: String in game.catalog.zones:
		for spec: Dictionary in game.catalog.zones[zone].get("secrets", []):
			if spec.has("hour") and not HourRules.is_valid(str(spec.hour)):
				bad_hours.append("%s:%s" % [zone, spec.id])
	_check(bad_hours.is_empty(), "Every authored secret hour names a real hour")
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
	# Walk into the hint radius and prove both the source signal and the island
	# relay fire with the shipped line; the meadow then queues it behind speech.
	if game.island.id != "meadow":
		game._travel("meadow")
		await _frames(8)
	var meadow_hint_hour: IslandHour = game.island.hour
	var direct: Array = [null]
	var relayed: Array = [null]
	meadow_hint_hour.hinted.connect(func(line: Array) -> void: direct[0] = line)
	game.island.hour_hinted.connect(func(line: Array) -> void: relayed[0] = line)
	meadow_hint_hour.hinted_once = false
	meadow_hint_hour.hint_cooldown = 0.0
	explorer.global_position = meadow_hint_hour.stand.global_position + Vector3(0, 0, 2.5)
	meadow_hint_hour.tick(0.1, explorer)
	_check(direct[0] is Array and not direct[0].is_empty() and direct[0][0] == "hour-hint", "Walking near the hourglass fires the hint line")
	_check(relayed[0] is Array and relayed[0] == direct[0], "The island relays the hint to the meadow's speech queue")
	# With speech already on the one channel, the same relay must append to the
	# queue rather than cutting the line that is playing.
	var hint_line: Array = game.catalog.hour_hint
	var hint_clip := game.catalog.clip(str(hint_line[0])) as AudioStream
	game.line_queue.clear()
	if hint_clip:
		game.voice.stream = hint_clip
		game.voice.play()
		await process_frame
		game.island.hour_hinted.emit(hint_line)
		_check(game.line_queue.has(hint_line), "The hint queues behind speech already playing")
		game.voice.stop()
		game.line_queue.erase(hint_line)
	else:
		_check(false, "The hint queue test has a playable clip")
	meadow_hint_hour.hinted_once = true
	meadow_hint_hour.hint_cooldown = IslandHour.HINT_COOLDOWN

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
