extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var explorer: Explorer
var base := "user://opening-smoke-%d" % Time.get_ticks_usec()
var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(4)
	game._enter()
	await _frames(3)
	_check(game.progress.zone == "meadow", "A new explorer begins in Sunbeam Meadow")
	_check(game.opening != null and game.opening.total == 3, "The opening quest has three sunbeams")
	_check(game.progress.sunbeam_count() == 0, "A new save starts with no sunbeams")
	_check(game.hud.adventure_goal.contains("0 / 3"), "The HUD shows the sunbeam count")
	_check(Vector2(game.opening.current_position().x - -7.8, game.opening.current_position().z - 15.2).length() < 1.0, "Honey points at tangled Mossy Puff first")
	var intro: Array = game.opening.intro_line()
	_check(not intro.is_empty() and game.catalog.clip(intro[0]) != null, "The opening line has a shipped recording")
	# 175 replaced the old cold open (a snoring tree, "sunbeams first") with the
	# spine's opening, which is spoken by the cinematic before control. The beat
	# is now a timing marker with no lines of its own, so these three checks
	# assert the new shape rather than the removed jokes.
	_check(game.cold_open.start_at > 0.0 and not game.cold_open.has_content(),
		"The pre-control beat is a timing marker with no lines of its own")
	_check(game.catalog.cinematic.size() == 2 and str(game.catalog.cinematic[0][0]) == "story-open-one",
		"The opening speaks story-open-one first")
	_check(game.catalog.cinematic.size() == 2 and str(game.catalog.cinematic[1][0]) == "story-open-two",
		"The opening speaks story-open-two second")
	var previous_end := 0.0
	for index in game.cold_open.lines.size():
		var line_row: Dictionary = game.cold_open.lines[index]
		var line_id := str(line_row["line"][0])
		var line_clip: AudioStream = game.catalog.clip(line_id)
		_check(line_clip != null, "The cold-open line %s has a shipped recording" % line_id)
		_check(line_clip != null and game.cold_open.start_at + float(line_row["at"]) + line_clip.get_length() <= game.cold_open.end_at(), "The cold-open line %s fits inside the beat" % line_id)
		if index > 0:
			_check(float(line_row["at"]) >= previous_end, "The cold-open lines do not overlap")
		if line_clip != null:
			previous_end = float(line_row["at"]) + line_clip.get_length()
	var timeline := OpeningTimeline.new()
	timeline.setup(game.catalog, game.cold_open)
	_check(is_equal_approx(timeline.cold_open_start, game.cold_open.start_at), "The opening timeline owns the cold-open start")
	_check(is_equal_approx(timeline.finish_at, game.cold_open.end_at() + 0.4), "The opening timeline derives the finish from the cold-open end")
	_check(timeline.cinematic_lines.size() == 2 and is_equal_approx(float(timeline.cinematic_lines[0]["at"]), 0.4) and is_equal_approx(float(timeline.cinematic_lines[1]["at"]), 2.0), "The opening timeline reads cinematic times from content")
	var no_duration := ColdOpen.new()
	no_duration.setup({
		"line_at": [0.8, 4.8],
		"lines": [
			["opening-cold-open-ahem", "Ahem"],
			["opening-cold-open-sunbeams", "Sunbeams"],
		],
	})
	var omitted_last: Dictionary = no_duration.lines[no_duration.lines.size() - 1]
	var omitted_clip: AudioStream = game.catalog.clip(str(omitted_last["line"][0]))
	_check(omitted_clip != null and no_duration.start_at + float(omitted_last["at"]) + omitted_clip.get_length() <= no_duration.end_at(), "An omitted cold-open duration still clears the last clip")
	var malformed := ColdOpen.new()
	malformed.setup({
		"duration": 4.0,
		"line_at": [2.0, 0.5, 1.0],
		"lines": [
			["opening-cold-open-ahem", "Ahem"],
			["only-an-id"],
			["opening-cold-open-sunbeams", "Sunbeams"],
		],
		"cues": [["leaf", "soon"], ["snore", 0.5]],
	})
	malformed.start()
	malformed.complete()
	_check(malformed.dropped == 2, "Malformed cold-open lines and cues are dropped")
	_check(malformed.line_ids == ["opening-cold-open-sunbeams", "opening-cold-open-ahem"], "Out-of-order cold-open lines are sorted by time")
	_check(malformed.cues_seen == ["snore"], "Malformed cold-open cues do not fire")

	_check(is_instance_valid(game.opening.spark), "A little spark waits in the sapling before the first gate")
	if is_instance_valid(game.opening.spark):
		_check(game.opening.spark.global_position.y > game.explorer.global_position.y + 2.0, "The first find sits above eye level")
		_check(not game.progress.opening_ready() and not game.progress.island_unlocked("grove"), "The spark is before the first gate")
		var spark_found: Array = game.catalog.zones["meadow"].opening.spark.found
		var spark_hint: Array = game.opening.spark_hint_line()
		var spark: Node3D = game.opening.spark
		_check(not spark_found.is_empty() and game.catalog.clip(spark_found[0]) != null, "The spark's payoff has a shipped recording")
		_check(not spark_hint.is_empty() and game.catalog.clip(spark_hint[0]) != null, "The spark's hint has a shipped recording")
		_check(game.opening.spark_sapling.get_node_or_null("TrunkBody") != null, "The sapling is solid")
		NarrationLog.events.clear()
		explorer.position = game.opening.spark_sapling.global_position + Vector3(0, 0.2, 2.2)
		game.opening.tick(0.1)
		_check(game.opening.spark_hinted, "Walking near the sapling earns a spoken hint")
		var hint_reached: bool = game.line_queue.has(spark_hint)
		for event in NarrationLog.events:
			if str(event.get("id", "")) == str(spark_hint[0]):
				hint_reached = true
		_check(hint_reached, "The hint is queued or spoken, not dropped")
		var base_y := spark.global_position.y
		game.opening.spark_target.zap()
		await _frames(20)
		_check(is_instance_valid(spark) and spark.global_position.y > base_y + 0.15, "The freed spark flies upward")
		_check(game.progress.discoveries.has("meadow-first-spark"), "Zapping the stuck spark frees it")
		_check(game.progress.sunbeam_count() == 0, "The first find leaves the sunbeam path intact")

	_check(game.opening.tangles.size() == 3, "Mossy Puff is held by three sleepy vines")
	explorer.using_whisk = true
	explorer.zap_finger = 0
	for tangle in game.opening.tangles.duplicate():
		explorer.position = tangle.global_position + Vector3(0.0, -1.4, -2.2)
		explorer.rotation.y = 0.0
		explorer.camera.rotation.x = 0.0
		for i in 16:
			game.opening.tick(0.1)
	_check(game.opening.rescue_ready, "Holding the Leafwhisk frees Mossy Puff")
	_check(not explorer.using_whisk, "The Leafwhisk goes back to the Starbolt after the rescue")
	_check(game.puff_target.collision_layer == 2, "Mossy Puff becomes zappable after the rescue")
	explorer.zap_finger = -1
	explorer.using_whisk = false
	game.puff_target.zap()
	await _frames(3)
	_check(game.progress.sunbeam_count() == 1, "Waking Mossy Puff earns the first sunbeam")
	_check(game.progress.discoveries.has("meadow-sunbeam-mossy"), "The first sunbeam is saved")
	_check(Vector2(game.opening.current_position().x - 5.6, game.opening.current_position().z - 13.2).length() < 1.0, "The marker moves to the floating trail sunbeam")

	var trail: Node3D = game.opening.beams.get("meadow-sunbeam-trail")
	_check(trail != null, "The trail sunbeam has a physical marker")
	explorer.position = trail.global_position + Vector3.UP * 0.3
	for i in 6:
		game.opening.tick(0.1)
	await _frames(5)
	_check(game.progress.sunbeam_count() == 2, "Jumping into the floating sunbeam collects it")

	var root_beam: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	_check(root_beam != null, "The third sunbeam has a physical marker")
	var bud_target: Node3D = root_beam.get_meta("target")
	# The real route can outrun the voice queue. Seed a superseded progress
	# line, the optional spark payoff and a normal quip so the purge is proven
	# rather than passing on an empty queue.
	game.line_queue = [
		["opening-two-test", "Two sunbeams!", 1.0, ""],
		["opening-spark-hint", "Hint!", 1.0, ""],
		["opening-spark-found", "Spark!", 1.0, ""],
		["honey-test", "Honey!", 1.0, ""],
	]
	bud_target.zap()
	await _frames(5)
	_check(game.progress.sunbeam_count() == 3, "Zapping the golden bud completes the count")
	_check(game.progress.opening_ready(), "Three sunbeams wake the opening")
	_check(game.island.portals[0].get_meta("destination") == "grove" and not game.island.portals[0].get_meta("locked"), "The Grove arch opens")
	var stale_opening := false
	for queued in game.line_queue:
		if queued is Array and not queued.is_empty():
			var queued_id := str(queued[0])
			if queued_id.begins_with("opening-") and queued_id != "opening-spark-found":
				stale_opening = true
	_check(not stale_opening, "The open gate drops stale sunbeam and hint lines")
	var kept_spark := false
	var kept_hint := false
	var kept_honey := false
	for queued in game.line_queue:
		if queued is Array and not queued.is_empty():
			var queued_id := str(queued[0])
			if queued_id == "opening-spark-found":
				kept_spark = true
			elif queued_id == "opening-spark-hint":
				kept_hint = true
			elif queued_id == "honey-test":
				kept_honey = true
	_check(kept_spark, "The optional spark payoff survives the gate purge")
	_check(not kept_hint, "The stale spark hint is dropped at the gate")
	_check(kept_honey, "Non-opening queued lines survive the gate purge")
	_check(game.tree_light.visible, "The Star Tree lights up")
	_check(game.hud.opening_total == 3 and game.hud.opening_count == 3, "The HUD mirrors the full count")

	game.opening.tick(0.016)
	if is_instance_valid(game.opening.starling):
		explorer.position = game.opening.starling.global_position + Vector3.UP * 0.3
		await _frames(4)
		_check(game.progress.discoveries.has("meadow-starling"), "The hidden starling is a proximity discovery")

	var saved := AdventureSave.new(game.catalog, base)
	_check(saved.sunbeam_count() == 3 and saved.opening_ready(), "Sunbeam progress survives a reload")
	_check(saved.discoveries.has("meadow-first-spark"), "The first spark survives a reload")

	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	game.queue_free()
	await process_frame
	print("Opening smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error(message)
