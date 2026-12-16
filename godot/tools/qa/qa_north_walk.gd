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
# Per-pad closest flat distance seen while the walk is sampled, keyed by pad id.
var pad_min := {}
# Per-leg record, printed for every leg (174): where she started and ended, how
# many frames she walked and turned, her worst heading error, and how close each
# pad came. The numbers, not the expectation.
var leg_index := 0
var leg_dodges := 0
var leg_frames := 0
var leg_turn_frames := 0
var leg_off_max := 0.0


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
	var walked_line := await _leg(Vector3(WALK_LINE_X, 0.0, 22.5), 0.5)
	var at_stones: float = game.explorer.global_position.z
	# The gap read on the trail line itself, before the route leaves it.
	trail_gap = min_gap
	_check(walked_line and at_stones >= 21.9, "the child walks the trail line from the north past the north pad (z=%.2f, pad at %.2f)" % [at_stones, north.position.z])
	# Round the west side of the stones to the grab stand. The corridor between
	# the shelf's west face (x = 3.175) and the bank (x = 1.1) is 2 m wide, so a
	# line down its middle clears both. The face that grips is the south one, so
	# the pull-up is the only way up from here.
	var walked_round := await _leg(Vector3(2.15, 0.0, 22.6), 0.6)
	walked_round = await _leg(Vector3(2.15, 0.0, 26.6), 0.6) and walked_round
	# Two short legs, not one long one: a single 2.3 m leg from the west corner
	# wandered on the heavier merged tree (168) and the walk's own dodge loop
	# carried her into the trail pad. Each leg here is under 2.1 m and ends on
	# open ground south of the stones.
	walked_round = await _leg(Vector3(4.2, 0.0, 26.4), 0.6) and walked_round
	var walked_seat := await _leg(SEAT, 0.5)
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
	await _leg(Vector3(4.2, 0.0, 25.6), 0.25, 120)
	# The turn is asked up to twelve times: one `_turn_to` can stop short of the
	# lip when she arrives facing away from it, and a jump taken at 150 degrees
	# off never reaches the wall (168). 174: with the legs turning before they
	# walk, the last leg can end while the turn is still converging, so the first
	# call here may start 2.7 rad out instead of 0.2; each call is bounded, and
	# the turn only ends early when the heading is inside 0.12 rad.
	for i in 12:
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
	_complete()


## Walk one leg of the approach to a waypoint, by input only.
##
## This is the shared `_walk_to` with the things that made the route depend on
## the machine taken out. The leg is measured in physics frames, not wall-clock
## seconds, so a loaded machine cannot cut it short of the waypoint; and the
## dodge sidesteps without jumping, so nothing lifts her off the floor before
## the measured jump. The dodge itself is kept: a wall in the way is still
## walked round the way a player would. `_walk_to` keeps its own dodge-jump for
## every other probe. A leg that still ends short is walked again from where she
## stands, so the route is the same set of waypoints on a quiet and a loaded
## machine.
##
## Piece 174: a leg now turns before it walks. The old loop held forward while
## the injected turn was still converging, so every frame of heading error became
## a step in the old direction and the path between waypoints was a curve. How
## many frames a turn needed was not fixed, so the curve was not fixed either;
## in one suite run it carried her into the south pad's bed. With forward
## released until the heading is within 0.20 rad of the waypoint, each leg is a
## straight line between its waypoints. A dodge still happens when a prop blocks
## her, but it now steps to the side with more room from every pad and stops
## early if a pad gets close, so no step of the walk can cut a pad's bed.
func _leg(target: Vector3, tolerance: float, max_frames := 240) -> bool:
	leg_index += 1
	leg_dodges = 0
	leg_frames = 0
	leg_turn_frames = 0
	leg_off_max = 0.0
	var from: Vector3 = game.explorer.global_position
	print("LEG start n=%d at=(%.2f, %.2f, %.2f) yaw=%.3f target=%s" % [
		leg_index, from.x, from.y, from.z, game.explorer.rotation.y, str(target),
	])
	var ok := false
	for attempt in 3:
		leg_dodges = 0
		if await _leg_once(target, tolerance, max_frames):
			ok = true
			break
		_note("leg to %s ended short, walking it again" % str(target))
	var at: Vector3 = game.explorer.global_position
	print("LEG end n=%d at=(%.2f, %.2f, %.2f) yaw=%.3f reached=%s frames=%d turn_frames=%d worst_off=%.2f dodges=%d gaps=%s" % [
		leg_index, at.x, at.y, at.z, game.explorer.rotation.y, str(ok), leg_frames,
		leg_turn_frames, leg_off_max, leg_dodges, _gaps_text(),
	])
	return ok


func _leg_once(target: Vector3, tolerance: float, max_frames: int) -> bool:
	var best := 1.0e9
	var stuck := 0
	var dodges := 0
	var dodge_side := KEY_D
	var same_side := 0
	var reached := false
	var walking := false
	var pads: Array = game.island.bounce_pads
	for t in max_frames:
		if not explorer.active:
			_ensure_playing()
		var flat := target - explorer.global_position
		flat.y = 0.0
		if flat.length() <= tolerance:
			reached = true
			break
		var want := atan2(-flat.x, -flat.z)
		var off := absf(wrapf(want - explorer.rotation.y, -PI, PI))
		leg_off_max = maxf(leg_off_max, off)
		if off > 0.20:
			# Turn first, walk second (174). A step taken while the heading is
			# still off the waypoint is a step off the route, and the number of
			# frames a turn needs is not fixed, so the route was not fixed.
			if walking:
				_key(KEY_W, false)
				Input.action_release("forward")
				walking = false
			leg_turn_frames += 1
			await _turn_to(explorer.global_position + flat, 0.10)
			continue
		if not walking:
			_key(KEY_W, true)
			walking = true
		if not Input.is_action_pressed("forward"):
			Input.action_press("forward")
			move_fallbacks += 1
		await _turn_to(explorer.global_position + flat, 0.10)
		await physics_frame
		leg_frames += 1
		if flat.length() < best - 0.05:
			best = flat.length()
			stuck = 0
		else:
			stuck += 1
		if stuck > 40:
			stuck = 0
			dodges += 1
			leg_dodges += 1
			_key(KEY_W, false)
			Input.action_release("forward")
			walking = false
			# Hold one side for a few attempts before switching, as `_walk_to`
			# does: alternating on every dodge just bounces off the same prop.
			same_side += 1
			if same_side > 3:
				same_side = 0
				dodge_side = KEY_A if dodge_side == KEY_D else KEY_D
			# 174: step to the side with more room from every pad, and stop the
			# sidestep the moment a pad gets inside 1.45 m. A dodge is a player
			# action, not a licence to walk into a bed.
			dodge_side = _dodge_side(pads, dodge_side)
			_key(dodge_side, true)
			for i in 26:
				if _pad_gap(explorer.global_position, pads) < 1.45:
					break
				await physics_frame
			_key(dodge_side, false)
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(6)
	if dodges > 0:
		_note("leg to %s dodged %d time(s)" % [str(target), dodges])
	return reached


## The lateral side that keeps more room from the pads: D (right of the facing)
## or A (left). A preference from the previous dodge wins a tie, so the walk does
## not flip sides on the same prop.
func _dodge_side(pads: Array, prefer: Key) -> Key:
	var yaw := explorer.rotation.y
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	var here: Vector3 = explorer.global_position
	var right_gap := _pad_gap(here + right * 1.2, pads)
	var left_gap := _pad_gap(here - right * 1.2, pads)
	if is_equal_approx(right_gap, left_gap):
		return prefer
	return KEY_D if right_gap > left_gap else KEY_A


## Flat distance from a point to the nearest pad centre.
func _pad_gap(point: Vector3, pads: Array) -> float:
	var best := 1.0e9
	for pad in pads:
		best = minf(best, Vector2(point.x - pad.position.x, point.z - pad.position.z).length())
	return best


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
			pad_min[pad.id] = minf(float(pad_min.get(pad.id, 1.0e9)), gap)
		await physics_frame


## The per-pad closest distances as one short string, for the leg log.
func _gaps_text() -> String:
	var parts: Array[String] = []
	for id in pad_min.keys():
		parts.append("%s=%.2f" % [id, float(pad_min[id])])
	return ",".join(parts)
