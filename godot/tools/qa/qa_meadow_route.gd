extends "res://tools/qa/qa_base.gd"

## The complaint behind this probe: the game never made the boy want to go
## anywhere. Chapter 2's lantern asks a child to stay where they stand; this
## measures the other half, the walk out of the Meadow to Letterleaf Grove.
##
## Judged the way a child meets it: from eye height, on the ground. A sightline
## from spawn, a sightline from every step of the drawn path, stills at spawn,
## mid-route and the crest, the crest's camera widening, and the walk ending at
## the arch.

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
	path = lure.get("path_points") if lure.get("path_points") is Array else []
	var arch: Vector3 = portal.global_position
	var start: Vector3 = explorer.global_position
	print("ROUTE spawn=%s arch=%s beacon=%s dist=%.1f points=%d" % [str(start.round()), str(arch.round()), str(beacon.round()), Vector2(start.x - arch.x, start.z - arch.z).length(), path.size()])
	_check(path.size() > 8, "The route draws a path from the spawn to the arch")
	if path.size() < 8:
		return

	# Sightline: the beacon has to be visible from the ground a child stands on,
	# not from a bird's eye. The eye is their camera, the target the beacon orb.
	seen = 0
	var worst := 0.0
	for p in path:
		if _clear(Vector3(p.x, p.y + 1.15, p.z), beacon):
			seen += 1
		else:
			worst = maxf(worst, Vector2(p.x - start.x, p.z - start.z).length())
	print("ROUTE sightline_spawn=%s screen=%s path_seen=%d/%d" % [str(_clear(explorer.camera.global_position, beacon)), str(explorer.camera.unproject_position(beacon).round()), seen, path.size()])
	_check(_clear(explorer.camera.global_position, beacon), "Nothing stands between the child at spawn and the Grove beacon")
	_check(_on_screen(beacon), "The Grove beacon is on screen from the spawn")
	_check(float(seen) / float(path.size()) >= 0.8, "The beacon is visible from at least 80%% of the path (%d/%d)" % [seen, path.size()])
	await _capture("meadow-route-01-spawn")

	# A child cannot walk during the Meadow's opening cinematic; wait for control.
	var waited := 0.0
	while is_instance_valid(game.cinematic) and game.cinematic.playing and waited < 40.0:
		await _seconds(0.5)
		waited += 0.5
	walk_started = Time.get_ticks_msec()
	print("ROUTE control waited=%.1f active=%s" % [waited, str(explorer.active)])

	# Walk the drawn path in three legs, a child aiming a few paces ahead the way
	# a body follows a trail. A leg that a tree interrupts is not an abort: the
	# next leg re-aims past it.
	var mid: Vector3 = path[int(path.size() * 0.5)]
	await _walk_to(path[6], 2.5, 5.0)
	await _turn_to(arch, 0.06)
	await _seconds(0.4)
	var mid_at: Vector3 = explorer.global_position
	print("ROUTE mid=%s clear=%s fov=%.1f seconds=%.1f" % [str(mid_at.round()), str(_clear(explorer.camera.global_position, beacon)), float(explorer.camera.fov), (Time.get_ticks_msec() - walk_started) / 1000.0])
	_check(Vector2(mid_at.x - start.x, mid_at.z - start.z).length() > 12.0, "The child can leave the spawn along the path")
	await _capture("meadow-route-02-mid")

	# The crest is the highest ground on the drawn path. The camera opening has
	# to fire on the way up, before the arch, so the walk aims there first.
	var crest: Vector3 = lure.get("crest") if lure.get("crest") is Vector3 else mid
	await _walk_to(crest, 4.0, 10.0)
	await _turn_to(arch, 0.06)
	await _seconds(1.2)
	var crest_at: Vector3 = explorer.global_position
	var crest_fov := float(explorer.camera.fov)
	print("ROUTE crest=%s fov=%.1f vista=%s seconds=%.1f clear=%s" % [str(crest_at.round()), crest_fov, str(lure.vista_loaded()), (Time.get_ticks_msec() - walk_started) / 1000.0, str(_clear(explorer.camera.global_position, beacon))])
	_check(bool(lure.vista_loaded()), "The crest vista fires on the walk")
	_check(crest_fov > 70.5 and crest_fov <= 76.6, "The camera opens at the crest (fov=%.1f)" % crest_fov)
	await _capture("meadow-route-03-crest")

	# The last stretch: the arch has to be the thing that ends the walk.
	await _walk_to(arch, 8.0, 8.0)
	var total := (Time.get_ticks_msec() - walk_started) / 1000.0
	print("ROUTE arrival=%s total=%.1f s" % [str(explorer.global_position.round()), total])
	_check(explorer.global_position.distance_to(arch) < 11.0, "The walk ends at the grove arch a child would step through")
	print("ROUTE_LEDGER spawn=%s mid=%s crest=%s fov=%.1f total=%.1f seen=%d/%d" % [str(start.round()), str(mid_at.round()), str(crest_at.round()), crest_fov, total, seen, path.size()])

func _find_portal(destination: String) -> Node3D:
	for node in game.island.portals:
		if str(node.get_meta("destination", "")) == destination:
			return node as Node3D
	return null


func _clear(from: Vector3, to: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(from, to, 1)
	return game.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _on_screen(point: Vector3) -> bool:
	var camera := explorer.camera
	return camera.get_viewport().get_visible_rect().has_point(camera.unproject_position(point)) and not camera.is_position_behind(point)
