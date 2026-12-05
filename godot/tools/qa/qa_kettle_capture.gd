# Native evidence for Alpha 11.2's hour-window finds: the night-only Moon
# Kettle, its daylight counterpart the Sun Teacup, and the Grove's Between Bell.
# Every find is collected the way a child does — aim the player camera, walk
# into it — and must leave the world, caption its baked line and survive a
# reload.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	# qa_base._run() has already booted the isolated game and will shut it down.
	await _skip_cinematic()
	var meadow := await _meadow_finds()
	if not meadow:
		return
	await _grove_bell()


## The Meadow pair shares one patch and two windows: the kettle owns night, the
## teacup owns dawn and green noon. Returns false when either prop is missing.
func _meadow_finds() -> bool:
	game.island.hour.apply_hour("night", false)
	await _frames(4)
	var kettle_spec := _secret("meadow", "meadow-kettle")
	var teacup_spec := _secret("meadow", "meadow-teacup")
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
		return false
	# Frame the still before discovery. The player stands outside the 1.85 m
	# proximity radius, and the shot uses the player's own camera.
	await _frame_and_capture(kettle, "meadow-moon-kettle")
	# Collect it the way a child does: point at the kettle and walk forward.
	# This deliberately does not call the discovery signal or set the save.
	var discovered := await _walk_into("meadow-kettle", kettle_line)
	_check(discovered, "Walking into the Moon Kettle records the discovery")
	_check(not game.island.secrets.has("meadow-kettle"), "The found Moon Kettle leaves the world")
	await _frames(8)
	_check(not is_instance_valid(kettle) or not kettle.is_visible_in_tree(), "The found Moon Kettle leaves the camera")
	_check(kettle_line.size() >= 2 and game.hud.caption_card.visible and game.hud.caption.text == str(kettle_line[1]), "The Moon Kettle found line is captioned")
	await _wait_for_caption_clear()

	# The same patch in the morning belongs to the teacup. The kettle must stay
	# gone, not merely hidden, so the counter cannot be collected twice.
	game.island.hour.apply_hour("dawn", false)
	await _frames(4)
	_check(teacup.visible, "The Sun Teacup appears at dawn")
	_check(not game.island.secrets.has("meadow-kettle"), "The Moon Kettle does not return in the morning")
	await _wait_for_caption_clear()
	await _frame_and_capture(teacup, "meadow-sun-teacup")
	var cup_found := await _walk_into("meadow-teacup", teacup_line)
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
	return true


## The Grove bell only rings at dawn and dusk, so the still and the walk-in use
## dusk; green noon proves the closed window in the same native run.
func _grove_bell() -> void:
	game._travel("grove")
	await _frames(12)
	_check(game.island.id == "grove", "The capture travels to Letterleaf Grove")
	var bell_spec := _secret("grove", "grove-between-bell")
	var bell_line: Array = bell_spec.get("found", [])
	var bell_hours := HourRules.window(bell_spec)
	var bell := game.island.secrets.get("grove-between-bell") as Node3D
	_check(bell_hours.size() == 2 and bell_hours.has("dawn") and bell_hours.has("dusk"), "The Between Bell is authored for dawn and dusk")
	_check(bell_line.size() >= 2 and game.catalog.clip(str(bell_line[0])) != null, "The Between Bell line has a shipped recording")
	_check(bell != null, "The Between Bell exists before it is found")
	if bell == null:
		return
	game.island.hour.apply_hour("green-noon", false)
	await _frames(3)
	_check(not bell.visible, "The Between Bell is hidden at green noon")
	game.island.hour.apply_hour("dusk", false)
	await _frames(3)
	_check(bell.visible, "The Between Bell rings at dusk")
	await _wait_for_caption_clear()
	await _frame_and_capture(bell, "grove-between-bell")
	var found := await _walk_into("grove-between-bell", bell_line)
	_check(found, "Walking into the Between Bell records the discovery")
	_check(not game.island.secrets.has("grove-between-bell"), "The found Between Bell leaves the world")
	await _frames(8)
	_check(not is_instance_valid(bell) or not bell.is_visible_in_tree(), "The found Between Bell leaves the camera")
	_check(bell_line.size() >= 2 and game.hud.caption_card.visible and game.hud.caption.text == str(bell_line[1]), "The Between Bell found line is captioned")
	await _capture("grove-between-bell-found")
	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.discoveries.has("grove-between-bell"), "A reload keeps the Between Bell discovery")


func _secret(zone: String, id: String) -> Dictionary:
	for candidate: Dictionary in game.catalog.zones[zone].secrets:
		if candidate.id == id:
			return candidate
	return {}


## Stand outside the 1.85 m radius, aim the player camera, and take a still.
func _frame_and_capture(treasure: Node3D, name: String) -> void:
	var at := treasure.global_position
	var approach := Vector3(at.x, game.island._ground_at(at.x, at.z + 3.1) + 0.08, at.z + 3.1)
	explorer.global_position = approach
	explorer.camera.make_current()
	_aim_at(at + Vector3(0, 0.22, 0))
	await _frames(3)
	await _capture(name)


## Walk forward until the save records the discovery; returns whether it did.
func _walk_into(id: String, line: Array) -> bool:
	_key(KEY_W, true)
	var found := false
	for i in 180:
		await physics_frame
		if game.progress.discoveries.has(id):
			found = true
			break
	_key(KEY_W, false)
	await _frames(3)
	if found and line.size() >= 2:
		_check(game.hud.caption.text == str(line[1]), "The %s line replaces the queued speech" % id)
	return found


func _wait_for_caption_clear() -> void:
	for i in 600:
		await process_frame
		if not game.hud.caption_card.visible:
			return
