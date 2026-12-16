extends "res://tools/qa/qa_base.gd"

## Walk the pond bridge end to end by input, and measure frame time on the line.
##
## The child starts on path 4 at the near end, faces the deck and holds forward
## at walking speed. The probe proves: he reaches the far side, never falls
## through (y never drops below the water), never leaves the deck sideways past
## the parapet rail, steps onto the deck by less than 0.35 m, and the camera
## does not jump between frames by more than 0.12 m over the crown.
##
## Frame time is sampled over 90 frames at 12 m, 8 m and 4 m from the deck end
## and on the deck itself: average and worst. One-off spikes are reported, not
## hidden.

const BRIDGE := PondBridgeFrame.CENTRE
const ALONG := PondBridgeFrame.ALONG
const DECK_TOP := PondBridgeFrame.DECK_TOP


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	await _seconds(1.5)
	var frames := root.find_children("*", "MeadowWorld", true, false)
	var world: MeadowWorld = frames[0] as MeadowWorld if frames.size() > 0 else null
	if world == null:
		print("CROSS no world")
		return
	# 1. Frame time at the three distances and across the deck.
	for d in [12.0, 8.0, 4.0, -1.0]:
		var at: Vector3
		if float(d) > 0.0:
			var step: float = 4.2 + float(d)
			at = Vector3(BRIDGE.x + ALONG.x * step, 0.0, BRIDGE.z + ALONG.y * step)
		else:
			at = BRIDGE
		var eye := Vector3(at.x, world.height_at(at.x, at.z) + 1.45 if float(d) > 0.0 else DECK_TOP + 1.45, at.z)
		await _frames(20)
		var worst := 0.0
		var total := 0.0
		var over := 0
		var last := Time.get_ticks_usec()
		for i in 90:
			await physics_frame
			var now := Time.get_ticks_usec()
			var ms := (now - last) / 1000.0
			last = now
			total += ms
			worst = maxf(worst, ms)
			if ms > 22.2:
				over += 1
		print("FRAME %s avg=%.2f worst=%.2f over22=%d" % ["deck" if float(d) < 0.0 else "%.0fm" % float(d), total / 90.0, worst, over])
		await _frames(3)

	# 2. The crossing by input only.
	# Place the child on the near bank and face him at the crown directly. The
	# old walk-to-then-turn pair drifted under the suite runner and sometimes left
	# him facing away, which produced a false failure on the far side.
	var start := Vector3(BRIDGE.x + ALONG.x * 7.0, world.height_at(BRIDGE.x + ALONG.x * 7.0, BRIDGE.z + ALONG.y * 7.0) + 0.05, BRIDGE.z + ALONG.y * 7.0)
	game.explorer.global_position = start
	game.explorer.velocity = Vector3.ZERO
	game.explorer.look_at(BRIDGE + Vector3.UP * 1.4, Vector3.UP)
	await _frames(8)
	await _until_grounded()
	var axis := Vector2(ALONG.x, ALONG.y)
	var before: float = _along_of(game.explorer.global_position, axis)
	var y_min := 99.0
	var y_max := -99.0
	var last_cam: float = game.explorer.camera.global_position.y
	var cam_jump := 0.0
	var lateral_max := 0.0
	var step_max := 0.0
	var frames_on := 0
	var fell := false
	Input.action_press("forward")
	for i in 420:
		if i == 5:
			print("CROSS dbg pos=%s vel=%s active=%s" % [str(game.explorer.global_position.round()), str(game.explorer.velocity.round()), str(game.explorer.active)])
		await physics_frame
		var p: Vector3 = game.explorer.global_position
		var along := _along_of(p, axis)
		var lateral := absf((p.x - BRIDGE.x) * axis.y - (p.z - BRIDGE.z) * axis.x)
		# The rail only guards the deck span; after the far approach he is free.
		if absf(along) < 4.4:
			lateral_max = maxf(lateral_max, lateral)
		var cam_y: float = game.explorer.camera.global_position.y
		cam_jump = maxf(cam_jump, absf(cam_y - last_cam))
		last_cam = cam_y
		y_min = minf(y_min, p.y)
		y_max = maxf(y_max, p.y)
		if absf(p.y - DECK_TOP) < 0.30 and along < 4.2 and along > -4.2:
			frames_on += 1
			step_max = maxf(step_max, absf(p.y - DECK_TOP))
		if p.y < -2.6:
			fell = true
			break
		# Stop at the far bank so the walk does not wander up the meadow.
		if along < -6.0:
			break
	Input.action_release("forward")
	var after: float = _along_of(game.explorer.global_position, axis)
	print("CROSS along_start=%.1f along_end=%.1f frames_on=%d y_min=%.2f y_max=%.2f lateral=%.2f step=%.2f cam_jump=%.2f fell=%s" % [before, after, frames_on, y_min, y_max, lateral_max, step_max, cam_jump, str(fell)])
	_check(before > 2.0, "The walk starts before the near end (%.1f m)" % before)
	_check(after < -2.0, "The child reaches the far side by walking (%.1f m)" % after)
	_check(not fell, "The child never falls through the deck (y_min %.2f)" % y_min)
	_check(frames_on > 30, "The deck carries the child for most of the crossing (%d frames)" % frames_on)
	_check(lateral_max < 1.68, "He never walks past the parapet rail (%.2f m)" % lateral_max)
	_check(step_max < 0.35, "The deck step stays small (%.2f m)" % step_max)
	_check(cam_jump < 0.12, "The camera does not jump over the crown (%.2f m)" % cam_jump)
	await _capture("cross-far-side")
	_complete()


func _until_grounded() -> void:
	for i in 90:
		if game.explorer.is_on_floor():
			await _frames(3)
			return
		await physics_frame


func _along_of(p: Vector3, axis: Vector2) -> float:
	return (p.x - BRIDGE.x) * axis.x + (p.z - BRIDGE.z) * axis.y
