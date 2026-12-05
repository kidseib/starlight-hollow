# Native evidence for Alpha 11.2's hour-window finds: the night-only Moon
# Kettle and its daylight counterpart, the Sun Teacup. Both are collected the
# way a child does — aim the player camera, walk into them — and both must leave
# the world, caption their baked line and survive a reload.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	# qa_base._run() has already booted the isolated game and will shut it down.
	await _skip_cinematic()
	game.island.hour.apply_hour("night", false)
	await _frames(4)
	var kettle_spec := _secret("meadow-kettle")
	var teacup_spec := _secret("meadow-teacup")
	var kettle_line: Array = kettle_spec.get("found", [])
	var teacup_line: Array = teacup_spec.get("found", [])
	var kettle := game.island.secrets.get("meadow-kettle") as Node3D
	var teacup := game.island.secrets.get("meadow-teacup") as Node3D
	_check(String(kettle_spec.get("hour", "")) == "night", "The Moon Kettle is authored for night")
	_check(kettle_line.size() >= 2 and str(kettle_line[0]) == "secret-meadow-kettle", "The Moon Kettle has its authored baked line")
	_check(kettle_line.size() >= 2 and game.catalog.clip(str(kettle_line[0])) != null, "The Moon Kettle line has a shipped recording")
	var teacup_hours := HourRules.window(teacup_spec)
	_check(teacup_hours.size() == 2 and teacup_hours.has("dawn") and teacup_hours.has("green-noon"), "The Sun Teacup is authored for dawn and green noon")
	_check(teacup_line.size() >= 2 and game.catalog.clip(str(teacup_line[0])) != null, "The Sun Teacup line has a shipped recording")
	_check(kettle != null and kettle.visible, "The Moon Kettle is visible at night")
	_check(teacup != null and not teacup.visible, "The Sun Teacup sleeps at night")
	if kettle == null or teacup == null:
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
	_check(kettle_line.size() >= 2 and game.hud.caption_card.visible and game.hud.caption.text == str(kettle_line[1]), "The Moon Kettle found line is captioned")
	# Let the kettle's recording and any queued opening line finish so the next
	# still shows the teacup and its own words, not a leftover caption.
	for i in 540:
		await process_frame
		if not game.hud.caption_card.visible:
			break

	# The same patch in the morning belongs to the teacup. The kettle must stay
	# gone, not merely hidden, so the counter cannot be collected twice.
	game.island.hour.apply_hour("dawn", false)
	await _frames(4)
	_check(teacup.visible, "The Sun Teacup appears at dawn")
	_check(not game.island.secrets.has("meadow-kettle"), "The Moon Kettle does not return in the morning")
	var cup_approach := Vector3(teacup.global_position.x, game.island._ground_at(teacup.global_position.x, teacup.global_position.z + 3.0) + 0.08, teacup.global_position.z + 3.0)
	explorer.global_position = cup_approach
	explorer.camera.make_current()
	_aim_at(teacup.global_position + Vector3(0, 0.2, 0))
	await _frames(3)
	await _capture("meadow-sun-teacup")
	_key(KEY_W, true)
	var cup_found := false
	for i in 180:
		await physics_frame
		if game.progress.discoveries.has("meadow-teacup"):
			cup_found = true
			break
	_key(KEY_W, false)
	await _frames(3)
	_check(cup_found, "Walking into the Sun Teacup records the discovery")
	_check(not game.island.secrets.has("meadow-teacup"), "The found Sun Teacup leaves the world")
	await _frames(8)
	_check(not is_instance_valid(teacup) or not teacup.is_visible_in_tree(), "The found Sun Teacup leaves the camera")
	_check(teacup_line.size() >= 2 and game.hud.caption_card.visible and game.hud.caption.text == str(teacup_line[1]), "The Sun Teacup found line is captioned")
	# Shoot while its own line is on screen; the reload proof can come after.
	await _capture("meadow-sun-teacup-found")

	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.discoveries.has("meadow-kettle"), "A reload keeps the Moon Kettle discovery")
	_check(reload.discoveries.has("meadow-teacup"), "A reload keeps the Sun Teacup discovery")


func _secret(id: String) -> Dictionary:
	for candidate: Dictionary in game.catalog.zones["meadow"].secrets:
		if candidate.id == id:
			return candidate
	return {}
