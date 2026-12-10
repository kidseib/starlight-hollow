extends "res://tools/qa/qa_base.gd"

## The child carries the Starbolt in third person, and does not in first person.
## Captures idle, run, jump, land, glide and grab, plus a close still of the grip.
##
## Run: qa.ps1 -Scenario tools/qa/qa_held_tool.gd

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	var ex = game.explorer
	for i in 120:
		if ex.is_on_floor():
			break
		await physics_frame
	await _frames(8)
	_check(ex.third_person, "third person is the default view")
	_check(ex.held_blaster != null, "the child carries a held Starbolt")
	_check(ex.held_blaster_bone != null and ex.held_blaster_bone.bone_name == "hand.R", "the prop rides the right hand bone")
	_check(ex.held_blaster.visible, "the held Starbolt shows in third person")
	_check(not ex.blaster.visible, "the first-person view model stays hidden in third person")
	var hand := _hand_point(ex)
	var prop: Vector3 = ex.held_blaster.global_position
	_check(prop.distance_to(hand) < 0.40, "the prop sits in the hand (%.2f m)" % prop.distance_to(hand))
	_note("HELD idle clip=%s prop=%s hand=%s" % [ex.current_clip, str(prop), str(hand)])
	await _capture("held-idle")

	# Run: the prop must stay in the hand and clear of the cape and thigh.
	Input.action_press("forward")
	await _frames(26)
	_check(ex.current_clip == "run", "the run clip plays (%s)" % ex.current_clip)
	_check(ex.held_blaster.visible, "the prop stays on the child through the run")
	await _capture("held-run")
	Input.action_release("forward")
	await _frames(12)

	# Jump, then hold for the glide.
	_key(KEY_SPACE, true)
	await _frames(6)
	_key(KEY_SPACE, false)
	for i in 20:
		if ex.current_clip == "jump_up":
			break
		await _frames(1)
	_check(ex.current_clip == "jump_up", "the jump clip plays (%s)" % ex.current_clip)
	await _capture("held-jump")
	_key(KEY_SPACE, true)
	for i in 90:
		if ex.gliding:
			break
		await _frames(1)
	_check(ex.gliding, "the glide starts while the jump is held")
	_check(ex.current_clip == "glide", "the glide clip plays (%s)" % ex.current_clip)
	await _capture("held-glide")
	_key(KEY_SPACE, false)
	for i in 240:
		if ex.is_on_floor():
			break
		await _frames(1)
	await _frames(3)
	_check(ex.current_clip == "land", "the land clip plays (%s)" % ex.current_clip)
	await _capture("held-land")
	await _frames(30)

	# The grab pose is set directly: a real ledge grab needs a ledge, and this
	# still only has to show that the prop follows the hand in that clip.
	ex.grab_state = 1
	await _frames(4)
	_check(ex.current_clip == "grab", "the grab clip plays (%s)" % ex.current_clip)
	await _capture("held-grab")
	ex.grab_state = 0
	await _frames(4)

	# A close still of the grip, from a camera beside the hand.
	var close := Camera3D.new()
	game.add_child(close)
	close.fov = 42.0
	close.global_position = hand + ex.global_transform.basis * Vector3(0.62, 0.30, -0.62)
	close.look_at(prop, Vector3.UP)
	close.current = true
	await _frames(6)
	await _capture("held-grip")
	close.queue_free()
	ex.camera.current = true
	await _frames(4)

	# First person: the body and the held prop go, the view model comes back.
	ex.toggle_view()
	await _frames(6)
	_check(not ex.third_person, "the toggle reaches first person")
	_check(not ex.body.visible, "the body hides in first person")
	_check(not ex.held_blaster.visible, "the held prop hides in first person")
	_check(ex.blaster.visible, "the first-person view model shows in first person")
	await _capture("held-first-person")
	ex.toggle_view()
	await _frames(6)
	_check(ex.held_blaster.visible, "the held prop returns with third person")

	# The Leafwhisk is the second tool: the same bone, the same seat, one prop at
	# a time. The switch is the game's own flag, so this is the real swap.
	_check(ex.held_whisk != null, "the child carries a held Leafwhisk too")
	ex.using_whisk = true
	ex._apply_view()
	await _frames(6)
	_check(ex.held_whisk.visible, "the held Leafwhisk shows when the whisk is out")
	_check(not ex.held_blaster.visible, "the held Starbolt hides when the whisk is out")
	_check(not ex.whisk.visible, "the first-person whisk stays hidden in third person")
	await _capture("whisk-chase")
	ex.using_whisk = false
	ex._apply_view()
	await _frames(6)
	_check(ex.held_blaster.visible and not ex.held_whisk.visible, "the swap back leaves one tool in hand")


func _hand_point(ex) -> Vector3:
	var bone: int = ex.body_skeleton.find_bone("hand.R")
	if bone < 0:
		return Vector3.ZERO
	return ex.body_skeleton.global_transform * ex.body_skeleton.get_bone_global_pose(bone).origin
