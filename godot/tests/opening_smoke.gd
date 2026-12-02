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
	_check(game.opening.current_position().distance_to(Vector3(-22, 0, 8)) < 5.0, "Pip points at sleepy Mossy Puff first")
	var intro: Array = game.opening.intro_line()
	_check(not intro.is_empty() and game.catalog.clip(intro[0]) != null, "The opening line has a shipped recording")

	game.opening.collect("meadow-sunbeam-mossy")
	await _frames(3)
	_check(game.progress.sunbeam_count() == 1, "Waking Mossy Puff earns the first sunbeam")
	_check(game.progress.discoveries.has("meadow-sunbeam-mossy"), "The first sunbeam is saved")
	_check(game.opening.current_position().distance_to(Vector3(-7.5, 0, 14)) < 5.0, "The marker moves to the trail sunbeam")

	var trail: Node3D = game.opening.beams.get("meadow-sunbeam-trail")
	_check(trail != null, "The trail sunbeam has a physical marker")
	explorer.position = trail.global_position + Vector3.UP * 0.3
	await _frames(5)
	_check(game.progress.sunbeam_count() == 2, "Walking into a sunbeam collects it")

	var root_beam: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	_check(root_beam != null, "The third sunbeam has a physical marker")
	explorer.position = root_beam.global_position + Vector3.UP * 0.3
	await _frames(5)
	_check(game.progress.sunbeam_count() == 3, "The third sunbeam completes the count")
	_check(game.progress.opening_ready(), "Three sunbeams wake the opening")
	_check(game.island.portals[0].get_meta("destination") == "grove" and not game.island.portals[0].get_meta("locked"), "The Grove arch opens")
	_check(game.tree_light.visible, "The Star Tree lights up")
	_check(game.hud.opening_total == 3 and game.hud.opening_count == 3, "The HUD mirrors the full count")

	game.opening.tick(0.016)
	if is_instance_valid(game.opening.starling):
		explorer.position = game.opening.starling.global_position + Vector3.UP * 0.3
		await _frames(4)
		_check(game.progress.discoveries.has("meadow-starling"), "The hidden starling is a proximity discovery")

	var saved := AdventureSave.new(game.catalog, base)
	_check(saved.sunbeam_count() == 3 and saved.opening_ready(), "Sunbeam progress survives a reload")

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
