# Branch-only still probe for iteration 151: shoots the real game in third
# person, with the real chase camera, at the five moments the brief asks for.
# It is evidence, not game code.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --audio-driver Dummy --script res://tools/qa/qa_third_person_still.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"


func _face(target: Vector3) -> void:
	var to := target - explorer.global_position
	explorer.rotation.y = atan2(-to.x, -to.z)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _frames(6)
	game.hud.set_quality("medium")
	root.size = Vector2i(1280, 720)
	var ex = game.explorer
	_check(ex.third_person, "the stills are shot in third person")
	_check(ex.body.visible, "the body is the real player body")

	# 01: the run, from the new offset.
	Input.action_press("forward")
	await _seconds(2.0)
	await _capture("01-run")
	_check(FileAccess.file_exists(out_dir.path_join("01-run.png")), "01-run.png is written")

	# 02: the jump, near the apex.
	# Staging only: a background window can drop injected key events, so the
	# still sets the same pending flag the key handler sets. Gameplay input is
	# proven by qa_third_person.gd.
	ex.pending_jump = true
	await _frames(3)
	await _seconds(0.22)
	await _capture("02-jump")
	_check(FileAccess.file_exists(out_dir.path_join("02-jump.png")), "02-jump.png is written")
	Input.action_release("forward")
	await _seconds(1.2)

	# 03: the glide, held.
	ex.jump_hold = true
	ex.pending_jump = true
	for i in 120:
		await physics_frame
		if ex.gliding:
			break
	print("GLIDE gliding=%s y=%.2f vy=%.2f floor=%s" % [str(ex.gliding), ex.global_position.y, ex.velocity.y, str(ex.is_on_floor())])
	await _capture("03-glide")
	_check(FileAccess.file_exists(out_dir.path_join("03-glide.png")), "03-glide.png is written")
	ex.jump_hold = false
	for i in 180:
		await physics_frame
		if ex.is_on_floor():
			break
	await _seconds(0.5)

	# 04: the grab at the Falls ledge.
	game._travel("falls")
	await _seconds(3.0)
	await _frames(20)
	var shelf = game.island.ledge
	_check(shelf != null, "the Falls carries its ledge shelf")
	if shelf == null:
		return
	# Staging for the still: point the real player straight at the seat and walk
	# with the ordinary forward action. The input-path turning is proven by
	# qa_third_person.gd; a background window can drop injected mouse motion.
	_face(Vector3(4.2, 0.0, 25.4))
	Input.action_press("forward")
	for i in 240:
		var flat: Vector3 = Vector3(4.2, 0.0, 25.4) - ex.global_position
		flat.y = 0.0
		if flat.length() <= 0.95:
			break
		await physics_frame
	Input.action_release("forward")
	await _frames(6)
	print("STILL seat at=%s left=%.2f" % [str(ex.global_position.round()), Vector2(ex.global_position.x - 4.2, ex.global_position.z - 25.4).length()])
	_face(shelf.global_position + Vector3.UP * 1.2)
	for i in 120:
		await physics_frame
		if ex.is_on_floor():
			break
	Input.action_press("forward")
	await _frames(5)
	ex.pending_jump = true
	for i in 120:
		await physics_frame
		if ex.grab_state == 1:
			break
	# Freeze the hang for the still: the pull-up is 0.42 s and a screenshot can
	# outlast it. Re-enable after the frame.
	ex.set_physics_process(false)
	ex.body_player.pause()
	await _capture("04-grab")
	ex.set_physics_process(true)
	ex.body_player.play()
	_check(FileAccess.file_exists(out_dir.path_join("04-grab.png")), "04-grab.png is written")
	Input.action_release("forward")
	for i in 150:
		await physics_frame
		if ex.grab_state == 0:
			break
	await _seconds(0.5)

	# 05: the tight spot. Face north and walk off the top's north edge to the
	# seat; the stone is then behind the child and the chase camera has to pull
	# in through it.
	print("TIGHT start at=%s grab=%d floor=%s" % [str(ex.global_position.round()), ex.grab_state, str(ex.is_on_floor())])
	_face(Vector3(4.2, 0.0, 34.0))
	Input.action_press("forward")
	await _seconds(0.26)
	Input.action_release("forward")
	print("TIGHT walk at=%s vel=%.2f" % [str(ex.global_position.round()), ex.velocity.length()])
	await _seconds(1.2)
	print("TIGHT fall at=%s floor=%s" % [str(ex.global_position.round()), str(ex.is_on_floor())])
	# The tight shot needs the child at the seat with the stone behind it.
	ex.global_position = Vector3(4.2, game.island._ground_at(4.2, 26.5) + 0.05, 26.5)
	ex.velocity = Vector3.ZERO
	_face(Vector3(4.2, 0.0, 34.0))
	await _seconds(1.0)
	await _capture("05-tight")
	_check(FileAccess.file_exists(out_dir.path_join("05-tight.png")), "05-tight.png is written")
	print("TIGHT blocked=%s dist=%.2f body=%s at=%s" % [
		str(ex.camera_blocked), ex.camera_distance, str(ex.body.visible), str(ex.global_position.round())])
	_check(ex.camera_blocked and ex.camera_distance < 2.8, "the tight still shows the camera pulled in (%.2f m)" % ex.camera_distance)
	_check(ex.body.visible, "the pulled-in camera still shows the body at this distance")
