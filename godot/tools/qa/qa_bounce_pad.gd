extends "res://tools/qa/qa_base.gd"

## The leaf pad (162), measured with the real body in the real Falls.
##
## What it proves: a landing on a pad throws the child far above a jump's 2.88 m
## apex, the flight has a top and a length, she lands again safely on the ground,
## the camera dips and comes back without a snap, and the pad beside the stone
## shelf carries her over its 3.19 m lip so she can step onto the top -- the
## shortcut, where today she has to pull up by hand. It runs in third person and
## in first person.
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
	ex.third_person = false
	ex._apply_view()
	await _frames(4)
	await _measure_pad(island.bounce_pads[1], "first")
	ex.third_person = true
	ex._apply_view()
	await _frames(2)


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
			launches = int(pad.launches)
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
	_check(rise >= 4.0, "%s: the pad sends her at least 4.0 m up from a 2.88 m jump (%.2f m)" % [view, rise])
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


## Run onto the pad from the far side, aimed at the shelf, which is what a child
## does who wants the shortcut. The pull-up verb is held off, so the only thing
## that can put her on the 3.19 m top is the pad's arc plus her own steering: she
## lets go of forward at the lip, then steps forward over the top. The run-up
## sits on the pad-to-shelf line 163 moved the pad onto.
func _shortcut(pad: Node3D, shelf: Node3D) -> void:
	var ex = game.explorer
	var ground: float = pad.ground
	var top := float(shelf.top)
	var pad_spot := Vector3(pad.position.x, ground, pad.position.z)
	var aim := Vector3(shelf.position.x, ground, shelf.position.z)
	var run: Vector3 = (aim - pad_spot).normalized()
	await _settle()
	ex.ledge_catch = false
	# She walks at the shelf from the pad's far side and the pad catches her feet
	# on the way, which is what a child does who wants the shortcut. A walk
	# corrects its own heading every frame, so the run is aimed at the shelf.
	ex.global_position = pad_spot - run * 4.5 + Vector3(0, 0.10, 0)
	ex.velocity = Vector3.ZERO
	await _frames(4)
	var before: int = int(pad.launches)
	await _walk_to(aim, 0.5, 9.0, func() -> bool: return int(pad.launches) > before)
	Input.action_release("forward")
	print("BOUNCE_PAD aim launched=%s at=%s residual=%.3f" % [
		str(int(pad.launches) > before), str(ex.global_position.round()),
		absf(wrapf(_yaw_to(aim) - ex.rotation.y, -PI, PI)),
	])
	var launched := false
	var stepped := false
	var top_hit := false
	var frames_on_top := 0
	var landed_y := 0.0
	var peak := 0.0
	var since := 0
	var launch_at := Vector3.ZERO
	var landed_at := Vector3.ZERO
	var trace := OS.get_environment("STARLIGHT_QA_FLIGHT_TRACE") == "1"
	for i in 420:
		await physics_frame
		peak = maxf(peak, ex.global_position.y)
		if int(pad.launches) > before:
			if not launched:
				launch_at = ex.global_position
			launched = true
		if launched:
			since += 1
			if trace:
				print("FLIGHT i=%d at=%s vel=%s floor=%s" % [since, str(ex.global_position), str(ex.velocity), str(ex.is_on_floor())])
		if launched and not stepped:
			# The wall stops her run; wait for the arc to clear the lip, then one
			# short step forward, which is what a child does at the top.
			Input.action_release("forward")
			if ex.global_position.y > top + 0.40:
				stepped = true
				Input.action_press("forward")
				await _frames(8)
				Input.action_release("forward")
		if launched and since > 8 and ex.is_on_floor():
			landed_y = ex.global_position.y
			landed_at = ex.global_position
			if absf(landed_y - top) < 0.35:
				top_hit = true
			break
	Input.action_release("forward")
	if top_hit:
		for i in 40:
			await physics_frame
			if absf(ex.global_position.y - top) < 0.35:
				frames_on_top += 1
	print("BOUNCE_PAD shortcut launched=%s launch=%s peak=%.2f shelf_top=%.2f landed=%s landed_y=%.2f on_top=%s frames=%d grab=%d" % [
		str(launched), str(launch_at.round()), peak, top, str(landed_at.round()), landed_y, str(top_hit), frames_on_top, ex.grab_state,
	])
	_check(launched, "the shelf pad fires when she runs onto it")
	_check(top_hit and frames_on_top >= 20, "the pad puts her on the 3.19 m shelf without a pull-up (%.2f) and she stays (%d frames)" % [landed_y, frames_on_top])
	_check(ex.grab_state == 0, "the shortcut never uses the pull-up verb")
	ex.ledge_catch = true
	await _frames(2)


func _settle() -> void:
	var ex = game.explorer
	for i in 120:
		if ex.grab_state == 0:
			break
		await physics_frame
	await _frames(4)
