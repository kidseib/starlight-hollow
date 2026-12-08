extends "res://tools/qa/qa_base.gd"

## The complaint behind this probe: the game never made the boy want to go
## anywhere. Chapter 2's lantern asks a child to stay where they stand; this
## measures the other half, the walk out of the Meadow to Letterleaf Grove.
##
## Judged the way a child meets it: from eye height, on the ground. A sightline
## from spawn, a sightline from every step of the drawn path, the worn discs in
## the frame at spawn, the beacon's breathing measured over a second, stills at
## spawn, mid-route and the crest, the crest's camera widening, and the walk
## ending at the arch.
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
	await _seconds(1.0)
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

	# Walk the drawn path in legs, aiming a few paces ahead the way a body
	# follows a trail. A leg a tree interrupts is not an abort: the next leg
	# re-aims past it.
	await _walk_to(path[9], 3.5, 6.0)
	# The middle of this walk passes under a thicket; stop at the first place on
	# the path where the view is not a bush, or the still would show leaves.
	# Mid-route, before the crest: the middle of this walk is under the thicket,
	# so the still records that honestly instead of hunting for a view that is not
	# there. Level gaze, because a child walks looking where they go.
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
	await _walk_to(crest, 4.0, 10.0)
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

	# The last stretch: the arch has to be the thing that ends the walk.
	await _walk_to(arch, 8.0, 12.0)
	var total := (Time.get_ticks_msec() - walk_started) / 1000.0
	print("ROUTE arrival=%s total=%.1f s" % [str(explorer.global_position.round()), total])
	_check(explorer.global_position.distance_to(arch) < 11.0, "The walk ends at the grove arch a child would step through")
	print("ROUTE_LEDGER spawn=%s mid=%s crest=%s fov=%.1f total=%.1f seen=%d/%d discs=%d pulse=%.2f" % [str(start.round()), str(mid_at.round()), str(crest_at.round()), crest_fov, total, seen, path.size(), discs, high - low])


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
