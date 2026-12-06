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

	# Alpha 11.4 second character beat: Wick's bench is reached from the mill
	# landing with the ordinary E-ray. The sign, the page and the warm lamp are
	# one persisted world change; the page is not a treasure.
	var bench: WickBench = game.island.wick_bench
	_check(bench != null and bench.target is ZapTarget and bench.target.collision_layer == 2, "Wick's bench crank is a standard layer-2 zap target")
	var bench_line: Array = WickBench.LINE
	_check(bench_line.size() == 2 and game.catalog.clip(str(bench_line[0])) != null, "Wick's bench line has a shipped recording")
	_check(not game.progress.story_pages.has("wick-bench"), "Wick's bench page starts unearned")
	var bench_treasures := int(game.progress.treasure_totals().found)
	var bench_front: Vector3 = bench.global_position + bench.global_transform.basis.z * 2.0
	# Walk the ordinary route from the Falls arrival, not a teleport into place:
	# the bench must be reachable around the real mill collision.
	var spawn: Array = game.island.definition.get("spawn", [0.0, 0.0, 0.0])
	explorer.global_position = Vector3(float(spawn[0]), game.island._ground_at(float(spawn[0]), float(spawn[2])) + 0.08, float(spawn[2]))
	explorer.camera.make_current()
	var landing: Vector3 = landmark.global_position + Vector3(0.0, 0.0, 7.9)
	_check(await _walk_to(landing, 1.25, 20.0), "The player can walk from the Falls arrival to the mill landing")
	_check(await _walk_to(bench_front, 1.25, 20.0), "The player can walk from the mill landing to Wick's bench")
	_aim_at(bench.target.global_position)
	await _frames(3)
	explorer.aim.force_raycast_update()
	_check(explorer.aim.get_collider() == bench.target, "The bench crank is visible from its ordinary approach")
	await _zap_at(bench.target.global_position)
	_check(bench.earned and bench.sign.text == "WORKS*" and bench.page.visible and bench.lamp.light_energy > 0.0, "The bench flips to WORKS*, shows its page and lights its lamp")
	var bench_clip := game.catalog.clip(str(bench_line[0])) as AudioStream
	_check(bench_clip != null and game.voice.stream == bench_clip and game.voice.playing and game.hud.caption_card.visible and game.hud.caption.text == str(bench_line[1]), "Wick's bench line plays on the voice channel with its exact caption")
	_check(game.progress.story_pages.has("wick-bench"), "The bench earns its Codex Story page")
	_check(int(game.progress.treasure_totals().found) == bench_treasures, "The bench page does not pay a treasure")
	await _quiet_hud()
	# Step back toward the mill so the bench is on the left and Wick, who stands
	# beside it, is on the right in the same still as the machine he is proud of.
	var bench_frame_at: Vector3 = bench.global_position + Vector3(0, 0, -4.2)
	var bench_frame_center: Vector3 = (bench.global_position + game.island.inventor.global_position) * 0.5 + Vector3(0, 1.10, 0)
	explorer.global_position = Vector3(bench_frame_at.x, game.island._ground_at(bench_frame_at.x, bench_frame_at.z) + 0.08, bench_frame_at.z)
	explorer.camera.make_current()
	_aim_at(bench_frame_center)
	await _frames(4)
	var bench_hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _capture("falls-wick-bench")
	game.hud.visible = bench_hud_was
	game.hud.queue_redraw()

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
	var ledger_total: int = int(game.progress.treasure_totals().total)
	_check(ledger_label != null and ledger_label.text.contains("Treasures"), "The Codex shows the updated treasure total")
	_check(ledger_label != null and ledger_label.text.ends_with("/ %d" % ledger_total), "The Codex counts every authored secret (%d)" % ledger_total)
	game.hud._close_codex()
	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.discoveries.has("falls-lastdrop"), "A reload keeps the Last Drop discovery")
	_check(reload.story_pages.has("wick-bench"), "A reload keeps Wick's bench page")
	var rebuilt_bench := game.island.wick_bench as WickBench
	_check(rebuilt_bench != null and rebuilt_bench.earned and rebuilt_bench.sign.text == "WORKS*" and rebuilt_bench.page.visible and rebuilt_bench.lamp.light_energy > 0.0, "A rebuilt Falls keeps the bench working, signed, paged and lit")

	# Fresh boot is a separate load path from the in-session rebuild: the page
	# and the physical machine must come back from disk, not only from memory.
	await _shutdown()
	await _boot()
	await _skip_cinematic()
	game._travel("falls")
	await _frames(12)
	var boot_bench := game.island.wick_bench as WickBench
	_check(boot_bench != null and boot_bench.earned and boot_bench.sign.text == "WORKS*" and boot_bench.page.visible and boot_bench.lamp.light_energy > 0.0, "A fresh boot keeps Wick's bench working, signed, paged and lit")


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
