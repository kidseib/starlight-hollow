extends "res://tools/qa/qa_base.gd"

## The Falls ledge beat, walked in and proved twice with the same real jump.
##
## The shelf is a sheer stone stack: top 3.19 m over the ground, the jump's feet
## peak at 2.11 m and the floor snap reaches 0.35 m. No jump and no ground walk
## puts the child on top. The child walks from the Falls landing along the worn
## stones with forward and turn input only. Phase 1 disables the grab
## (`STARLIGHT_QA_NO_LEDGE=1`): the jump comes back down and the stone stays
## unpaid. Phase 2 enables it: the same jump catches the lip, the pull-up lands
## the child on top, the stone pays and its caption plays. The press-to-catch
## latency is printed in milliseconds. Stills: the trail side at 8 m and 4 m
## before the climb, and the same two cameras after it.

const STONE := "falls-ledge-stone"
const CAPTION := "Up on the ledge"
const SEAT := Vector3(4.2, 0.0, 25.4)


func _scenario() -> void:
	# The suite runs this probe headless; the stills need a window.
	OS.set_environment("STARLIGHT_QA_LEDGE_LOG", "1")
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	game._travel("falls")
	await _seconds(3.0)
	await _frames(20)
	var shelf = game.island.ledge
	print("LEDGE shelf=%s" % str(shelf))
	_check(shelf != null, "The Falls carries a ledge shelf")
	if shelf == null:
		return
	var top: float = shelf.top
	var seat_y: float = game.island._ground_at(SEAT.x, SEAT.z)

	# Walk in from where the Falls lands the child. Input only: forward plus
	# turns, no placement.
	var start: Vector3 = game.explorer.global_position
	var walk_ms := Time.get_ticks_msec()
	await _walk_to(Vector3(4.2, 0.0, 32.2), 1.2, 18.0)
	await _capture_from(Vector3(2.7, seat_y + 1.45, 32.9), Vector3(4.2, top - 1.0, 24.0), "ledge-01-before-8m")
	await _walk_to(Vector3(4.2, 0.0, 28.6), 1.0, 12.0)
	await _capture_from(Vector3(2.7, seat_y + 1.45, 28.9), Vector3(4.2, top - 1.0, 24.0), "ledge-01-before-4m")
	await _walk_to(SEAT, 0.8, 10.0)
	walk_ms = Time.get_ticks_msec() - walk_ms
	var walked: Vector3 = Vector3(SEAT.x, 0.0, SEAT.z) - game.explorer.global_position
	walked.y = 0.0
	# The walk in is a walk, not an arrival by another verb: the child must be
	# standing on the ground at the foot of the shelf. A flat distance alone let
	# a run end 2 m up, hanging from the lip, and still read as "walked in".
	var walk_end: Vector3 = game.explorer.global_position
	var walk_grounded: bool = game.explorer.is_on_floor()
	var walk_grab: int = game.explorer.grab_state
	print("LEDGE walked start=%s end=%s y=%.2f ground_y=%.2f floor=%s grab=%d left=%.2f ms=%d" % [str(start.round()), str(walk_end.round()), walk_end.y, seat_y, str(walk_grounded), walk_grab, walked.length(), walk_ms])
	_check(walked.length() <= 0.9, "The child walks in from the trail to the foot of the shelf (%.2f m short)" % walked.length())
	_check(walk_grounded and walk_grab == 0 and absf(walk_end.y - seat_y) < 0.6, "The walk in ends standing on the ground at the foot of the shelf (y %.2f vs %.2f, grab %d)" % [walk_end.y, seat_y, walk_grab])
	_check(walk_ms < 16000, "The walk in is short enough for a child (%d ms)" % walk_ms)

	# No walkable ground reaches the top.
	var flats := 0
	for d in [Vector3(2.6, 0, 0), Vector3(-2.6, 0, 0), Vector3(0, 0, 2.6)]:
		if absf(game.island._ground_at(SEAT.x + d.x, SEAT.z + d.z) - seat_y) < 0.6:
			flats += 1
	_check(flats == 3, "The ground round the shelf is flat and no bank reaches the top")
	print("LEDGE top=%.2f base=%.2f" % [top, seat_y])

	# Phase 1: the verb off. A real jump, the same one as phase 2.
	print("LEDGE phase1 entry pos=%s floor=%s vel=%s grab=%d" % [str(game.explorer.global_position), str(game.explorer.is_on_floor()), str(game.explorer.velocity), game.explorer.grab_state])
	game.explorer.ledge_catch = false
	await _turn_to(shelf.global_position + Vector3.UP * 1.2, 0.03)
	await _until_grounded()
	Input.action_press("forward")
	await _frames(5)
	var peak := 0.0
	_key(KEY_SPACE, true)
	var jump_from: float = game.explorer.global_position.y
	for i in 70:
		await physics_frame
		peak = maxf(peak, game.explorer.global_position.y)
	_key(KEY_SPACE, false)
	Input.action_release("forward")
	print("LEDGE disabled from=%.2f peak=%.2f state=%d paid=%s" % [jump_from, peak, game.explorer.grab_state, str(game.progress.discoveries.has(STONE))])
	_check(peak < top - 0.4, "Without the verb the jump peaks under the top (%.2f < %.2f)" % [peak, top - 0.4])
	_check(game.explorer.grab_state == 0, "Without the verb the lip is never caught")
	_check(not game.progress.discoveries.has(STONE), "Without the verb the ledge stone is not paid")
	# The far lip height at 3 m out is out of reach; the catch has an outward limit.
	var far: Vector3 = Vector3(shelf.position.x, top - 1.0, shelf.position.z + 3.0)
	_check(not shelf.can_grab(far), "A body 3 m out at lip height is not caught")

	# Phase 2: the verb on. The identical jump, then the pull-up.
	game.explorer.ledge_catch = true
	await _walk_to(SEAT, 0.6, 6.0)
	await _turn_to(shelf.global_position + Vector3.UP * 1.2, 0.03)
	await _until_grounded()
	Input.action_press("forward")
	await _frames(5)
	var pressed := Time.get_ticks_usec()
	_key(KEY_SPACE, true)
	var caught := false
	for i in 40:
		await physics_frame
		if game.explorer.grab_state > 0:
			caught = true
			break
	var latency := (Time.get_ticks_usec() - pressed) / 1000.0
	_key(KEY_SPACE, false)
	Input.action_release("jump")
	Input.action_release("forward")
	print("LEDGE press at=%s" % str(game.explorer.global_position.round()))
	print("LEDGE enabled caught=%s latency_ms=%.1f reported=%.1f" % [str(caught), latency, game.explorer.grab_latency_ms])
	_check(caught, "The same jump catches the lip with the verb on")
	_check(latency < 350.0, "The catch answers within 350 ms (%.0f ms)" % latency)
	var caption := ""
	var on_top_frames := 0
	var on_top := 0.0
	for i in 150:
		await physics_frame
		var y: float = game.explorer.global_position.y
		if absf(y - top) < 0.35:
			on_top_frames += 1
			on_top = y
		if game.progress.discoveries.has(STONE) and caption.is_empty():
			caption = str(game.hud.caption.text)
	await _seconds(0.8)
	var settled: float = game.explorer.global_position.y
	print("LEDGE top=%.2f feet=%.2f settled=%.2f frames_on_top=%d caption=%s" % [top, on_top, settled, on_top_frames, caption])
	_check(on_top_frames >= 3, "The pull-up leaves the child standing on the top (%d frames, last %.2f vs %.2f)" % [on_top_frames, on_top, top])
	_check(absf(settled - top) < 0.35 and game.explorer.grab_state == 0, "The child stays on the top after the pull-up (%.2f vs %.2f)" % [settled, top])
	_check(game.progress.discoveries.has(STONE), "The ledge stone pays once the child is up")
	_check(caption.contains(CAPTION), "The ledge stone's caption reaches the HUD")
	game.explorer.ledge_catch = true
	await _turn_to(Vector3(4.2, top + 1.2, 34.0), 0.03)
	await _pitch_to(Vector3(4.2, top - 2.0, 30.0))
	await _frames(4)
	await _capture("ledge-03-after-top")
	await _capture_from(Vector3(5.0, seat_y + 1.45, 32.4), Vector3(4.2, top, 24.0), "ledge-03-after-8m")
	await _capture_from(Vector3(5.0, seat_y + 1.45, 28.6), Vector3(4.2, top, 24.0), "ledge-03-after-4m")
	_complete()


func _until_grounded() -> void:
	for i in 90:
		if game.explorer.is_on_floor():
			await _frames(3)
			return
		await physics_frame


## A still from a camera at the trail side, at the same lens as the player, then
## back to the player camera. Used for the before/after pair.
func _capture_from(at: Vector3, look_at: Vector3, name: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = at
	cam.look_at(look_at, Vector3.UP)
	cam.make_current()
	await _frames(4)
	await _capture(name)
	cam.queue_free()
	game.explorer.camera.make_current()
	await _frames(2)
