extends "res://tools/qa/qa_base.gd"

## Stills of the hold: idle, running, jumping and gliding, each from behind on the
## real chase camera and from a 3/4 side camera, plus one close shot of the hand
## and the tool. The tool is the Starbolt; the whisk has its own close shot.
##
## Run: qa.ps1 -Scenario tools/qa/qa_hold_stills.gd

func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	for i in 120:
		if game.explorer.is_on_floor():
			break
		await physics_frame
	await _frames(16)
	var ex = game.explorer
	_check(ex.third_person, "third person is the default view")
	_check(ex.held_blaster.visible, "the Starbolt is in the hand")

	var side := Camera3D.new()
	ex.body.add_child(side)
	side.fov = 40.0
	side.position = Vector3(2.2, 1.25, 1.7)
	side.look_at(ex.body.global_transform * Vector3(0.0, 0.95, 0.0), Vector3.UP)

	# Idle.
	await _capture("idle-behind")
	_side_on(side, ex)
	await _capture("idle-three-quarter")

	# Run.
	Input.action_press("forward")
	await _frames(26)
	_check(ex.current_clip == "run" and ex.current_playing == "run", "the run clip plays in third person (%s)" % ex.current_playing)
	_camera_off(side, ex)
	await _capture("run-behind")
	_side_on(side, ex)
	await _capture("run-three-quarter")
	Input.action_release("forward")
	await _frames(10)

	# Jump.
	_key(KEY_SPACE, true)
	await _frames(6)
	_key(KEY_SPACE, false)
	for i in 24:
		if ex.current_clip == "jump_up":
			break
		await _frames(1)
	_check(ex.current_playing == "jump_up", "the jump clip plays in third person (%s)" % ex.current_playing)
	_camera_off(side, ex)
	await _capture("jump-behind")
	_side_on(side, ex)
	await _capture("jump-three-quarter")

	# Glide.
	_key(KEY_SPACE, true)
	for i in 90:
		if ex.gliding:
			break
		await _frames(1)
	_check(ex.current_playing == "glide", "the glide clip plays in third person (%s)" % ex.current_playing)
	_camera_off(side, ex)
	await _capture("glide-behind")
	_side_on(side, ex)
	await _capture("glide-three-quarter")
	_key(KEY_SPACE, false)
	for i in 300:
		if ex.is_on_floor():
			break
		await _frames(1)
	await _frames(10)

	# The grip, by eye: a camera just past the hand, looking at the tool.
	var hand_world := _hand_point(ex)
	var close := Camera3D.new()
	game.add_child(close)
	close.fov = 36.0
	close.global_position = hand_world + ex.body.global_transform.basis * Vector3(0.55, 0.22, 0.42)
	close.look_at(ex.held_blaster.global_transform * Vector3(0.0, -0.05, -0.25), Vector3.UP)
	close.current = true
	await _frames(6)
	await _capture("grip-close-blaster")
	ex.using_whisk = true
	ex._apply_view()
	await _frames(6)
	await _capture("grip-close-whisk")
	ex.using_whisk = false
	ex._apply_view()
	close.queue_free()
	ex.camera.current = true
	await _frames(4)
	_check(true, "stills captured")
	_complete()


func _side_on(side: Camera3D, _ex) -> void:
	side.current = true


func _camera_off(_side: Camera3D, ex) -> void:
	ex.camera.current = true


func _hand_point(ex) -> Vector3:
	var bone: int = ex.body_skeleton.find_bone("hand.R")
	return ex.body_skeleton.global_transform * ex.body_skeleton.get_bone_global_pose(bone).origin
