extends "res://tools/qa/qa_base.gd"

## The walk in to the shelf from the NORTH (166).
##
## Piece 165 made each shelf pad solve its own throw, so a no-input bounce lands
## her on the 3.19 m top. That is the shortcut. It must not be the walk in: a
## child who comes down the trail line from the north has to reach the grab
## stand and learn the pull-up. The north pad used to stand on the walk line
## itself (x = 4.2), so that walk was thrown onto the top and the pull-up was
## never reached. `ledge_grip` did not catch it because it walks in from the
## south.
##
## This probe walks the trail line in from the north by input alone, past both
## shelf pads, round the stones to the grab stand, and then does the same jump
## the ledge beat does. Nothing may launch her on the way, and the lip must be
## caught by the verb. It also prints the two distances the placement is held
## to: the walk line (x = 4.2) and the grab stand (4.2, 25.4).

const SEAT := Vector3(4.2, 0.0, 25.4)
const WALK_LINE_X := 4.2
const NORTH_START := Vector3(4.2, 0.0, 18.5)

var min_gap := 1.0e9
var trail_gap := 0.0
var sampling := false


func _scenario() -> void:
	OS.set_environment("STARLIGHT_QA_BOUNCE_LOG", "1")
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	# A windowed boot finishes the cold open behind its veil. Without this the
	# first walk presses forward while she is not yet in control, stands still for
	# its whole window and reads as a route failure: 169 measured 0 m of a 4 m
	# leg on the merged tree, with and without the Falls dress change.
	await _wait_control()
	var island = game.island
	var ex = game.explorer
	var pads: Array = island.bounce_pads
	_check(pads.size() == 3, "the Falls carries three leaf pads (%d)" % pads.size())
	if pads.size() < 3:
		return
	var north: Node3D = pads[1]
	var shelf = island.ledge
	_check(shelf != null, "the stone shelf is already in the world")
	if shelf == null:
		return
	var top := float(shelf.top)
	var grab_stand := SEAT
	# Distances the placement is held to, read off the live pad.
	var line_gap: float = absf(north.position.x - WALK_LINE_X)
	var stand_gap := Vector2(north.position.x - grab_stand.x, north.position.z - grab_stand.z).length()
	print("NORTH_PAD id=%s at=%s ground=%.2f line=%.2f clear_of_trigger=%.2f stand=%.2f" % [
		north.id, str(north.position), north.ground, line_gap, line_gap - north.TRIGGER_RADIUS, stand_gap,
	])
	_check(line_gap >= north.TRIGGER_RADIUS + 1.0, "%s stands %.2f m from the trail walk line (x=%.1f), at least 1.0 m outside its %.2f m trigger (%.2f m clear)" % [
		north.id, line_gap, WALK_LINE_X, north.TRIGGER_RADIUS, line_gap - north.TRIGGER_RADIUS,
	])
	_check(stand_gap >= 2.0, "%s stands %.2f m from the grab stand (%.1f, %.1f)" % [north.id, stand_gap, grab_stand.x, grab_stand.z])
	# Every pad, not only the north one: the south pad has to keep its place.
	var south: Node3D = pads[0]
	var south_line: float = absf(south.position.x - WALK_LINE_X)
	_check(south_line >= south.TRIGGER_RADIUS + 1.0, "%s keeps %.2f m from the walk line (%.2f m clear of its trigger)" % [
		south.id, south_line, south_line - south.TRIGGER_RADIUS,
	])

	# Walk the trail line in from the north, by input only.
	ex.ledge_catch = true
	ex.global_position = Vector3(NORTH_START.x, island._ground_at(NORTH_START.x, NORTH_START.z) + 0.10, NORTH_START.z)
	ex.velocity = Vector3.ZERO
	await _frames(6)
	var launches_before := _launch_total(pads)
	min_gap = 1.0e9
	sampling = true
	_run_watch(pads)
	var walked_line := await _walk_to(Vector3(WALK_LINE_X, 0.0, 22.5), 0.5, 16.0)
	var at_stones: float = game.explorer.global_position.z
	# The gap read on the trail line itself, before the route leaves it.
	trail_gap = min_gap
	_check(walked_line and at_stones >= 21.9, "the child walks the trail line from the north past the north pad (z=%.2f, pad at %.2f)" % [at_stones, north.position.z])
	# Round the west side of the stones to the grab stand. The corridor between
	# the shelf's west face (x = 3.175) and the bank (x = 1.1) is 2 m wide, so a
	# line down its middle clears both. The face that grips is the south one, so
	# the pull-up is the only way up from here.
	var walked_round := await _walk_to(Vector3(2.15, 0.0, 22.6), 0.6, 10.0)
	walked_round = await _walk_to(Vector3(2.15, 0.0, 26.6), 0.6, 14.0) and walked_round
	# Two short legs, not one long one: a single 2.3 m leg from the west corner
	# wandered on the heavier merged tree (168) and the walk's own dodge loop
	# carried her into the trail pad. Each leg here is under 2.1 m and ends on
	# open ground south of the stones.
	walked_round = await _walk_to(Vector3(4.2, 0.0, 26.4), 0.6, 10.0) and walked_round
	var walked_seat := await _walk_to(SEAT, 0.5, 8.0)
	var walk_launches := _launch_total(pads) - launches_before
	var walk_gap := min_gap
	sampling = false
	print("NORTH_WALK line_end_z=%.2f trail_gap=%.2f round=%s seat=%s launches=%d min_gap=%.2f pos=%s" % [
		at_stones, trail_gap, str(walked_round), str(walked_seat), walk_launches, walk_gap,
		str(game.explorer.global_position.round()),
	])
	_check(walk_launches == 0, "no pad fires on the walk in from the north (%d launches)" % walk_launches)
	_check(trail_gap >= 2.0, "on the trail line the near pad centre stays %.2f m off, %.2f m outside its trigger" % [trail_gap, trail_gap - north.TRIGGER_RADIUS])
	_check(walk_gap > north.TRIGGER_RADIUS, "the whole walk in keeps %.2f m from the nearest pad centre, outside the %.2f m trigger every frame" % [walk_gap, north.TRIGGER_RADIUS])
	_check(walked_round and walked_seat, "the child walks round the stones to the grab stand on foot")

	# Stand her at the grab stand exactly as the ledge beat does before its jump:
	# stopped, facing the lip, on the floor. A jump taken while she still slides
	# from the walk misses the reach.
	# The ledge beat's own sequence, with no extra wait: a short correction walk
	# to the stand, then the turn, then the jump. Extra settling let her drift
	# out of the reach window (168: one run caught, the next missed).
	await _walk_to(Vector3(4.2, 0.0, 25.6), 0.25, 6.0)
	# The turn is asked up to three times: one `_turn_to` can stop short of the
	# lip when she arrives facing away from it, and a jump taken at 150 degrees
	# off never reaches the wall (168).
	for i in 3:
		await _turn_to(shelf.global_position + Vector3.UP * 1.2, 0.03)
		if absf(wrapf(_yaw_to(shelf.global_position + Vector3.UP * 1.2) - ex.rotation.y, -PI, PI)) < 0.12:
			break
	await _until_grounded()
	var at_seat := Vector2(ex.global_position.x - SEAT.x, ex.global_position.z - SEAT.z).length()
	print("NORTH_SEAT at=%s off=%.2f floor=%s" % [str(ex.global_position.round()), at_seat, str(ex.is_on_floor())])
	_check(at_seat <= 0.8, "she stands at the grab stand before the jump (%.2f m off)" % at_seat)
	print("NORTH_REACH at=%s yaw=%.3f want=%.3f reach=%s out=%s" % [
		str(ex.global_position.round()), ex.rotation.y, _yaw_to(shelf.global_position + Vector3.UP * 1.2),
		str(shelf.can_reach(ex.global_position)), str(shelf.face_out(ex.global_position)),
	])
	Input.action_press("forward")
	await _frames(5)
	print("NORTH_REACH pressed at=%s reach=%s" % [str(ex.global_position.round()), str(shelf.can_reach(ex.global_position))])
	_key(KEY_SPACE, true)
	var caught := false
	for i in 40:
		await physics_frame
		if ex.grab_state > 0:
			caught = true
			break
	_key(KEY_SPACE, false)
	Input.action_release("jump")
	Input.action_release("forward")
	_check(caught, "the same jump catches the lip with the pull-up verb on")
	var on_top := 0.0
	var on_top_frames := 0
	for i in 150:
		await physics_frame
		var y: float = ex.global_position.y
		if absf(y - top) < 0.35:
			on_top_frames += 1
			on_top = y
	await _seconds(0.8)
	var settled: float = ex.global_position.y
	var all_launches := _launch_total(pads) - launches_before
	print("NORTH_GRIP caught=%s top=%.2f feet=%.2f frames_on_top=%d launches=%d grab=%d" % [
		str(caught), top, settled, on_top_frames, all_launches, ex.grab_state,
	])
	_check(on_top_frames >= 3, "the pull-up leaves her standing on the %.2f m top (%d frames, %.2f)" % [top, on_top_frames, on_top])
	_check(absf(settled - top) < 0.35, "she stays on the top (%.2f vs %.2f)" % [settled, top])
	_check(all_launches == 0, "no pad fires at any point of the walk in or the pull-up (%d launches)" % all_launches)


func _until_grounded() -> void:
	for i in 90:
		if game.explorer.is_on_floor():
			await _frames(3)
			return
		await physics_frame


func _launch_total(pads: Array) -> int:
	var total := 0
	for pad in pads:
		total += int(pad.launches)
	return total


## Sample the gap to every pad while a walk runs. A coroutine called without
## `await` resumes on its own frames, so the walk sees the value it took.
func _run_watch(pads: Array) -> void:
	while sampling:
		var feet: Vector3 = game.explorer.global_position
		for pad in pads:
			var gap := Vector2(feet.x - pad.position.x, feet.z - pad.position.z).length()
			min_gap = minf(min_gap, gap)
		await physics_frame
