# Native evidence for Alpha 11.2's first find: walk to the Meadow Moon Kettle at
# night, collect it through the ordinary proximity path, hear/caption its baked
# line, save it, and capture the found state.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	# qa_base._run() has already booted the isolated game and will shut it down.
	await _skip_cinematic()
	game.island.hour.apply_hour("night", false)
	await _frames(4)
	var spec: Dictionary = {}
	for candidate: Dictionary in game.catalog.zones["meadow"].secrets:
		if candidate.id == "meadow-kettle":
			spec = candidate
			break
	var found_line: Array = spec.get("found", [])
	var kettle := game.island.secrets.get("meadow-kettle") as Node3D
	_check(not spec.is_empty() and String(spec.get("hour", "")) == "night", "The Moon Kettle is authored for night")
	_check(found_line.size() >= 2 and str(found_line[0]) == "secret-meadow-kettle", "The Moon Kettle has its authored baked line")
	_check(found_line.size() >= 2 and game.catalog.clip(str(found_line[0])) != null, "The Moon Kettle line has a shipped recording")
	_check(kettle != null and kettle.visible, "The Moon Kettle is visible at night")
	if kettle == null:
		return
	# Frame the still before discovery. The player stands outside the 1.85 m
	# proximity radius, and the shot uses the player's own camera.
	var approach := Vector3(kettle.global_position.x, game.island._ground_at(kettle.global_position.x, kettle.global_position.z + 3.2) + 0.08, kettle.global_position.z + 3.2)
	explorer.global_position = approach
	explorer.camera.make_current()
	_aim_at(kettle.global_position + Vector3(0, 0.25, 0))
	await _frames(3)
	await _capture("meadow-moon-kettle")
	# Collect it the way a child does: point at the kettle and walk forward.
	# This deliberately does not call the discovery signal or set the save.
	_key(KEY_W, true)
	var discovered := false
	for i in 180:
		await physics_frame
		if game.progress.discoveries.has("meadow-kettle"):
			discovered = true
			break
	_key(KEY_W, false)
	await _frames(3)
	_check(discovered, "Walking into the Moon Kettle records the discovery")
	_check(not game.island.secrets.has("meadow-kettle"), "The found Moon Kettle leaves the world")
	await _frames(8)
	_check(not is_instance_valid(kettle) or not kettle.is_visible_in_tree(), "The found Moon Kettle leaves the camera")
	_check(found_line.size() >= 2 and game.hud.caption_card.visible and game.hud.caption.text == str(found_line[1]), "The Moon Kettle found line is captioned")
	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.discoveries.has("meadow-kettle"), "A reload keeps the Moon Kettle discovery")
	await _seconds(0.35)
	await _capture("meadow-moon-kettle-found")
