extends "res://tools/qa/qa_base.gd"

## The leaf pad (162), measured with the real body in the real Falls.
##
## What it proves: a landing on a pad throws the child far above a jump's 2.88 m
## apex, the flight has a top and a length, she lands again safely on the ground,
## the camera dips and comes back without a snap, and each shelf pad puts her down
## ON the 3.19 m top with no input at all -- the shortcut, where the trail still
## makes her pull up by hand. It runs in third person and in first person, and
## one flight is flown with the jump button held, because a child who has learned
## to glide will hold it.
##
## The pad needs no new button: a child lands on it. The probe drives the body
## with the ordinary forward action, which is what a child steers with.


func _scenario() -> void:
	OS.set_environment("STARLIGHT_QA_BOUNCE_LOG", "1")
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var island = game.island
	var ex = game.explorer
	_check(island.bounce_pads.size() == 3, "the Falls carries three leaf pads (%d)" % island.bounce_pads.size())
	if island.bounce_pads.is_empty():
		return
	for pad in island.bounce_pads:
		print("BOUNCE_PAD placed id=%s at=%s ground=%.2f speed=%.2f" % [pad.id, str(pad.position), pad.ground, pad.LAUNCH_SPEED])
		_check(pad.LAUNCH_SPEED > 7.4, "%s launches faster than a jump (%.1f > 7.4 m/s)" % [pad.id, pad.LAUNCH_SPEED])
	var shelf = island.ledge
	_check(shelf != null, "the stone shelf the pads reach is already in the world")
	await _measure_pad(island.bounce_pads[2], "third")
	await _shortcut(island.bounce_pads[0], shelf)
	await _shortcut(island.bounce_pads[1], shelf)
	await _shortcut(island.bounce_pads[0], shelf, true)
	ex.third_person = false
	ex._apply_view()
	await _frames(4)
	await _measure_pad(island.bounce_pads[2], "first")
	ex.third_person = true
	ex._apply_view()
	await _frames(2)
	_complete()


## Stand her on a pad, wait for the launch, then fly the whole arc and read it.
func _measure_pad(pad: Node3D, view: String) -> void:
	var ex = game.explorer
	await _settle()
	ex.velocity = Vector3.ZERO
	ex.global_position = Vector3(pad.position.x, pad.ground + 0.10, pad.position.z)
	var before_launches: int = int(pad.launches)
	var rumbles: int = ex.rumble_events
	var launches := 0
	for i in 40:
		await physics_frame
		if int(pad.launches) > before_launches:
			launches = int(pad.launches) - before_launches
			break
	_check(launches == 1, "%s: the pad answers one landing with one launch (%d)" % [view, launches])
	if launches == 0:
		return
	var start_y: float = ex.pad_launch_y
	var peak := start_y
	var frames := 0
	var apex_frame := 0
	var dip := 0.0
	var settled := false
	for i in 300:
		await physics_frame
		frames += 1
		if ex.global_position.y > peak:
			peak = ex.global_position.y
			apex_frame = frames
		dip = minf(dip, ex.pad_bob)
		if frames > 4 and ex.is_on_floor():
			settled = true
			break
	var rise := peak - start_y
	var flight := float(frames) / 60.0
	var apex_s := float(apex_frame) / 60.0
	var landed_y: float = ex.global_position.y
	var extra_launches: int = int(pad.launches) - before_launches
	print("BOUNCE_PAD %s id=%s start_y=%.2f peak=%.2f rise=%.2f flight_s=%.2f apex_s=%.2f landed_y=%.2f floor=%s bob_min=%.3f rumbles=%d" % [
		view, pad.id, start_y, peak, rise, flight, apex_s, landed_y, str(ex.is_on_floor()),
		dip, ex.rumble_events - rumbles,
	])
	_check(rise >= 3.4, "%s: the pad sends her at least 3.4 m up, a jump is 2.88 m (%.2f m)" % [view, rise])
	_check(rise <= 7.0, "%s: the launch stays inside the fall rescue (%.2f m)" % [view, rise])
	_check(flight >= 0.7 and flight <= 2.2, "%s: the flight lasts 0.7-2.2 s (%.2f s)" % [view, flight])
	_check(settled and ex.is_on_floor(), "%s: she lands again on the floor" % view)
	_check(absf(landed_y - pad.ground) < 1.2, "%s: she lands on the pad's own ground (%.2f vs %.2f)" % [view, landed_y, pad.ground])
	_check(absf(ex.last_bounce_height - rise) < 0.25, "%s: the body records the flight it flew (%.2f vs %.2f)" % [view, ex.last_bounce_height, rise])
	_check(dip <= -0.10 and dip >= -0.30, "%s: the camera dips without a snap (%.3f m)" % [view, dip])
	await _seconds(0.9)
	_check(ex.pad_bob > -0.03, "%s: the camera comes back up and settles (%.3f m)" % [view, ex.pad_bob])
	_check(ex.rumble_events - rumbles >= 1, "%s: the pad kicks the pad motor (%d)" % [view, ex.rumble_events - rumbles])
	_check(extra_launches == 1, "%s: one flight fires one launch, never two (%d)" % [view, extra_launches])


## Run onto the pad from 2.4 m out, then let go of every control: since 165 the
## pad's own arc must put her down on the 3.19 m top. Nothing steers her after
## the launch, so what lands is the throw itself. The pull-up verb is held off,
## so a landing on the top can only be the pad's doing.
func _shortcut(pad: Node3D, shelf: Node3D, hold_jump := false) -> void:
	var ex = game.explorer
	var ground: float = pad.ground
	var top := float(shelf.top)
	var centre := Vector3(shelf.position.x, top, shelf.position.z)
	var pad_spot := Vector3(pad.position.x, ground, pad.position.z)
	var aim := Vector3(centre.x, ground, centre.z)
	var run: Vector3 = (aim - pad_spot).normalized()
	await _settle()
	ex.ledge_catch = false
	ex.global_position = pad_spot - run * 2.4 + Vector3(0, 0.10, 0)
	ex.velocity = Vector3.ZERO
	await _frames(4)
	var before: int = int(pad.launches)
	await _walk_to(aim, 0.5, 9.0, func() -> bool: return int(pad.launches) > before)
	# Hands off from here: the probe touches no control until she is down.
	Input.action_release("forward")
	Input.action_release("back")
	Input.action_release("left")
	Input.action_release("right")
	Input.action_release("jump")
	if hold_jump:
		# The child who has learned to glide holds the button through the flight.
		Input.action_press("jump")
	var launched := false
	var peak := 0.0
	var descent := 0.0
	var since := 0
	var launch_at := Vector3.ZERO
	var landed_at := Vector3.ZERO
	var landed_y := 0.0
	for i in 420:
		await physics_frame
		peak = maxf(peak, ex.global_position.y)
		if int(pad.launches) > before:
			if not launched:
				launch_at = ex.global_position
			launched = true
		if launched:
			since += 1
			descent = minf(descent, ex.velocity.y)
			if since > 8 and ex.is_on_floor():
				landed_y = ex.global_position.y
				landed_at = ex.global_position
				break
	var frames_on_top := 0
	for i in 40:
		await physics_frame
		if absf(ex.global_position.y - top) < 0.35 and ex.is_on_floor():
			frames_on_top += 1
	Input.action_release("jump")
	var label: String = String(pad.id) + (" holding jump" if hold_jump else " no input")
	var on_top := absf(landed_y - top) < 0.35
	var miss := Vector2(landed_at.x - centre.x, landed_at.z - centre.z).length()
	print("BOUNCE_PAD shortcut id=%s launched=%s launch=%s peak=%.2f shelf_top=%.2f landed=%s landed_y=%.2f on_top=%s miss=%.2f descent=%.2f frames=%d grab=%d" % [
		label, str(launched), str(launch_at.round()), peak, top, str(landed_at.round()),
		landed_y, str(on_top), miss, descent, frames_on_top, ex.grab_state,
	])
	_check(launched, "%s: the shelf pad fires when she runs onto it" % label)
	_check(on_top, "%s: the launch lands her on the 3.19 m top (%.2f)" % [label, landed_y])
	_check(miss <= 0.60, "%s: her feet land %.2f m from the top's centre, target 0.60 m" % [label, miss])
	_check(frames_on_top >= 20, "%s: she stays standing on the top (%d of 40 frames)" % [label, frames_on_top])
	_check(ex.grab_state == 0, "%s: the shortcut never uses the pull-up verb" % label)
	_check(descent > -7.0, "%s: the landing is a soft drop, not the hard land (%.2f m/s down)" % [label, descent])
	ex.ledge_catch = true
	await _frames(2)


func _settle() -> void:
	var ex = game.explorer
	for i in 120:
		if ex.grab_state == 0:
			break
		await physics_frame
	await _frames(4)
