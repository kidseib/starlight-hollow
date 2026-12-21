extends SceneTree

## Density is measured, not asserted in prose. The route walks the same
## FunPass waypoints a child meets from the Meadow spawn; interactions are
## counted only when the body reaches a pickup, pad, pot, puff, clatter stack or
## Bonk Buddy. The floor is 12/minute, low enough for a child who wanders but
## high enough that a station-only opening cannot pass.

const GAME := preload("res://world/meadow.tscn")
const MIN_PER_MINUTE := 12.0

var game
var explorer: Explorer
var errors := 0
var base := "user://first-sixty-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(6)
	explorer = game.explorer
	game._begin_play()
	# This path handed control at 2.3-2.7 s windowed and at once headless (the Play
	# button path can take 20-38 s, but this smoke calls _begin_play itself). The
	# old fixed 55-frame wait started the clock while the explorer was inactive.
	# Wait for real control and say how long it took.
	var waited := 0
	while not explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	print("FIRST_SIXTY_WAIT control_after=%.2f s frames=%d active=%s" % [waited / 60.0, waited, str(explorer.active)])
	_check(explorer.active, "The opening hands control over before the clock starts")
	await _frames(10)
	var fun = game.island.fun_pass
	_check(fun != null and fun is FunPass, "Meadow builds the fun layer")
	if fun == null:
		_finish()
		return
	print("DENSITY_Meadow: ", JSON.stringify(fun.density()))
	_check(fun.pickups.size() >= 6, "Meadow places a route-pickup chain (%d)" % fun.pickups.size())
	_check(fun.pads.size() >= 3, "Meadow has landing pads")
	_check(fun.pots.size() >= 2, "Meadow has breakables")
	_check(fun.puffs.size() >= 2, "Meadow has squeaky puffs")
	_check(fun.is_node_ready() and fun.route_points.size() >= 6, "Meadow's route is dense enough to sample")

	# Each verb responds to its real body/target interaction before the route.
	var before: int = fun.interactions
	var pickup: Dictionary = fun.pickups[0]
	explorer.global_position = pickup.node.global_position + Vector3.UP * 0.1
	explorer.velocity = Vector3.ZERO
	await _frames(8)
	_check(fun.interactions > before, "Walking through a pickup counts and answers")
	var pad: Dictionary = fun.pads[0]
	explorer.global_position = pad.node.global_position + Vector3.UP * 2.8
	explorer.velocity = Vector3.ZERO
	await _frames(45)
	_check(pad.used, "Landing on a pop pad answers it")
	var pot: Dictionary = fun.pots[0]
	pot.target.zap()
	await _frames(4)
	_check(pot.broken, "A breakable answers a real zap")
	var puff: Dictionary = fun.puffs[0]
	puff.target.zap()
	await _frames(4)
	_check(puff.squeaks > 0, "A squeaky puff answers a hit")
	if fun._bonk_target != null:
		fun._bonk_target.zap()
		await _frames(4)
		_check(fun.bonk_count > 0, "The Bonk Buddy reacts to a hit")

	# The direct verb checks above deliberately stand on a pickup and a pad.
	# Rebuild the layer before timing the route so those probes do not create
	# artificial empty stretches in a measurement of the child's opening walk.
	# 509: a taken pickup is saved at once, so the rebuilt layer would restore
	# the probe's own orb as taken and the clocked route would skip it. Forget
	# the probe's orb record so the route starts with all pickups fresh, as a
	# new player's opening does.
	fun.save.orbs.erase(pickup.key)
	fun.save.write()
	fun.queue_free()
	await _frames(3)
	game.island._add_fun_pass()
	await _frames(6)
	fun = game.island.fun_pass
	_check(fun != null and fun is FunPass, "Meadow rebuilds the fun layer for the clocked route")

	# The clocked route. Restore the spawn, then walk the fun waypoints with
	# real forward input and steering; count the interactions that happen after
	# the direct verb checks.
	explorer.global_position = game.spawn.origin + Vector3.UP * 0.08
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = 0.0
	await _frames(30)
	# Follow the actual sparkle trail a child sees, not the sampled centre line.
	# The trail is the authored invitation; steering at the invisible waypoints
	# would measure the test driver's cornering instead of the game's density.
	var route: Array = []
	for item: Dictionary in fun.pickups:
		if not item.taken:
			route.append(item.node.global_position)
	var route_interactions_before: int = fun.interactions
	var started := Time.get_ticks_msec()
	var index := 0
	var frames_driven := 0
	var max_frames := 3600
	var last_gain: int = route_interactions_before
	var last_gain_at: int = started
	var last_gain_pos := Vector3.ZERO
	var max_gap := 0.0
	Input.action_press("forward")
	while frames_driven < max_frames and index < route.size():
		var target: Vector3 = route[index]
		var offset := target - explorer.global_position
		var flat := Vector2(offset.x, offset.z).length()
		if flat < 1.15:
			index += 1
			continue
		# Aim at the next pickup, then look before turning: a crate, a hedge or the
		# pond rim in the way gets a lateral heading, smallest deviation first. A
		# child steps around a crate; the old forward-only driver pressed into one
		# at (11,-1,22) and stopped dead for the rest of the minute.
		var want := atan2(-offset.x, -offset.z)
		explorer.rotation.y = _choosing_heading(want, explorer.global_position)
		await physics_frame
		frames_driven += 1
		if fun.interactions > last_gain:
			var now := Time.get_ticks_msec()
			var gap := (now - last_gain_at) / 1000.0
			max_gap = maxf(max_gap, gap)
			if gap > 4.5:
				# Diagnostic only: this prints the measured slowest gap; it is not
				# part of the pass/fail assertion.
				print("SLOW_GAP: %.1f s at route index %d (%s after %s)" % [gap, index, str(route[index]), str(last_gain_pos)])
			last_gain = fun.interactions
			last_gain_at = now
			last_gain_pos = explorer.global_position
	Input.action_release("forward")
	var elapsed := maxf(0.001, (Time.get_ticks_msec() - started) / 1000.0)
	var gained: int = fun.interactions - route_interactions_before
	var per_minute: float = float(gained) * 60.0 / elapsed
	print("FIRST_SIXTY: seconds=%.2f frames=%d reached=%d/%d interactions=%d per_minute=%.1f max_gap=%.1f" % [
		elapsed, frames_driven, index, route.size(), gained, per_minute, max_gap,
	])
	_check(elapsed >= 4.0, "The density route ran long enough to measure")
	_check(gained >= 5, "The opening route contains a real chain of touches (%d)" % gained)
	_check(per_minute >= MIN_PER_MINUTE, "The opening route has at least %.0f interactions/minute (%.1f)" % [MIN_PER_MINUTE, per_minute])
	_check(max_gap <= 5.0, "No interaction gap exceeds five seconds (%.1f)" % max_gap)

	# The layer must exist in the rest of the opening arc too, not only home.
	for zone in ["grove", "words"]:
		game._travel(zone)
		await _frames(28)
		explorer = game.explorer
		var other = game.island.fun_pass
		_check(other != null and other is FunPass, "%s builds the fun layer" % zone.capitalize())
		if other is FunPass:
			print("DENSITY_%s: %s" % [zone, JSON.stringify(other.density())])
			_check(other.pickups.size() >= 4, "%s has route pickups (%d)" % [zone.capitalize(), other.pickups.size()])
			_check(other.route_points.size() >= 6, "%s's route has travel-space samples" % zone.capitalize())

	_finish()


func _finish() -> void:
	Input.action_release("forward")
	if is_instance_valid(game):
		game.queue_free()
		await process_frame
	print("First sixty density smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


## The smallest turn from the aim whose way is clear for 2.1 m. If every heading
## is blocked the aim is kept, so the wall stops the walker for a frame instead
## of steering it into the same wall faster.
func _choosing_heading(want: float, at: Vector3) -> float:
	for step in [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2]:
		var heading := want + float(step)
		if _way_clear(at, heading):
			return heading
	return want


## True when a child's body could move 2.1 m along this heading without meeting
## anything solid: three rays at ankle, waist and eye height, from just outside
## the body. Cheap enough to run once per physics frame in a test only.
func _way_clear(at: Vector3, heading: float) -> bool:
	var dir := Vector3(-sin(heading), 0.0, -cos(heading))
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	for lift in [0.35, 1.0, 1.55]:
		var from: Vector3 = at + Vector3.UP * lift + dir * 0.55
		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + dir * 2.1, 1))
		if not hit.is_empty():
			return false
	return true


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error(message)
