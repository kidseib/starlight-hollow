# Native evidence for Alpha 11.3's Faces and Places slice: the authored Grove
# Storybook and the night-only Moonribbon tucked into its pages. The stills use
# the player's own camera; the find is collected by aiming and walking, and the
# Codex is opened to prove the ledger moved. A reload must keep the find.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	# qa_base._run() has already booted the isolated game and will shut it down.
	await _skip_cinematic()
	game._travel("grove")
	await _frames(12)
	_check(game.island.id == "grove", "The capture travels to Letterleaf Grove")
	var landmark: Node3D = game.island.landmark
	var book := landmark.find_child("GroveStorybook", true, false) as Node3D
	_check(book != null, "The Grove landmark is the authored storybook model")
	_check(book != null and book.find_child("PageLeft", true, false) != null, "The storybook has loose leaves for the flutter")
	var ribbon_spec := _secret("grove", "grove-moonribbon")
	var ribbon_line: Array = ribbon_spec.get("found", [])
	var ribbon_hours := HourRules.window(ribbon_spec)
	_check(ribbon_hours.size() == 1 and ribbon_hours.has("night"), "The Moonribbon is authored for night")
	_check(ribbon_line.size() >= 2 and game.catalog.clip(str(ribbon_line[0])) != null, "The Moonribbon line has a shipped recording")
	var ribbon := game.island.secrets.get("grove-moonribbon") as Node3D
	_check(ribbon != null, "The Moonribbon exists before it is found")

	game.island.hour.apply_hour("night", false)
	await _frames(6)
	_check(ribbon != null and ribbon.visible, "The Moonribbon appears at night")
	# The lesson hint fires after a long idle and would sit across the plinth in
	# every still. Clear it and reset the idle clock before framing the book.
	game.island.honey_idle = 0.0
	await _wait_for_caption_clear()
	# Stand in front of the open pages, not at a generic +Z offset: the book is
	# yawed -0.55 and a side-on still would hide the new geometry.
	var facing: Vector3 = landmark.global_transform.basis.z.normalized()
	var right: Vector3 = landmark.global_transform.basis.x.normalized()
	var at: Vector3 = landmark.global_position + facing * 5.6 + right * 3.4
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim_at(landmark.global_position + Vector3(0, 2.30, 0))
	await _frames(4)
	# Keep the lesson prompt out of the art still; restore it immediately.
	var caption_was: bool = game.hud.caption_card.visible
	game.hud.caption_card.visible = false
	await _frames(1)
	await _capture("grove-storybook-night")
	game.hud.caption_card.visible = caption_was
	if ribbon == null:
		return

	await _frame_and_capture(ribbon, "grove-moonribbon", 4.4)
	var treasures_before := int(game.progress.treasure_totals().found)
	var found: bool = await _walk_into("grove-moonribbon", ribbon_line)
	_check(found, "Walking into the Moonribbon records the discovery")
	_check(not game.island.secrets.has("grove-moonribbon"), "The found Moonribbon leaves the world")
	await _frames(8)
	_check(not is_instance_valid(ribbon) or not ribbon.is_visible_in_tree(), "The found Moonribbon leaves the camera")
	_check(ribbon_line.size() >= 2 and game.hud.caption_card.visible and game.hud.caption.text == str(ribbon_line[1]), "The Moonribbon found line is captioned")
	await _capture("grove-moonribbon-found")
	_check(int(game.progress.treasure_totals().found) == treasures_before + 1, "The Moonribbon increments the treasure ledger")
	game.hud.toggle_codex()
	game.hud.codex_page = 1
	game.hud._render_codex()
	await _frames(3)
	await _capture("grove-moonribbon-ledger")
	var ledger_label := game.hud.codex_content.get_child(0) as Label
	_check(ledger_label != null and ledger_label.text.contains("Treasures"), "The Codex shows the updated treasure total")
	game.hud._close_codex()
	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.discoveries.has("grove-moonribbon"), "A reload keeps the Moonribbon discovery")
	await _wait_for_caption_clear()


func _secret(zone: String, id: String) -> Dictionary:
	for candidate: Dictionary in game.catalog.zones[zone].secrets:
		if candidate.id == id:
			return candidate
	return {}
