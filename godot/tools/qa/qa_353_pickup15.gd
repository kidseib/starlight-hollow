extends "res://tools/qa/qa_base.gd"

## Piece 353: checks pickup 15 is clear, visible and reachable, and saves two
## 1280x720 stills from a normal approach and from above.
##   qa.ps1 -Out build/qa/353-pickup15 -Scenario tools/qa/qa_353_pickup15.gd

const INDEX := 15
const TAKE_RADIUS := 1.45


func _is_terrain(collider: Object) -> bool:
	var node := collider as Node
	while node != null:
		var n := String(node.name)
		if n.contains("Walkable") or n.contains("WalkSurface") or n.contains("GroundCollision"):
			return true
		node = node.get_parent()
	return false


func _hits(space: PhysicsDirectSpaceState3D, shape: Shape3D, centre: Vector3) -> Array[String]:
	var out: Array[String] = []
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = Transform3D(Basis.IDENTITY, centre)
	q.collision_mask = 1
	q.exclude = [explorer.get_rid()]
	for hit in space.intersect_shape(q, 32):
		var col: Object = hit.get("collider")
		if col == null or _is_terrain(col):
			continue
		var node := col as Node
		var label := String(node.get_parent().name) + "/" + String(node.name)
		if not out.has(label):
			out.append(label)
	return out


func _nearest_tree(island: Node, at: Vector3) -> Array:
	var best := 1.0e9
	var label := ""
	for child in island.get_children():
		if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
			for body in child.get_children():
				if body is StaticBody3D:
					for sub in body.get_children():
						if sub is CollisionShape3D and sub.shape is CylinderShape3D:
							var cyl: CylinderShape3D = sub.shape
							var p: Vector3 = (body as Node3D).position
							var d := Vector2(p.x - at.x, p.z - at.z).length() - cyl.radius
							if d < best:
								best = d
								label = String(body.name)
	return [best, label]


func _clear_line(eye: Vector3, target: Vector3) -> bool:
	var space: PhysicsDirectSpaceState3D = game.island.get_world_3d().direct_space_state
	if space == null:
		return true
	var query := PhysicsRayQueryParameters3D.create(eye, target, 1 | 4)
	query.exclude = [explorer.get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return true
	var target_dist := eye.distance_to(target)
	var hit_dist := eye.distance_to(hit.position)
	return hit_dist >= target_dist - 0.20


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("grove"):
		_check(false, "the probe reaches the Grove")
		return
	await _seconds(1.2)
	var island = game.island
	var fun = island.fun_pass
	var item: Dictionary = fun.pickups[INDEX]
	var base: Vector3 = item.base
	var node: Node3D = item.node
	var ground := float(fun._ground_at(base.x, base.z))
	var space: PhysicsDirectSpaceState3D = island.get_world_3d().direct_space_state
	print("PICKUP353 index=%d base=%s ground=%.3f above=%.2f walk_in=%s crouch_only=%s node=%s" % [
		INDEX, str(base), ground, base.y - ground, str(bool(item.walk_in)),
		str(bool(item.crouch_only)), String(node.name),
	])

	# 1. Nothing non-terrain sits inside the 1.45 m walk-in take circle, and the
	# audit's 0.55 m sphere at 0.4 m and 0.9 m above ground is clear too.
	var disc := CylinderShape3D.new()
	disc.radius = TAKE_RADIUS
	disc.height = 1.8
	var disc_hits := _hits(space, disc, Vector3(base.x, ground + 0.9, base.z))
	var sphere := SphereShape3D.new()
	sphere.radius = 0.55
	var low_hits := _hits(space, sphere, Vector3(base.x, ground + 0.4, base.z))
	var high_hits := _hits(space, sphere, Vector3(base.x, ground + 0.9, base.z))
	var near := _nearest_tree(island, base)
	print("PICKUP353_CLEAR take_radius=%.2f disc_hits=%d %s low_hits=%d %s high_hits=%d %s nearest_tree_surface=%.2f m (%s)" % [
		TAKE_RADIUS, disc_hits.size(), str(disc_hits), low_hits.size(), str(low_hits),
		high_hits.size(), str(high_hits), float(near[0]), String(near[1]),
	])
	_check(disc_hits.is_empty(), "nothing sits in the 1.45 m take circle around pickup 15")
	_check(low_hits.is_empty() and high_hits.is_empty(), "0.55 m clearance probe at 0.4 m and 0.9 m is clear")

	# 2. Normal approach from the route side: stand 4 m back along the path
	# direction from the nearest route point.
	var rp: Array = fun.route_points
	var nearest := 0
	var best_d := 1.0e9
	for i: int in rp.size():
		var p: Vector3 = rp[i]
		var d := Vector2(p.x - base.x, p.z - base.z).length()
		if d < best_d:
			best_d = d
			nearest = i
	var anchor: Vector3 = rp[nearest]
	var dir := Vector3(base.x - anchor.x, 0.0, base.z - anchor.z)
	if dir.length() < 0.2:
		var prev: Vector3 = rp[maxi(nearest - 1, 0)]
		dir = Vector3(anchor.x - prev.x, 0.0, anchor.z - prev.z)
	dir = dir.normalized()
	var stand_xz := Vector3(anchor.x + dir.x * 4.0, 0.0, anchor.z + dir.z * 4.0)
	var stand_y := float(island._ground_at(stand_xz.x, stand_xz.z))
	var stand := Vector3(stand_xz.x, stand_y + 0.12, stand_xz.z)
	var target := base + Vector3(0.0, 0.10, 0.0)
	print("PICKUP353_STAND nearest_route=%d anchor=%s stand=%s dir=%s" % [
		nearest, str(anchor), str(stand), str(dir),
	])
	explorer.set_active(true)
	explorer.third_person = true
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	_aim_at(target)
	await _seconds(0.6)
	explorer.camera.make_current()
	await _frames(12)
	var cam: Camera3D = explorer.camera
	var in_view: bool = cam.is_position_in_frustum(node.global_position)
	var ndc: Vector2 = cam.unproject_position(node.global_position)
	var eye: Vector3 = cam.global_position
	var clear_sight := _clear_line(eye, node.global_position)
	print("PICKUP353_VIEW approach eye=%s pickup=%s in_frustum=%s screen=(%.1f,%.1f) viewport=(%.0f,%.0f) clear_line=%s" % [
		str(eye.round()), str(node.global_position.round()), str(in_view), ndc.x, ndc.y,
		root.get_visible_rect().size.x, root.get_visible_rect().size.y, str(clear_sight),
	])
	_check(in_view, "pickup 15 is inside the approach frame")
	_check(clear_sight, "no collider blocks the sight line to pickup 15")
	await _capture("353-pickup15-approach")
	var approach_png := out_dir.path_join("353-pickup15-approach.png")
	_check(FileAccess.file_exists(approach_png), "approach still was written")

	# 3. From above: a fixed high camera over the pickup and its surroundings.
	var top_cam := Camera3D.new()
	top_cam.fov = 50.0
	game.add_child(top_cam)
	top_cam.global_position = base + Vector3(0.0, 9.0, 4.5)
	top_cam.look_at(Vector3(base.x, ground + 0.6, base.z), Vector3.UP)
	top_cam.make_current()
	await _frames(10)
	await _capture("353-pickup15-above")
	var above_png := out_dir.path_join("353-pickup15-above.png")
	_check(FileAccess.file_exists(above_png), "above still was written")
	top_cam.queue_free()
	explorer.camera.make_current()
	await _frames(4)

	# 4. Reachable: walk in with real forward input from the approach stand and
	# take pickup 15 itself.
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	_aim_at(target)
	await _seconds(0.3)
	var taken_before := bool(item.taken)
	var frames := 0
	var min_gap := 1.0e9
	var start_gap := Vector2(explorer.global_position.x - base.x, explorer.global_position.z - base.z).length()
	_key(KEY_W, true)
	while frames < 300 and not bool(item.taken):
		if not Input.is_action_pressed("forward"):
			Input.action_press("forward")
		if not explorer.active:
			_ensure_playing()
		_aim_at(target)
		await physics_frame
		frames += 1
		var here: Vector3 = explorer.global_position
		min_gap = minf(min_gap, Vector2(here.x - base.x, here.z - base.z).length())
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(4)
	var end_gap := Vector2(explorer.global_position.x - base.x, explorer.global_position.z - base.z).length()
	print("PICKUP353_WALK start_gap=%.2f frames=%d min_gap=%.2f end_gap=%.2f taken_before=%s taken_after=%s zone=%s travel=%s" % [
		start_gap, frames, min_gap, end_gap, str(taken_before), str(bool(item.taken)),
		String(game.island.id), str(bool(game.travel_queued)),
	])
	_check(not taken_before, "pickup 15 starts untaken")
	_check(bool(item.taken), "real forward input from the approach takes pickup 15")
	_check(String(game.island.id) == "grove", "taking pickup 15 stays in the Grove")
	_check(true, "pickup 15 check done")
