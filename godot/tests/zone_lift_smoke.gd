extends SceneTree

## 11.15 vertical slice guard: the Falls and Cove row stations really build the
## shared carry/step bodies, Cove's memory station deliberately keeps its
## demonstrated row, and each lifted zone's post-star keepsake appears only on a
## return visit, earns exactly one Story page, and survives a reload.

const GAME := preload("res://world/meadow.tscn")

var game
var errors := 0
var base := "user://zone-lift-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(5)
	game._enter()
	await _frames(5)

	game._travel("falls")
	await _frames(12)
	_check(is_instance_valid(game.island) and game.island.id == "falls", "The test reaches the Falls")
	_check(game.island.keepsake == null, "The Falls keepsake is absent before its star")
	var falls_ids := ["falls-count", "falls-add", "falls-more", "falls-order", "falls-sub"]
	for id in falls_ids:
		var station := _lesson(id)
		_check(station != null, "The Falls station %s exists" % id)
		if station == null:
			continue
		_check(station.physical == ("step" if id == "falls-order" else "carry"),
			"%s uses the shared physical verb" % id)
		_check(station.targets.is_empty(), "%s has no answer-row targets" % id)
	var count := _lesson("falls-count")
	_check(count != null and count.item_nodes.size() == 3 and count.fixture != null,
		"The counting station builds three loose stones and a hollow")
	var order := _lesson("falls-order")
	_check(order != null and order.step_pads.size() == 4,
		"The number-order station builds four step pads")

	# Earning the star in this load must not pop the keepsake into the same
	# visit. It appears only when a later island build sees the saved star.
	game.progress.stars["falls"] = true
	game._travel("meadow")
	await _frames(8)
	game._travel("falls")
	await _frames(12)
	_check(game.island.keepsake != null, "The Falls keepsake appears on the return visit")
	if game.island.keepsake != null:
		var keepsake: IslandKeepsake = game.island.keepsake
		_check(not game.progress.story_pages.has(IslandKeepsake.PAGES["falls"]),
			"The Falls keepsake starts unearned")
		_check(game.island.inventor.global_position.distance_to(keepsake.global_position) < 6.0,
			"Wick has moved to the Falls test flight on the return visit")
		var low := INF
		for child in keepsake.find_children("*", "MeshInstance3D", true, false):
			var mesh := child as MeshInstance3D
			low = minf(low, (mesh.global_transform * mesh.get_aabb()).position.y)
		_check(low > -0.25, "The Falls keepsake settles on the ground")
		keepsake.target.zap()
		await _frames(4)
		_check(game.progress.story_pages.has(IslandKeepsake.PAGES["falls"]),
			"The Falls keepsake earns its Story page")
		_check(keepsake.sign.text == "STORY KEPT", "The Falls keepsake records the story in the world")
		var pages: int = game.progress.story_pages.size()
		keepsake.target.zap()
		await _frames(3)
		_check(game.progress.story_pages.size() == pages, "Re-zapping the Falls keepsake pays no second page")
		var reload := AdventureSave.new(game.catalog, game.save_base)
		_check(reload.story_pages.has(IslandKeepsake.PAGES["falls"]),
			"A reload keeps the Falls keepsake page")

	game.progress.stars["cove"] = true
	game._travel("cove")
	await _frames(14)
	_check(is_instance_valid(game.island) and game.island.id == "cove", "The test reaches the Cove")
	var cove_ids := ["cove-count", "cove-add", "cove-take", "cove-match", "cove-more"]
	for id in cove_ids:
		var station := _lesson(id)
		_check(station != null and station.physical == "carry",
			"%s uses the shared carry verb" % id)
		if station != null:
			_check(station.targets.is_empty(), "%s has no answer-row targets" % id)
	var memory := _lesson("cove-memory")
	_check(memory != null and memory.physical == "" and memory.targets.size() == 4,
		"The memory station keeps its demonstrated four-picture row")
	_check(memory != null and str(memory.definition.get("kind", "")) == "memory" and str(memory.definition.get("study", "")) == "memory",
		"The kept row is still the memory lesson, not a renamed pick")
	_check(memory != null and memory.definition.get("answers", []) == ["turtle", "fish", "crab"],
		"The memory row still demonstrates and asks for the same three pictures")
	if memory != null:
		var prompt: Array = memory.definition.get("prompt", [])
		_check(prompt.size() == 2 and FileAccess.file_exists("res://assets/adventure_voice/%s.ogg" % str(prompt[0])),
			"The memory row still has its spoken prompt clip")
	for zone in ["falls", "cove"]:
		for table in [IslandKeepsake.LINES, IslandKeepsake.REPEATS]:
			var line: Array = table[zone]
			_check(str(line[0]) != "" and FileAccess.file_exists("res://assets/adventure_voice/%s.ogg" % str(line[0])),
				"The %s return beat has a baked voice clip" % zone)
	var warm_preview := IslandKeepsake.warm_preview(game)
	_check(warm_preview.get_child_count() == 2, "Both return props render in the covered first-view warmup")
	warm_preview.queue_free()
	await _frames(1)
	_check(game.island.keepsake != null, "The Cove keepsake appears on the return visit")
	if game.island.keepsake != null:
		var cove_keepsake: IslandKeepsake = game.island.keepsake
		_check(game.island.beachcomber.global_position.distance_to(cove_keepsake.global_position) < 6.0,
			"The Admiral has moved to the Cove review stand on the return visit")
		cove_keepsake.target.zap()
		await _frames(4)
		_check(game.progress.story_pages.has(IslandKeepsake.PAGES["cove"]),
			"The Cove keepsake earns its Story page")
		var cove_pages: int = game.progress.story_pages.size()
		cove_keepsake.target.zap()
		await _frames(3)
		_check(game.progress.story_pages.size() == cove_pages,
			"Re-zapping the Cove keepsake pays no second page")
		var cove_reload := AdventureSave.new(game.catalog, game.save_base)
		_check(cove_reload.story_pages.has(IslandKeepsake.PAGES["cove"]),
			"A reload keeps the Cove keepsake page")

	await _stop()
	print("Zone lift smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _lesson(id: String) -> LessonStation:
	for item: LessonStation in game.island.lessons:
		if str(item.definition.get("id", "")) == id:
			return item
	return null


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, message: String) -> void:
	if ok:
		return
	errors += 1
	printerr("FAIL: " + message)


func _stop() -> void:
	if is_instance_valid(game):
		game.queue_free()
	await process_frame
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
