extends "res://tools/qa/qa_base.gd"

## The complaint behind this probe: the game never made the boy want to go
## anywhere. Chapter 2's lantern asks a child to stay where they stand; this
## measures the other half, the walk out of the Meadow to Letterleaf Grove.
##
## Judged the way a child meets it: from eye height, on the ground. A sightline
## from spawn, a sightline from every step of the drawn path, the worn discs and
## the first ember in the frame at spawn, the beacon's breathing measured over
## three seconds, stills at spawn, mid-route, the crest and the finished run,
## the crest's camera widening, the walk ending at the arch, and the run beat:
## the discs wake from feet alone, one walk lights the whole line, the beacon
## answers, the line dims on its own and a second walk wakes it again.
##
## The crest lens is armed only after chapter 1 is paid, so this run seeds that
## one flag before it walks: it measures the child the beat is for, not a first
## boot that has not met the Star Lantern yet.

var portal: Node3D
var lure: Node
var beacon := Vector3.ZERO
var path: Array = []
var seen := 0
var walk_started := 0


func _scenario() -> void:
	# The suite kills an entry at 600 s and reports a timeout, not a cause. If a
	# wait ever stalls again, this probe has to say so itself and exit non-zero.
	_watchdog(420.0)
	await _seconds(1.0)
	# The route is judged from the child's first-person eye; the chase camera is
	# 4 m behind and would move every sightline and frame check.
	if explorer.third_person:
		explorer.toggle_view()
		await _frames(3)
	portal = _find_portal("grove")
	if portal == null:
		_check(false, "The Meadow has a Grove arch to walk to")
		return
	lure = game.find_child("MeadowRouteLure", true, false)
	_check(is_instance_valid(lure), "The Meadow builds its route lure")
	if not is_instance_valid(lure) or not lure.has_method("beacon_point"):
		return
	beacon = lure.beacon_point()
	path = lure.path()
	var arch: Vector3 = portal.global_position
	var start: Vector3 = explorer.global_position
	print("ROUTE spawn=%s arch=%s beacon=%s dist=%.1f points=%d" % [str(start.round()), str(arch.round()), str(beacon.round()), Vector2(start.x - arch.x, start.z - arch.z).length(), path.size()])
	_check(path.size() > 8, "The route draws a path from the spawn to the arch")
	if path.size() < 8:
		return
	_check(is_equal_approx(float(explorer.get("vista_kick")), 0.0), "The lens is untouched before the crest")

	# Sightline: the beacon has to be visible from the ground a child stands on,
	# not from above. The eye is their camera, the target the beacon orb.
	seen = 0
	for p in path:
		if _clear(Vector3(p.x, p.y + 1.15, p.z), beacon):
			seen += 1
	var discs := 0
	for i in mini(10, path.size()):
		# Aim at the disc itself, not at a point a metre above it: a disc hidden
		# behind the gate's bar must not count as readable.
		var at := Vector3(path[i].x, path[i].y + 0.06, path[i].z)
		if _on_screen(at) and _clear(explorer.camera.global_position, at):
			discs += 1
	print("ROUTE sightline_spawn=%s screen=%s path_seen=%d/%d discs_in_frame=%d" % [str(_clear(explorer.camera.global_position, beacon)), str(explorer.camera.unproject_position(beacon).round()), seen, path.size(), discs])
	_check(_clear(explorer.camera.global_position, beacon), "Nothing stands between the child at spawn and the Grove beacon")
	_check(_on_screen(beacon), "The Grove beacon is on screen from the spawn")
	_check(float(seen) / float(path.size()) >= 0.8, "The beacon is visible from at least 80%% of the path (%d/%d)" % [seen, path.size()])
	_check(discs >= 5, "The worn path is in the frame at spawn (%d of the first ten discs)" % discs)
	# The run is findable without a prompt only if the dim embers read from far
	# away: the first one has to be on screen from the spawn, above its disc.
	_check(_on_screen(lure.ember_point(4)), "The run's embers are on screen from the spawn")
	# "Starts dim" is a statement about the game, not about the boot order. The
	# only disc that may be warm is one the child's own feet are on: a headless
	# boot ends the cold open sooner, so the child already stands on the first
	# disc by the time the probe reads the line, while a windowed boot still
	# holds the cinematic. Measure the feet, then judge the rest of the line.
	var under_feet := _discs_under_feet()
	var lit_start := int(lure.lit_total())
	print("ROUTE_RUN start lit=%d under_feet=%d runs=%d ember_screen=%s" % [lit_start, under_feet, int(lure.beat_runs()), str(_on_screen(lure.ember_point(4)))])
	# "Only" means at most: the line must not be lit ahead of the child, and a
	# disc under their own feet may be warm from an earlier boot frame.
	_check(lit_start <= under_feet and int(lure.beat_runs()) == 0, "The worn line starts dim: only the disc under the child's feet is warm (%d lit, %d under feet)" % [lit_start, under_feet])
	# The route must be runnable in the state a child meets it: chapter 1's gate
	# themes the lens, not the run. Say so rather than assume it.
	_check(is_instance_valid(game.find_child("RouteEmbers", true, false)), "The run's ember train is built")

	# The beacon breathes: sample the light for three seconds. A still can prove
	# a light exists; only a sample proves it moves.
	var low := 99.0
	var high := -99.0
	for i in 60:
		await _frames(3)
		var e := float(lure.beacon_energy())
		low = minf(low, e)
		high = maxf(high, e)
	print("ROUTE pulse low=%.2f high=%.2f" % [low, high])
	_check(high - low > 0.25, "The beacon light breathes (energy %.2f-%.2f)" % [low, high])
	await _capture("meadow-route-01-spawn")
	# Before: the same spawn view turned down the line, so the ember train and the
	# path are judged as a child sees them when they choose to walk.
	await _turn_to(path[6], 0.06)
	await _pitch_to(path[6] + Vector3.UP * 0.8)
	await _seconds(0.3)
	await _capture("meadow-route-01b-line")
	await _turn_to(arch, 0.06)

	# The crest beat belongs to a child who has paid chapter 1; a first boot
	# keeps the lens chapter 1 left it. Seed the one flag and say so.
	game.progress.story["star-lantern-lit"] = true
	print("ROUTE seed star-lantern-lit=true")

	# A child cannot walk during the Meadow's opening cinematic; wait for control.
	var waited := 0.0
	while is_instance_valid(game.cinematic) and game.cinematic.playing and waited < 40.0:
		await _seconds(0.5)
		waited += 0.5
	walk_started = Time.get_ticks_msec()
	print("ROUTE control waited=%.1f active=%s" % [waited, str(explorer.active)])

	# The run is feet only. Walk the line and the first discs must already be
	# warm when the probe stops: no action, no prompt, no zap.
	await _walk_to(path[4], 3.5, 8.0)
	await _seconds(0.4)
	print("ROUTE_RUN walked lit=%d" % int(lure.lit_total()))
	_check(int(lure.lit_total()) >= 3, "Running over the discs wakes them without a press (%d lit)" % int(lure.lit_total()))
	_check(int(lure.lit_total()) < int(lure.beat_total()), "A half-walk leaves the line half lit, not complete")
	# During: look back down the line the child's own feet just woke.
	await _turn_to(path[0], 0.06)
	await _pitch_to(path[0] + Vector3.UP * 0.8)
	await _seconds(0.3)
	await _capture("meadow-route-02b-run")
	await _turn_to(arch, 0.06)
	# Mid-route, with the path already warm behind the child: the still shows the
	# run in progress, at the level gaze a child walks with.
	await _walk_to(path[6], 3.5, 6.0)
	await _turn_to(arch, 0.06)
	await _pitch_to(Vector3(arch.x, explorer.camera.global_position.y - 0.4, arch.z))
	await _seconds(0.4)
	var mid_at: Vector3 = explorer.global_position
	print("ROUTE mid=%s clear=%s fov=%.1f open=%.2f seconds=%.1f" % [str(mid_at.round()), str(_clear(explorer.camera.global_position, beacon)), float(explorer.camera.fov), _open_share(), (Time.get_ticks_msec() - walk_started) / 1000.0])
	_check(Vector2(mid_at.x - start.x, mid_at.z - start.z).length() > 12.0, "The child can leave the spawn along the path")
	_check(_clear(explorer.camera.global_position, beacon), "The beacon stays visible from the middle of the route")
	await _capture("meadow-route-02-mid")

	# The crest is the open-view point chosen by the lure. The camera opening has
	# to fire on the way up, before the arch, so the walk aims there first.
	var crest: Vector3 = lure.crest_point()
	# The line bends around the pond, so the probe follows it instead of cutting
	# across water the way a straight leg would.
	for f in [0.45, 0.6, 0.75]:
		await _walk_to(path[int(path.size() * f)], 4.0, 7.0)
	await _walk_to(crest, 4.0, 8.0)
	await _turn_to(arch, 0.06)
	# Look at the beacon itself, so the orb the child is walking toward is in the
	# frame rather than cropped above it.
	await _pitch_to(beacon)
	await _seconds(1.2)
	var crest_at: Vector3 = explorer.global_position
	var crest_fov := float(explorer.camera.fov)
	print("ROUTE crest=%s fov=%.1f vista=%s seconds=%.1f clear=%s" % [str(crest_at.round()), crest_fov, str(lure.vista_loaded()), (Time.get_ticks_msec() - walk_started) / 1000.0, str(_clear(explorer.camera.global_position, beacon))])
	_check(bool(lure.vista_loaded()), "The crest vista fires on the walk")
	_check(crest_fov > 70.5 and crest_fov <= 76.6, "The camera opens at the crest (fov=%.1f)" % crest_fov)
	_check(_clear(explorer.camera.global_position, beacon), "The arch is unobstructed from the crest")
	_check(_on_screen(beacon), "The beacon's light is in the crest frame, not above it")
	_check(_sky_open(explorer.camera.global_position), "The sky is open over the crest, not a ceiling of leaves")
	# The still has to be judged by something a still can lie about. Cast a
	# 4x3 fan of rays through the frame and count how many reach further than
	# 20 m or leave the world: that is the share of the frame that is sky or
	# the far side of the Meadow, not leaves a metre from the eye.
	var open := _open_share()
	print("ROUTE open_share=%.2f" % open)
	_check(open >= 0.5, "The crest frame is open, not a wall of leaves (%.0f%% of the frame reaches past 20 m)" % (open * 100.0))
	await _capture("meadow-route-03-crest")

	# The last stretch follows the discs, the way a child running the line does.
	# The arch has to be the thing that ends the walk, and the last disc has to
	# finish the run before the child gets there.
	var last: int = path.size() - 4
	for i in range(8, last, 2):
		await _walk_to(path[i], 4.5, 6.0)
	await _walk_to(arch, 8.0, 12.0)
	await _seconds(0.2)
	var wake_energy := float(lure.last_wake_energy())
	print("ROUTE_RUN finish lit=%d complete=%s runs=%d energy=%.2f" % [int(lure.lit_total()), str(lure.beat_complete()), int(lure.beat_runs()), wake_energy])
	_check(bool(lure.beat_complete()), "One walk lights the whole worn line")
	_check(wake_energy > 1.8, "The beacon answers the finished run (energy %.2f)" % wake_energy)
	_check(int(lure.beat_runs()) == 1, "One finished run is counted, once")
	# After: the beacon answering, in the frame the child sees it in.
	await _turn_to(beacon, 0.06)
	await _pitch_to(beacon)
	await _seconds(0.15)
	await _capture("meadow-route-04-wake")
	# And the line behind them, awake.
	await _turn_to(path[last - 5], 0.06)
	await _pitch_to(path[last - 5] + Vector3.UP * 0.8)
	await _seconds(0.15)
	await _capture("meadow-route-05-line")
	var total := (Time.get_ticks_msec() - walk_started) / 1000.0
	print("ROUTE arrival=%s total=%.1f s" % [str(explorer.global_position.round()), total])
	_check(explorer.global_position.distance_to(arch) < 11.0, "The walk ends at the grove arch a child would step through")

	# The arrival ends on a want: the beacon's answer leaves a light on the far
	# side of the gate, where the child can walk to it. Judge it from the eye at
	# the arch, not from a wide shot.
	await _seconds(0.4)
	var want: Vector3 = lure.want_point()
	var into := Vector3(arch.x - start.x, 0.0, arch.z - start.z).normalized()
	var beyond := Vector3(want.x - arch.x, 0.0, want.z - arch.z).dot(into)
	# Step off the gate axis so the beacon pole does not split the light: a child
	# stops where they like, and the still must show what that looks like.
	var side := Vector3(-(want.z - explorer.global_position.z), 0.0, want.x - explorer.global_position.x).normalized()
	await _walk_to(explorer.global_position + side * 2.6, 0.8, 5.0)
	await _turn_to(want, 0.06)
	# Frame the gate and the light together: the still has to show what the child
	# sees, which is the arch with the light over its stones, not a light alone.
	await _pitch_to(arch + Vector3.UP * 2.4)
	await _seconds(0.2)
	# The light flies for 2.6 s. A headless walk is quicker than a windowed one,
	# so the arrival checks can land while it is still in the air, and a still of
	# a light mid-flight is not the light that waits. Give it its flight time, on
	# a deadline, instead of assuming the walk took long enough.
	var settle_wait := 0.0
	while not bool(lure.want_settled()) and settle_wait < 6.0:
		await _seconds(0.2)
		settle_wait += 0.2
	print("ROUTE_WANT settle_wait=%.1f" % settle_wait)
	var want_eye: Vector3 = explorer.camera.global_position
	print("ROUTE_WANT awake=%s settled=%s at=%s beyond=%.1f eye=%s pixel=%s beacon_pixel=%s screen=%s clear=%s" % [str(lure.want_awake()), str(lure.want_settled()), str(want.round()), beyond, str(explorer.global_position.round()), str(explorer.camera.unproject_position(want).round()), str(explorer.camera.unproject_position(beacon).round()), str(_on_screen(want)), str(_clear(want_eye, want))])
	_check(bool(lure.want_awake()), "The beacon's answer sends a light to the arch")
	_check(bool(lure.want_settled()), "The light lands and stays instead of passing by")
	_check(beyond > 3.0, "The light waits beyond the gate (%.1f m)" % beyond)
	_check(_on_screen(want), "The light is in the child's frame at the arch")
	_check(_clear(want_eye, want), "Nothing hides the light from the arch")
	await _capture("meadow-route-06-want")

	# A second visit: step off the line, let it dim by itself, come back and wake
	# it again. Standing on a disc relights it the same frame it dims, so the probe
	# leaves the line and measures the gap before it waits. The stand is chosen
	# from the line's own direction: a fixed offset can land in the pond and leave
	# the child standing on a disc for the whole wait, which is a probe that can
	# only prove its own feet.
	var aside := _idle_stand()
	print("ROUTE_RUN idle_stand=%s gap=%.1f" % [str(aside.round()), _disc_gap(aside)])
	await _walk_to(aside, 4.0, 14.0)
	var at_gap := _disc_gap(explorer.global_position)
	print("ROUTE_RUN idle_reached=%s gap=%.1f" % [str(explorer.global_position.round()), at_gap])
	if at_gap < 3.0:
		# The walk stopped short of the stand. Step further out along the same
		# side, so the wait cannot be spent standing on a disc.
		var out: Vector3 = aside - path[int(path.size() * 0.7)]
		out.y = 0.0
		await _walk_to(explorer.global_position + out.normalized() * 4.0, 1.6, 6.0)
		at_gap = _disc_gap(explorer.global_position)
		print("ROUTE_RUN idle_step gap=%.1f" % at_gap)
	await _seconds(13.5)
	print("ROUTE_RUN idle lit=%d ready=%s" % [int(lure.lit_total()), str(lure.beat_ready())])
	_check(bool(lure.beat_ready()), "The line dims on its own after a run")
	for f in [0.55, 0.7, 0.85]:
		await _walk_to(path[int(path.size() * f)], 5.0, 8.0)
	await _seconds(0.3)
	print("ROUTE_RUN second lit=%d runs=%d" % [int(lure.lit_total()), int(lure.beat_runs())])
	_check(int(lure.lit_total()) >= 3, "A second run wakes the line again (%d lit)" % int(lure.lit_total()))
	_check(int(lure.beat_runs()) == 1, "A partial second run does not count as a finish")
	print("ROUTE_LEDGER spawn=%s mid=%s crest=%s fov=%.1f total=%.1f seen=%d/%d discs=%d pulse=%.2f lit=%d runs=%d" % [str(start.round()), str(mid_at.round()), str(crest_at.round()), crest_fov, total, seen, path.size(), discs, high - low, int(lure.lit_total()), int(lure.beat_runs())])

	# Follow the light through the gate. A light the child cannot reach is a
	# picture, not a want: the same hoop has to be waiting where they land, and
	# walking to it has to answer.
	game._travel("grove")
	await _seconds(1.6)
	explorer = game.explorer
	var answer = game.island.meadow_answer
	_check(answer != null, "The Grove has the light the Meadow promised")
	if answer != null:
		var spot: Vector3 = answer.point()
		var arrive: Vector3 = explorer.global_position
		await _turn_to(spot, 0.06)
		await _pitch_to(spot)
		await _seconds(0.2)
		print("ROUTE_ANSWER arrive=%s spot=%s gap=%.1f screen=%s clear=%s" % [str(arrive.round()), str(spot.round()), arrive.distance_to(spot), str(_on_screen(spot)), str(_clear(explorer.camera.global_position, spot))])
		_check(arrive.distance_to(spot) < 10.0, "The light waits where the child lands")
		_check(_on_screen(spot), "The light is on screen when the child lands")
		_check(_clear(explorer.camera.global_position, spot), "The light is not hidden in the Grove")
		await _capture("meadow-route-07-grove")
		await _walk_to(spot, 1.6, 8.0)
		await _seconds(0.3)
		_check(bool(answer.is_reached()), "Walking to the light answers it")
	_complete()


## The suite runs headless, and headless has no mouse pipeline. The shared
## harness injects a motion event, then checks the same frame whether the view
## moved. In a window that is immediate; headless delivers the event a frame
## late, so the check misses, the fallback applies the step, and the queued event
## lands again. The pitch walked into its 75 degree clamp and the beacon left the
## frame. Windowed runs keep the real look chain; a headless run aims the same
## camera directly, which is the aim these checks judge.
func _turn_to(target: Vector3, tolerance := 0.06) -> void:
	if DisplayServer.get_name() != "headless":
		await super._turn_to(target, tolerance)
		return
	explorer.rotation.y = _yaw_to(target)
	await physics_frame


func _pitch_to(target: Vector3) -> void:
	if DisplayServer.get_name() != "headless":
		await super._pitch_to(target)
		return
	var to := target - explorer.camera.global_position
	explorer.camera.rotation.x = clampf(atan2(to.y, Vector2(to.x, to.z).length()), -1.32, 1.32)
	await physics_frame


func _find_portal(destination: String) -> Node3D:
	for node in game.island.portals:
		if str(node.get_meta("destination", "")) == destination:
			return node as Node3D
	return null


func _clear(from: Vector3, to: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(from, to, 1)
	return game.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _open_share() -> float:
	var camera := explorer.camera
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var open := 0
	var total := 0
	for gx in 4:
		for gy in 3:
			# NDC across the middle of the frame, then to pixels: the fan has to
			# cover a real spread of the view or every ray samples the same leaf.
			var ndc := Vector2(-0.75 + 1.5 * (float(gx) + 0.5) / 4.0, -0.75 + 1.5 * (float(gy) + 0.5) / 3.0)
			var screen := (ndc * 0.5 + Vector2(0.5, 0.5)) * camera.get_viewport().get_visible_rect().size
			var to := camera.project_position(screen, 60.0)
			var from := camera.global_position
			var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
			total += 1
			if hit.is_empty() or from.distance_to(hit.position) > 20.0:
				open += 1
	return float(open) / float(total)


func _sky_open(eye: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(eye, eye + Vector3.UP * 12.0, 1)
	return game.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _on_screen(point: Vector3) -> bool:
	var camera := explorer.camera
	return camera.get_viewport().get_visible_rect().has_point(camera.unproject_position(point)) and not camera.is_position_behind(point)


## The suite runs headless, where there is no frame to photograph and the shared
## harness waits on `RenderingServer.frame_post_draw`. That signal never fires
## without a draw: the probe stalled there until the suite killed it at 600 s and
## the log showed only the lure's own idle reset every 12 s. A still is a
## windowed product; under the suite the measurement is the printout.
func _capture(name: String) -> void:
	if DisplayServer.get_name() == "headless" or not capture_enabled:
		print("ROUTE_SHOT skip=%s (no window)" % name)
		return
	await super._capture(name)


## Exit before the suite's 600 s kill, with a line that names the stall.
func _watchdog(seconds: float) -> void:
	await create_timer(seconds).timeout
	push_error("ROUTE_WATCHDOG %.0f s elapsed and the probe did not finish" % seconds)
	quit(2)


## How many worn discs the child's feet are on, using the lure's own test.
func _discs_under_feet() -> int:
	var at: Vector3 = explorer.global_position
	var count := 0
	for p: Vector3 in path:
		if Vector2(at.x - p.x, at.z - p.z).length() <= 2.4 and absf(at.y - p.y) < 2.6:
			count += 1
	return count


## Flat distance from a point to the nearest worn disc.
func _disc_gap(point: Vector3) -> float:
	var best := 1.0e9
	for p: Vector3 in path:
		best = minf(best, Vector2(point.x - p.x, point.z - p.z).length())
	return best


## The clearest off-line stand: perpendicular to the path at three points, both
## sides, and the one farthest from every disc on solid ground wins.
func _idle_stand() -> Vector3:
	var best: Vector3 = path[int(path.size() * 0.7)]
	var best_gap := -1.0
	for k in [0.55, 0.7, 0.85]:
		var i := int(path.size() * float(k))
		var along: Vector3 = path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]
		var side := Vector3(-along.z, 0.0, along.x).normalized()
		for reach in [9.0, 12.0, 15.0]:
			for sign in [1.0, -1.0]:
				var at: Vector3 = path[i] + side * float(reach) * float(sign)
				var y: float = game.island._ground_at(at.x, at.z)
				if y < -20.0 or y > 20.0:
					continue
				at.y = y + 0.05
				var gap := _disc_gap(at)
				if gap > best_gap:
					best_gap = gap
					best = at
	return best
