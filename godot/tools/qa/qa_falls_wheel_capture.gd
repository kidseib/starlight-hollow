# Native evidence for Alpha 11.3's second Faces and Places slice: the authored
# Falls mill wheel behind the counting-wheel stand and the dusk/night Last Drop
# at its foot. The wheel is framed in daylight and at night, the rotor is proved
# to turn only after the repair, and the find is collected by walking the
# ordinary proximity path. The Codex proves the ledger moved; a real island
# rebuild must keep the find absent and the ledger at one.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	# qa_base._run() has already booted the isolated game and will shut it down.
	await _skip_cinematic()
	game._travel("falls")
	await _frames(12)
	_check(game.island.id == "falls", "The capture travels to Tallybrook Falls")
	var landmark: Node3D = game.island.landmark
	var wheel := landmark.find_child("FallsWheel", true, false) as Node3D
	var rotor := landmark.find_child("WheelRotor", true, false) as Node3D
	var wheel_meshes := wheel.find_children("*", "MeshInstance3D", true, false).size() if wheel else 0
	_check(wheel != null and rotor != null, "The Falls landmark is the authored mill wheel")
	_check(wheel_meshes == 11, "The authored wheel is merged to 11 meshes (got %d)" % wheel_meshes)
	var wheel_bodies := landmark.find_children("*", "StaticBody3D", true, false)
	_check(wheel_bodies.size() >= 6, "The wheel has plinth, pier, gantry and disc collision")
	var main_post := false
	var rear_post := false
	for body in wheel_bodies:
		var body3d := body as StaticBody3D
		if body3d == null:
			continue
		var collider := body3d.get_child(0) as CollisionShape3D
		if collider == null:
			continue
		var local_z: float = collider.position.z
		main_post = main_post or absf(local_z + 1.48) < 0.05
		rear_post = rear_post or absf(local_z - 0.64) < 0.05
	_check(main_post and rear_post, "The wheel collides with both authored post rows")

	var wheel_spec := _secret("falls", "falls-lastdrop")
	var drop_line: Array = wheel_spec.get("found", [])
	var drop_hours := HourRules.window(wheel_spec)
	_check(drop_hours.size() == 2 and drop_hours.has("dusk") and drop_hours.has("night"), "The Last Drop is authored for dusk and night")
	_check(drop_line.size() >= 2 and game.catalog.clip(str(drop_line[0])) != null, "The Last Drop line has a shipped recording")
	var drop := game.island.secrets.get("falls-lastdrop") as Node3D
	_check(drop != null, "The Last Drop exists before it is found")

	# The mill is still while broken, then the child repairs the counting wheel
	# through the ordinary interaction ray. The axle check catches a rotor whose
	# parent origin is not the wheel centre.
	if rotor != null and is_instance_valid(game.island.quest):
		explorer.reduced_motion = false
		var axle := rotor.global_position
		var angle_before := rotor.rotation.z
		await _frames(10)
		_check(is_equal_approx(rotor.rotation.z, angle_before), "The broken mill wheel stays still")
		_check(not game.island.quest.complete, "The counting wheel starts unrepaired")
		_check(not game.island.landmark_water.visible, "The mill flume starts dry")
		await _frame_wheel(landmark, "falls-wheel-broken")
		var quest: IslandQuest = game.island.quest
		var wheel_view: Vector3 = quest.target_node.global_position + Vector3(0, 0.4, 5.4)
		for item: Dictionary in quest.definition.items:
			if quest.placed.has(item.id):
				continue
			var piece: Node3D = quest.item_nodes.get(item.id) as Node3D
			if piece == null:
				continue
			explorer.global_position = piece.global_position + Vector3(0, 0.25, 4.0)
			await _zap_at(piece.global_position + Vector3(0, 0.9, 0))
			_check(quest.carrying == item.id, "The interaction ray collects paddle %s" % item.label)
			explorer.global_position = wheel_view
			await _zap_at(quest.target_zap.global_position)
			_check(quest.placed.has(item.id), "The counting wheel accepts paddle %s" % item.label)
		_check(quest.complete, "The counting wheel is repaired through normal interaction")
		_check(game.island.landmark_water.visible, "The repaired mill fills its flume")
		await _frames(12)
		_check(not is_equal_approx(rotor.rotation.z, angle_before), "The repaired mill wheel turns")
		_check(rotor.global_position.distance_to(axle) < 0.001, "The wheel turns about its axle")
		explorer.reduced_motion = true
		await _frames(2)
		var still := rotor.rotation.z
		await _frames(16)
		_check(is_equal_approx(rotor.rotation.z, still), "Reduced motion stills the mill wheel")
		explorer.reduced_motion = false
		await _frames(2)
		await _frame_wheel(landmark, "falls-wheel-turning")

	game.island.hour.apply_hour("green-noon", false)
	await _frames(6)
	_check(drop != null and not drop.visible, "The Last Drop is hidden at green noon")
	await _frame_wheel(landmark, "falls-wheel-day")
	game.island.hour.apply_hour("night", false)
	await _frames(6)
	_check(drop != null and drop.visible, "The Last Drop appears at night")
	await _frame_wheel(landmark, "falls-wheel-night")
	if drop == null:
		return

	game.island.hour.apply_hour("dusk", false)
	await _frames(4)
	await _frame_drop(drop)
	var treasures_before := int(game.progress.treasure_totals().found)
	var found: bool = await _walk_into("falls-lastdrop", drop_line)
	_check(found, "Walking into the Last Drop records the discovery")
	await _frames(2)
	var drop_clip := game.catalog.clip(str(drop_line[0])) as AudioStream
	_check(drop_clip != null and game.voice.stream == drop_clip and game.voice.playing, "The Last Drop line is playing on the voice channel")
	_check(not game.island.secrets.has("falls-lastdrop"), "The found Last Drop leaves the world")
	await _frames(8)
	_check(not is_instance_valid(drop) or not drop.is_visible_in_tree(), "The found Last Drop leaves the camera")
	_check(drop_line.size() >= 2 and game.hud.caption_card.visible and game.hud.caption.text == str(drop_line[1]), "The Last Drop found line is captioned")
	await _capture("falls-lastdrop-found")
	_check(int(game.progress.treasure_totals().found) == treasures_before + 1, "The Last Drop increments the treasure ledger")
	await _wait_for_caption_clear()
	# A real rebuild, not only a save parse: leave and return, then prove the
	# drop does not respawn and the ledger cannot pay twice.
	game._travel("meadow")
	await _frames(8)
	game._travel("falls")
	await _frames(12)
	_check(game.island.id == "falls", "The rebuilt world returns to the Falls")
	_check(not game.island.secrets.has("falls-lastdrop"), "A rebuilt Falls does not respawn the Last Drop")
	var respawn := game.island.secrets.get("falls-lastdrop") as Node3D
	_check(respawn == null or not respawn.is_visible_in_tree(), "The found Last Drop stays gone after the rebuild")
	_check(int(game.progress.treasure_totals().found) == treasures_before + 1, "The rebuilt Falls does not pay the treasure twice")
	game.hud.toggle_codex()
	game.hud.codex_page = 1
	game.hud._render_codex()
	await _frames(3)
	await _capture("falls-lastdrop-ledger")
	var ledger_label := game.hud.codex_content.get_child(0) as Label
	_check(ledger_label != null and ledger_label.text.contains("Treasures"), "The Codex shows the updated treasure total")
	_check(ledger_label != null and ledger_label.text.ends_with("/ 20"), "The Codex counts all twenty authored secrets")
	game.hud._close_codex()
	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.discoveries.has("falls-lastdrop"), "A reload keeps the Last Drop discovery")


func _frame_wheel(landmark: Node3D, name: String) -> void:
	# Stand on the landing path itself: the counting-wheel stand is four metres
	# in front of the mill, so a side view from the boiler put a character and a
	# pipe through the wheel. Down the path, the stand is a deliberate foreground
	# and both rims stay readable.
	game.island.honey_idle = 0.0
	await _wait_for_caption_clear()
	var at: Vector3 = landmark.global_position + Vector3(0, 0, 7.9)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim_at(landmark.global_position + Vector3(0, 2.15, 0))
	await _frames(4)
	await _quiet_hud()
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _capture(name)
	game.hud.visible = hud_was
	game.hud.queue_redraw()


func _frame_drop(drop: Node3D) -> void:
	# The drop stands just south of the mill's front plane. Looking north puts
	# the teardrop against the wheel; Wick and the boiler are north of the wheel
	# and the counting stand is off to the left, so neither blocks the shot.
	game.island.honey_idle = 0.0
	await _wait_for_caption_clear()
	var at := drop.global_position
	var x := at.x
	var z := at.z - 3.2
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.08, z)
	explorer.camera.make_current()
	_aim_at(at + Vector3(0, 0.16, 0))
	await _frames(4)
	await _quiet_hud()
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _capture("falls-lastdrop")
	game.hud.visible = hud_was
	game.hud.queue_redraw()


func _quiet_hud() -> void:
	# HUD _process re-shows the caption while caption_time is running. Clearing
	# the clock (not just hiding the panel) keeps the hour line out of the art.
	game.voice.stop()
	game.line_queue.clear()
	game.hud.caption_time = 0.0
	game.hud.caption_card.visible = false
	game.hud.prompt_text = ""
	game.hud.queue_redraw()
	await _frames(2)


func _secret(zone: String, id: String) -> Dictionary:
	for candidate: Dictionary in game.catalog.zones[zone].secrets:
		if candidate.id == id:
			return candidate
	return {}
