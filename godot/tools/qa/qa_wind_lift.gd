extends "res://tools/qa/qa_base.gd"

## The rising wind (162), measured with the real body in the real Falls.
##
## What it proves: a glide into the column climbs instead of sinking, at a
## measured rate; the lift stops at the column's cap so it cannot throw her out of
## the world; leaving the column lets go in the same frame with no burst of speed;
## and the ride ends on the stone perch she cannot reach any other way. It runs in
## third person and in first person, and the glide is held with `jump_hold`, which
## is the touch button's own state, then with the jump action a pad's A sets.


var wind_heard := false


func _scenario() -> void:
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var island = game.island
	var ex = game.explorer
	var column = island.wind
	_check(column != null, "the Falls carries one wind column")
	_check(island.wind_perch != null, "the column has one high place to reach")
	if column == null or island.wind_perch == null:
		return
	var perch_top := float(island.wind_perch.get_meta("top"))
	var ground := float(column.base_y)
	print("WIND column at=%s base=%.2f cap=%.2f r=%.2f lift=%.2f accel=%.2f perch_top=%.2f perch_above_ground=%.2f" % [
		str(column.position), ground, float(column.cap_y), float(column.RADIUS),
		float(column.LIFT_SPEED), float(column.LIFT_ACCEL), perch_top, perch_top - ground,
	])
	_check(perch_top - ground >= 5.0, "the perch is higher than any jump or glide reaches today (%.2f m over a 2.88 m jump)" % (perch_top - ground))
	var grabbed := 0
	for shelf in get_nodes_in_group("ledge_shelves"):
		if shelf.global_position.distance_to(island.wind_perch.global_position) < 3.0:
			grabbed += 1
	_check(grabbed == 0, "the perch has no grab lip, so the wind is the only way up")

	var sound: Node = game.sound
	var climb := await _ride(column, "third", false)
	_check(sound.clips.has("wind"), "the wind has its own sound")
	# 435: this used to read `effects.stream == clips["wind"]` right after the
	# ride, which only held while a glide touchdown on the perch played no sound.
	# A glide landing now plays the land sound after the wind, so the wind is
	# read at the catch itself (in `_ride`).
	_check(wind_heard, "the wind sound played when the column caught the glide")
	_check(climb >= 1.0 and climb <= 2.2, "a glide in the column climbs at 1.0-2.2 m/s (%.2f m/s)" % climb)
	# Touch path: the same hold the touch jump button sets, in first person.
	game.explorer.third_person = false
	game.explorer._apply_view()
	await _frames(4)
	var climb_first := await _ride(column, "first", true)
	_check(climb_first >= 1.0 and climb_first <= 2.2, "first person climbs at the same rate (%.2f m/s)" % climb_first)
	game.explorer.third_person = true
	game.explorer._apply_view()
	await _frames(2)
	_complete()


## Ride once: enter gliding, climb to the cap, read the rate, then glide east onto
## the perch and stand there. Returns the measured climb rate in m/s.
func _ride(column: Node3D, view: String, touch_hold: bool) -> float:
	var ex = game.explorer
	var base: float = column.base_y
	var cap: float = column.cap_y
	ex.velocity = Vector3(0, -1.35, 0)
	ex.global_position = Vector3(column.position.x, base + 1.5, column.position.z)
	ex.gliding = true
	ex.glide_time = 1.0
	if touch_hold:
		ex.jump_hold = true
	else:
		Input.action_press("jump")
	var catches_before: int = ex.wind_catches
	var entered := false
	for i in 30:
		await physics_frame
		if ex.in_wind:
			entered = true
			break
	_check(entered, "%s: the glide is caught by the column" % view)
	if entered and game.sound.last_effect == "wind":
		wind_heard = true
	if not entered:
		Input.action_release("jump")
		ex.jump_hold = false
		return 0.0
	# Climb: the wind ramps the vertical speed from the glide's -1.35 m/s to its
	# own 1.8 m/s over about 0.58 s, so an average that starts at entry is mostly
	# ramp and sits under the lift speed (0.95-1.02 m/s measured). The rate is the
	# steady climb instead: sample one second of physics time once the speed has
	# reached the column's own lift speed. Physics frames, not wall clock, so a
	# loaded machine cannot read low.
	var y0: float = ex.global_position.y
	var ramp_t := Time.get_ticks_usec()
	var peak := y0
	var speed_max := 0.0
	var over_cap := 0
	var rate := 0.0
	var ramp_rate := 0.0
	var releases_before: int = ex.wind_releases
	var sampled := false
	var steady := false
	var steady_y := 0.0
	var steady_frames := 0
	for i in 420:
		await physics_frame
		peak = maxf(peak, ex.global_position.y)
		speed_max = maxf(speed_max, ex.velocity.y)
		if ex.global_position.y > cap + 0.2:
			over_cap += 1
		if not sampled and i == 60:
			var span := float(Time.get_ticks_usec() - ramp_t) / 1000000.0
			ramp_rate = (ex.global_position.y - y0) / maxf(span, 0.001)
			sampled = true
		if not steady:
			if ex.velocity.y >= float(column.LIFT_SPEED) - 0.02:
				steady = true
				steady_y = ex.global_position.y
				steady_frames = 0
		elif steady_frames < 60:
			steady_frames += 1
			if steady_frames == 60:
				rate = (ex.global_position.y - steady_y) / (60.0 / float(Engine.physics_ticks_per_second))
		if not ex.in_wind:
			break
	print("WIND %s entered=%s catches=%d peak=%.2f cap=%.2f rate=%.2f ramp=%.2f max_vy=%.2f over_cap_frames=%d" % [
		view, str(entered), ex.wind_catches - catches_before, peak, cap, rate, ramp_rate, speed_max, over_cap,
	])
	_check(ex.wind_catches - catches_before == 1, "%s: one glide entry counts once (%d)" % [view, ex.wind_catches - catches_before])
	_check(peak >= base + 4.0, "%s: the column carries her at least 4 m up her own glide could not (%.2f)" % [view, peak - base])
	_check(over_cap == 0, "%s: the lift stops at its cap and never throws her above it (%d frames above)" % [view, over_cap])
	# Glide east onto the perch: the lift has ended, and the ordinary sink resumes.
	# Forward is pressed on the first frame out of the column, and only then is the
	# heading steered, once per airborne frame. The cap stands 0.37 m above the
	# perch top, which is 0.45 s of sink at -0.83 m/s, and that is the whole margin:
	# a turn taken before the first forward frame spends it, so she re-enters the
	# column and comes down on the Falls floor (piece 200: `releases=2`,
	# `end_y=0.55`). Steering while she glides is what a player does, and it keeps
	# the exit readable as one leave.
	Input.action_press("forward")
	var released := false
	var vy_on_release := 0.0
	for i in 300:
		await physics_frame
		if not released and not ex.in_wind:
			released = true
			vy_on_release = ex.velocity.y
			var flat: Vector3 = game.island.wind_perch.global_position - ex.global_position
			flat.y = 0.0
			print("WIND_EXIT %s released at=%s vy=%.2f flat_speed=%.2f to_perch=%.2f" % [
				view, str(ex.global_position), vy_on_release,
				Vector2(ex.velocity.x, ex.velocity.z).length(), flat.length()])
		if ex.is_on_floor() and ex.global_position.y > base + 3.0:
			break
		if not ex.is_on_floor():
			await _turn_to(game.island.wind_perch.global_position + Vector3(0, 0.2, 0), 0.05)
	Input.action_release("forward")
	Input.action_release("jump")
	ex.jump_hold = false
	var perch_top := float(game.island.wind_perch.get_meta("top"))
	var on_perch := absf(ex.global_position.y - perch_top) < 0.35
	print("WIND %s exit released=%s releases=%d vy=%.2f end_y=%.2f perch_top=%.2f on_perch=%s" % [
		view, str(released), ex.wind_releases - releases_before, vy_on_release,
		ex.global_position.y, perch_top, str(on_perch),
	])
	_check(released, "%s: leaving the column lets go in the same frame" % view)
	_check(ex.wind_releases - releases_before == 1, "%s: the release counts once (%d)" % [view, ex.wind_releases - releases_before])
	_check(vy_on_release > -3.5, "%s: the exit has no downward burst (%.2f m/s)" % [view, vy_on_release])
	_check(on_perch, "%s: the ride ends on the perch she could not reach before (%.2f vs %.2f)" % [view, ex.global_position.y, perch_top])
	return rate
